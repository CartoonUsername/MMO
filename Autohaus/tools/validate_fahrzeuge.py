#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer den Fahrzeugkatalog daten/fahrzeuge.json (Kapitel W2).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt, Kopffelder vorhanden.
  2. IDs: eindeutig, nach den Regeln aus kanon.json (id_konventionen), Praefix = Marken-ID.
  3. Kanon-Verweise: marke, segment, karosserieformen, antriebe, bauteil, pruefbar_ab_stufe,
     Kundentypen und Regionen. Jedes Segment muss zur Segmentliste seiner Marke passen.
  4. Pflichtfelder: vollstaendig und vom richtigen Typ, Wortschatz der Aufzaehlungen eingehalten.
  5. Preise und Kosten: nichts negativ, Neupreis passt zum Segment-Anker aus dem Kanon,
     neupreis_eur_damals ist mit dem dokumentierten Deflator nachrechenbar, Reparaturkosten
     liegen unter dem Fahrzeugwert.
  6. Verteilung: jedes Kanon-Segment besetzt, kein leeres Baujahrzehnt, 6 bis 10 Modelle je
     Marke, Anteil Sammlerstuecke im Rahmen, Mindestzahl je Rolle (Falle, Geheimtipp,
     Sammlerstueck).
  7. Namenspruefung: jeder Modellname steht in docs/kapitel/02a-Markenpruefung.md.
  8. Der Block "zaehlung" in der Datei wird nachgerechnet.
Und es gibt eine Uebersichtstabelle aus.

Drei Stufen von Befunden (gleiche Bedeutung wie in tools/validate_daten.py):
  FEHLER   - die Datei ist falsch oder zeigt ins Leere. Exit-Code 1.
  WARNUNG  - verdaechtig, aber nicht sicher falsch. Exit-Code 0, mit --streng Exit-Code 1.
  HINWEIS  - Einordnung und Buchhaltung, nie ein Fehler (zum Beispiel: diese Reparatur frisst
             die ganze Marge - das ist bei den Fallen-Modellen Absicht).

Aufruf:
    python3 tools/validate_fahrzeuge.py                 # alles pruefen, mit Tabelle
    python3 tools/validate_fahrzeuge.py --kurz          # nur Befunde und Ergebniszeile
    python3 tools/validate_fahrzeuge.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_fahrzeuge.py --tabelle       # nur die Uebersichtstabelle
    python3 tools/validate_fahrzeuge.py --basis /pfad   # anderer Projektordner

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
    "Befund", "FEHLER", "WARNUNG", "HINWEIS",
    "KATALOG_DATEI", "PRUEFUNGSDATEI", "PFLICHTFELDER", "WERTVERLUST_KLASSEN",
    "SELTENHEITEN", "SAMMLERSTATUS", "ROLLEN", "VERBRAUCH_EINHEITEN",
    "ANKER_FEHLER_SPANNE", "ANKER_WARNUNG_SPANNE", "GEBRAUCHT_ANTEIL",
    "MODELLE_GESAMT_SPANNE", "MODELLE_JE_MARKE_SPANNE", "SAMMLER_ANTEIL_SPANNE",
    "ROLLEN_MINDESTZAHL", "JAHRZEHNTE", "MAENGEL_JE_MODELL_SPANNE",
    "lies_katalog", "lade_kanon_robust", "pruefe_katalog", "zaehlung", "tabelle", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

KATALOG_DATEI = os.path.join("daten", "fahrzeuge.json")
PRUEFUNGSDATEI = os.path.join("docs", "kapitel", "02a-Markenpruefung.md")

PFLICHTFELDER = (
    "id", "marke", "name", "segment", "karosserieformen", "bauzeitraum",
    "neupreis_eur_damals", "neupreis_heute_vergleich", "antriebe",
    "typische_jahresfahrleistung_km", "wertverlust_klasse", "zuverlaessigkeit",
    "typische_maengel", "unterhaltskosten", "beliebtheit", "besonderheiten",
    "seltenheit", "sammlerstatus", "rollen", "charakter",
)

WERTVERLUST_KLASSEN = ("sehr_langsam", "langsam", "mittel", "schnell", "sehr_schnell")
SELTENHEITEN = ("haeufig", "verbreitet", "selten", "sehr_selten")
SAMMLERSTATUS = ("nein", "youngtimer", "oldtimer", "kultmodell")
ROLLEN = ("einsteigerauto", "brot_und_butter", "falle", "geheimtipp", "traumauto",
          "nutzfahrzeug", "sammlerstueck", "risiko")
VERBRAUCH_EINHEITEN = {"elektro": "kwh_100km"}

# Neupreis gegen den Segment-Anker aus dem Kanon.
ANKER_FEHLER_SPANNE = (0.5, 2.0)
ANKER_WARNUNG_SPANNE = (0.6, 1.8)
# Bezugswert fuer "Reparaturkosten unter dem Fahrzeugwert": ein Fahrzeug in der Mitte seines
# Lebens ist rund 30 Prozent des heutigen Neupreises wert (R1 Abschnitt 1.3, Jahr 5 bis 8).
GEBRAUCHT_ANTEIL = 0.30
# Ab diesem Anteil des Gebrauchtwerts frisst eine Einzelreparatur die ganze Marge.
MARGE_FRISST_ANTEIL = 0.60

# V30 (2026-12-03, Inhaber): "es sollen bis zu 300 verschiedene autos im spiel sein vorerst"; AP115 hebt die
# Obergrenzen, die Untergrenzen bleiben (AP116 bis AP118 fuellen auf).
MODELLE_GESAMT_SPANNE = (55, 300)
MODELLE_JE_MARKE_SPANNE = (6, 40)
SAMMLER_ANTEIL_SPANNE = (0.10, 0.30)
ROLLEN_MINDESTZAHL = {"falle": 3, "geheimtipp": 3, "sammlerstueck": 3}
JAHRZEHNTE = tuple(range(1950, 2030, 10))
MAENGEL_JE_MODELL_SPANNE = (3, 6)
FAHRLEISTUNG_SPANNE = (3000, 35000)
DEFLATOR_TOLERANZ = 0.25


class Befund:
    """Ein einzelner Befund mit Stufe, Ort und Text."""

    def __init__(self, stufe: str, text: str, pfad: str = "") -> None:
        self.stufe = stufe
        self.text = text
        self.pfad = pfad

    def __str__(self) -> str:
        ort = f" [{self.pfad}]" if self.pfad else ""
        return f"{self.stufe}: {self.text}{ort}"

    def __repr__(self) -> str:  # fuer Testausgaben
        return f"Befund({self.stufe!r}, {self.text!r}, {self.pfad!r})"


# --------------------------------------------------------------------------- laden

def lies_katalog(basis: str) -> dict:
    """Katalogdatei lesen. Wirft KanonFehler, wenn sie unbrauchbar ist."""
    pfad = os.path.join(basis, KATALOG_DATEI)
    try:
        with open(pfad, "rb") as f:
            rohdaten = f.read()
    except FileNotFoundError as e:
        raise KanonFehler(f"Datei fehlt: {pfad}") from e
    try:
        text = rohdaten.decode("utf-8")
    except UnicodeDecodeError as e:
        raise KanonFehler(f"Kein gueltiges UTF-8: {pfad} ({e})") from e
    if "\r" in text:
        raise KanonFehler(f"Zeilenenden muessen LF sein, nicht CRLF: {pfad}")
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        raise KanonFehler(f"Kein gueltiges JSON: {pfad} ({e})") from e
    if not isinstance(daten, dict):
        raise KanonFehler(f"Oberste Ebene muss ein Objekt sein: {pfad}")
    return daten


def lade_kanon_robust(basis: str) -> tuple[dict, str]:
    """Kanon samt Ergaenzungen laden.

    Bricht das Zusammenfuehren der Vorschlagsdateien ab - zum Beispiel, weil eine fremde Datei
    unter daten/kanon_vorschlaege/ fehlerhaft ist -, dann wird nur daten/kanon.json gelesen und
    der Grund zurueckgegeben. Der Fahrzeugkatalog braucht nur die Kanon-Listen; er darf nicht an
    der Baustelle eines anderen Kapitels haengen bleiben. Der Grund wird als Warnung gemeldet,
    nicht verschwiegen.
    """
    try:
        return lade_kanon(basis), ""
    except KanonFehler as e:
        pfad = os.path.join(basis, "daten", "kanon.json")
        with open(pfad, "r", encoding="utf-8") as f:
            kanon = json.load(f)
        kanon["_basis"] = basis
        kanon["_vorschlagsdateien"] = []
        return kanon, str(e)


# ------------------------------------------------------------------------ hilfsmittel

def _kanon_ids(kanon: dict, schluessel: str) -> set[str]:
    wert = kanon.get(schluessel, [])
    if not isinstance(wert, list):
        return set()
    return {e["id"] for e in wert if isinstance(e, dict) and "id" in e}


def _regionen(kanon: dict) -> set[str]:
    welt = kanon.get("welt", {})
    regionen = welt.get("regionen", []) if isinstance(welt, dict) else []
    return {r["id"] for r in regionen if isinstance(r, dict) and "id" in r}


def _marken_segmente(kanon: dict) -> dict[str, set[str]]:
    ergebnis: dict[str, set[str]] = {}
    for marke in kanon.get("marken", []):
        if isinstance(marke, dict) and "id" in marke:
            ergebnis[marke["id"]] = set(marke.get("segmente", []) or [])
    # AP115: Segmente hinter einem Schalter nennen in 'marken_zusatz' bestehende Marken, die sie mitbauen
    # (Regelkern: kanon_sicht / KernBewertung.kanon_tabellen). Der Katalog enthaelt alle Schalterstaende.
    for seg in kanon.get("segmente", []):
        if isinstance(seg, dict) and "id" in seg:
            for mid in seg.get("marken_zusatz", []) or []:
                if mid in ergebnis:
                    ergebnis[mid].add(seg["id"])
    return ergebnis


def _segment_anker(kanon: dict) -> dict[str, int]:
    ergebnis: dict[str, int] = {}
    for seg in kanon.get("segmente", []):
        if isinstance(seg, dict) and "id" in seg and isinstance(seg.get("neupreis_anker_eur"), int):
            ergebnis[seg["id"]] = seg["neupreis_anker_eur"]
    return ergebnis


def _kanon_maengel(kanon: dict) -> dict[str, set[str]]:
    ergebnis: dict[str, set[str]] = {}
    for bt in kanon.get("bauteile", []):
        if isinstance(bt, dict) and "id" in bt:
            ergebnis[bt["id"]] = set(bt.get("typische_maengel", []) or [])
    return ergebnis


def _ist_zahl(wert) -> bool:
    return isinstance(wert, (int, float)) and not isinstance(wert, bool)


def _deflator(daten: dict, jahr: int) -> float | None:
    tabelle = daten.get("deflator")
    if not isinstance(tabelle, dict) or not tabelle:
        return None
    try:
        punkte = sorted((int(j), float(w)) for j, w in tabelle.items())
    except (TypeError, ValueError):
        return None
    if jahr <= punkte[0][0]:
        return punkte[0][1]
    if jahr >= punkte[-1][0]:
        return punkte[-1][1]
    for (a, wa), (b, wb) in zip(punkte, punkte[1:]):
        if a <= jahr <= b:
            t = (jahr - a) / (b - a)
            return wa + t * (wb - wa)
    return None


# ------------------------------------------------------------------------- zaehlung

def zaehlung(modelle: list[dict]) -> dict:
    """Die Kennzahlen, die auch im Datei-Block 'zaehlung' stehen - selbst nachgerechnet."""
    je_marke: dict[str, int] = {}
    je_segment: dict[str, int] = {}
    je_rolle: dict[str, int] = {}
    je_sammlerstatus: dict[str, int] = {}
    for m in modelle:
        if not isinstance(m, dict):
            continue
        je_marke[m.get("marke")] = je_marke.get(m.get("marke"), 0) + 1
        je_segment[m.get("segment")] = je_segment.get(m.get("segment"), 0) + 1
        for r in m.get("rollen", []) or []:
            je_rolle[r] = je_rolle.get(r, 0) + 1
        st = m.get("sammlerstatus")
        je_sammlerstatus[st] = je_sammlerstatus.get(st, 0) + 1
    jahrzehnte: dict[str, int] = {}
    for jz in JAHRZEHNTE:
        n = 0
        for m in modelle:
            bz = m.get("bauzeitraum", {}) if isinstance(m, dict) else {}
            von, bis = bz.get("von"), bz.get("bis")
            if isinstance(von, int) and isinstance(bis, int) and von <= jz + 9 and bis >= jz:
                n += 1
        jahrzehnte[f"{jz}er"] = n
    return {
        "modelle_gesamt": len(modelle),
        "je_marke": dict(sorted(je_marke.items(), key=lambda p: str(p[0]))),
        "je_segment": dict(sorted(je_segment.items(), key=lambda p: str(p[0]))),
        "je_rolle": dict(sorted(je_rolle.items(), key=lambda p: str(p[0]))),
        "je_sammlerstatus": dict(sorted(je_sammlerstatus.items(), key=lambda p: str(p[0]))),
        "modelle_je_jahrzehnt": jahrzehnte,
    }


# -------------------------------------------------------------------- einzelpruefungen

def _pruefe_kopf(daten: dict, kanon: dict, befunde: list[Befund]) -> None:
    for feld in ("kapitel", "version", "regelversion", "stand", "modelle"):
        if feld not in daten:
            befunde.append(Befund(FEHLER, f"Kopffeld '{feld}' fehlt.", "(Wurzel)"))
    kanon_version = kanon.get("regelversion")
    if "regelversion" in daten and kanon_version and daten["regelversion"] != kanon_version:
        befunde.append(Befund(FEHLER,
                              f"regelversion '{daten['regelversion']}' passt nicht zum Kanon "
                              f"('{kanon_version}').", "regelversion"))
    if not isinstance(daten.get("deflator"), dict) or not daten.get("deflator"):
        befunde.append(Befund(WARNUNG,
                              "Kein Deflator-Block: neupreis_eur_damals kann nicht nachgerechnet "
                              "werden.", "deflator"))


def _zusatz_maengel(daten: dict, befunde: list[Befund]) -> dict[tuple[str, str], dict]:
    ergebnis: dict[tuple[str, str], dict] = {}
    liste = daten.get("zusatz_maengel", [])
    if not isinstance(liste, list):
        befunde.append(Befund(FEHLER, "zusatz_maengel muss eine Liste sein.", "zusatz_maengel"))
        return ergebnis
    for i, eintrag in enumerate(liste):
        pfad = f"zusatz_maengel[{i}]"
        if not isinstance(eintrag, dict):
            befunde.append(Befund(FEHLER, "Eintrag muss ein Objekt sein.", pfad))
            continue
        for feld in ("bauteil", "mangel", "begruendung"):
            if not eintrag.get(feld):
                befunde.append(Befund(FEHLER, f"Feld '{feld}' fehlt oder ist leer.", pfad))
        if eintrag.get("bauteil") and eintrag.get("mangel"):
            ergebnis[(eintrag["bauteil"], eintrag["mangel"])] = eintrag
    return ergebnis


def _pruefe_antriebe(modell: dict, pfad: str, antrieb_ids: set[str],
                     befunde: list[Befund]) -> set[str]:
    benutzte: set[str] = set()
    antriebe = modell.get("antriebe")
    if not isinstance(antriebe, list) or not antriebe:
        befunde.append(Befund(FEHLER, "antriebe fehlt oder ist leer.", pfad))
        return benutzte
    for i, a in enumerate(antriebe):
        p = f"{pfad}.antriebe[{i}]"
        if not isinstance(a, dict):
            befunde.append(Befund(FEHLER, "Antriebseintrag muss ein Objekt sein.", p))
            continue
        aid = a.get("antrieb")
        if aid not in antrieb_ids:
            befunde.append(Befund(FEHLER, f"Unbekannter Antrieb '{aid}'.", p))
        else:
            benutzte.add(aid)
        kw, leistung_ps = a.get("leistung_kw"), a.get("leistung_ps")
        if not isinstance(kw, int) or kw <= 0:
            befunde.append(Befund(FEHLER, "leistung_kw muss eine positive ganze Zahl sein.", p))
        if not isinstance(leistung_ps, int) or leistung_ps <= 0:
            befunde.append(Befund(FEHLER, "leistung_ps muss eine positive ganze Zahl sein.", p))
        if isinstance(kw, int) and isinstance(leistung_ps, int) and kw > 0:
            erwartet = round(kw * 1.35962)
            if abs(leistung_ps - erwartet) > 1:
                befunde.append(Befund(FEHLER,
                                      f"leistung_ps {leistung_ps} passt nicht zu {kw} kW "
                                      f"(erwartet {erwartet}).", p))
        verbrauch = a.get("verbrauch")
        if not isinstance(verbrauch, dict):
            befunde.append(Befund(FEHLER, "verbrauch fehlt (Objekt mit wert und einheit).", p))
            continue
        if not _ist_zahl(verbrauch.get("wert")) or verbrauch["wert"] <= 0:
            befunde.append(Befund(FEHLER, "verbrauch.wert muss groesser als 0 sein.", p))
        einheit = verbrauch.get("einheit")
        if einheit not in ("l_100km", "kwh_100km"):
            befunde.append(Befund(FEHLER, f"Unbekannte Verbrauchseinheit '{einheit}'.", p))
        elif aid in VERBRAUCH_EINHEITEN and einheit != VERBRAUCH_EINHEITEN[aid]:
            befunde.append(Befund(FEHLER,
                                  f"Antrieb '{aid}' braucht die Einheit "
                                  f"'{VERBRAUCH_EINHEITEN[aid]}', nicht '{einheit}'.", p))
    return benutzte


def _pruefe_bauzeitraum(modell: dict, pfad: str, befunde: list[Befund]) -> None:
    bz = modell.get("bauzeitraum")
    if not isinstance(bz, dict):
        befunde.append(Befund(FEHLER, "bauzeitraum fehlt.", pfad))
        return
    von, bis = bz.get("von"), bz.get("bis")
    if not isinstance(von, int) or not isinstance(bis, int):
        befunde.append(Befund(FEHLER, "bauzeitraum.von und .bis muessen Jahreszahlen sein.",
                              f"{pfad}.bauzeitraum"))
        return
    if von >= bis:
        befunde.append(Befund(FEHLER, f"bauzeitraum.von ({von}) muss vor .bis ({bis}) liegen.",
                              f"{pfad}.bauzeitraum"))
    if von < JAHRZEHNTE[0]:
        befunde.append(Befund(FEHLER,
                              f"bauzeitraum.von ({von}) liegt vor {JAHRZEHNTE[0]} - dafuer gibt es "
                              f"keine Sammelachse.", f"{pfad}.bauzeitraum"))
    if bis > 2026:
        befunde.append(Befund(FEHLER, f"bauzeitraum.bis ({bis}) liegt in der Zukunft.",
                              f"{pfad}.bauzeitraum"))
    gens = bz.get("generationen")
    if gens is None:
        return
    if not isinstance(gens, list) or not gens:
        befunde.append(Befund(FEHLER, "generationen muss eine nichtleere Liste sein.",
                              f"{pfad}.bauzeitraum.generationen"))
        return
    letztes_ende = None
    for i, g in enumerate(gens):
        p = f"{pfad}.bauzeitraum.generationen[{i}]"
        if not isinstance(g, dict):
            befunde.append(Befund(FEHLER, "Generation muss ein Objekt sein.", p))
            continue
        g_von, g_bis = g.get("von"), g.get("bis")
        if not isinstance(g_von, int) or not isinstance(g_bis, int) or g_von > g_bis:
            befunde.append(Befund(FEHLER, "Generation braucht von <= bis als Jahreszahlen.", p))
            continue
        if g_von < von or g_bis > bis:
            befunde.append(Befund(FEHLER,
                                  f"Generation {g_von}-{g_bis} liegt ausserhalb des "
                                  f"Bauzeitraums {von}-{bis}.", p))
        if letztes_ende is not None and g_von != letztes_ende + 1:
            befunde.append(Befund(WARNUNG,
                                  f"Luecke oder Ueberlappung: vorige Generation endet "
                                  f"{letztes_ende}, diese beginnt {g_von}.", p))
        letztes_ende = g_bis
    if letztes_ende is not None and letztes_ende != bis:
        befunde.append(Befund(WARNUNG,
                              f"Letzte Generation endet {letztes_ende}, der Bauzeitraum {bis}.",
                              f"{pfad}.bauzeitraum.generationen"))


def _pruefe_preise(modell: dict, pfad: str, daten: dict, anker: dict[str, int],
                   befunde: list[Befund]) -> int:
    """Preisfelder pruefen. Liefert den Gebrauchtwert-Bezug (0, wenn nicht berechenbar)."""
    heute = modell.get("neupreis_heute_vergleich")
    frueher = modell.get("neupreis_eur_damals")
    if not isinstance(heute, int) or heute <= 0:
        befunde.append(Befund(FEHLER, "neupreis_heute_vergleich muss eine positive ganze Zahl sein.",
                              pfad))
        return 0
    if not isinstance(frueher, int) or frueher <= 0:
        befunde.append(Befund(FEHLER, "neupreis_eur_damals muss eine positive ganze Zahl sein.",
                              pfad))
    elif frueher > heute:
        befunde.append(Befund(FEHLER,
                              f"neupreis_eur_damals ({frueher}) ist groesser als "
                              f"neupreis_heute_vergleich ({heute}).", pfad))
    segment = modell.get("segment")
    if segment in anker:
        verhaeltnis = heute / anker[segment]
        if not ANKER_FEHLER_SPANNE[0] <= verhaeltnis <= ANKER_FEHLER_SPANNE[1]:
            befunde.append(Befund(FEHLER,
                                  f"neupreis_heute_vergleich {heute} EUR ist das "
                                  f"{verhaeltnis:.2f}-fache des Segment-Ankers "
                                  f"{anker[segment]} EUR (erlaubt "
                                  f"{ANKER_FEHLER_SPANNE[0]} bis {ANKER_FEHLER_SPANNE[1]}).", pfad))
        elif not ANKER_WARNUNG_SPANNE[0] <= verhaeltnis <= ANKER_WARNUNG_SPANNE[1]:
            befunde.append(Befund(WARNUNG,
                                  f"neupreis_heute_vergleich {heute} EUR ist das "
                                  f"{verhaeltnis:.2f}-fache des Segment-Ankers "
                                  f"{anker[segment]} EUR - weit draussen, aber moeglich "
                                  f"(Kleinserie, Billigmarke).", pfad))
    bz = modell.get("bauzeitraum", {})
    if isinstance(frueher, int) and frueher > 0 and isinstance(bz.get("von"), int) \
            and isinstance(bz.get("bis"), int):
        mitte = (bz["von"] + bz["bis"]) // 2
        faktor = _deflator(daten, mitte)
        if faktor:
            erwartet = heute / faktor
            if erwartet > 0 and abs(frueher - erwartet) / erwartet > DEFLATOR_TOLERANZ:
                befunde.append(Befund(WARNUNG,
                                      f"neupreis_eur_damals {frueher} EUR passt nicht zum "
                                      f"Deflator fuer {mitte} (erwartet rund "
                                      f"{int(round(erwartet, -2))} EUR).", pfad))
    return int(round(heute * GEBRAUCHT_ANTEIL))


def _pruefe_maengel(modell: dict, pfad: str, gebrauchtwert: int, kanon_maengel: dict[str, set[str]],
                    zusatz: dict[tuple[str, str], dict], pruefstufen: set[str],
                    benutzte_antriebe: set[str], befunde: list[Befund]) -> int:
    """Maengel pruefen. Liefert die Zahl der margenfressenden Einzelreparaturen."""
    maengel = modell.get("typische_maengel")
    frisst = 0
    if not isinstance(maengel, list):
        befunde.append(Befund(FEHLER, "typische_maengel fehlt oder ist keine Liste.", pfad))
        return frisst
    unten, oben = MAENGEL_JE_MODELL_SPANNE
    if not unten <= len(maengel) <= oben:
        befunde.append(Befund(FEHLER,
                              f"{len(maengel)} typische Maengel - erlaubt sind {unten} bis {oben}.",
                              pfad))
    gesehen: set[tuple[str, str]] = set()
    for i, mg in enumerate(maengel):
        p = f"{pfad}.typische_maengel[{i}]"
        if not isinstance(mg, dict):
            befunde.append(Befund(FEHLER, "Mangel muss ein Objekt sein.", p))
            continue
        bauteil, mangel = mg.get("bauteil"), mg.get("mangel")
        if bauteil not in kanon_maengel:
            befunde.append(Befund(FEHLER, f"Unbekanntes Bauteil '{bauteil}'.", p))
        elif mangel not in kanon_maengel[bauteil] and (bauteil, mangel) not in zusatz:
            befunde.append(Befund(FEHLER,
                                  f"Mangel '{mangel}' ist am Bauteil '{bauteil}' im Kanon nicht "
                                  f"vorgesehen und steht nicht in zusatz_maengel.", p))
        if (bauteil, mangel) in gesehen:
            befunde.append(Befund(FEHLER, f"Mangel '{bauteil}/{mangel}' steht zweimal im "
                                          f"selben Modell.", p))
        gesehen.add((bauteil, mangel))
        if (bauteil, mangel) in zusatz:
            erlaubt = zusatz[(bauteil, mangel)].get("nur_fuer_antriebe")
            if erlaubt and benutzte_antriebe and not (set(erlaubt) & benutzte_antriebe):
                befunde.append(Befund(FEHLER,
                                      f"Mangel '{mangel}' gilt nur fuer Antriebe "
                                      f"{sorted(erlaubt)}, das Modell hat aber "
                                      f"{sorted(benutzte_antriebe)}.", p))
        if mg.get("pruefbar_ab_stufe") not in pruefstufen:
            befunde.append(Befund(FEHLER,
                                  f"Unbekannte Pruefstufe '{mg.get('pruefbar_ab_stufe')}'.", p))
        w = mg.get("wahrscheinlichkeit")
        if not isinstance(w, dict):
            befunde.append(Befund(FEHLER, "wahrscheinlichkeit fehlt.", p))
        else:
            for feld in ("ab_alter_jahre", "ab_km"):
                if not isinstance(w.get(feld), int) or w[feld] < 0:
                    befunde.append(Befund(FEHLER, f"{feld} muss eine Zahl ab 0 sein.", p))
            for feld in ("p_basis", "p_je_jahr", "p_je_10000_km", "p_max"):
                wert = w.get(feld)
                if not _ist_zahl(wert) or not 0.0 <= wert <= 1.0:
                    befunde.append(Befund(FEHLER, f"{feld} muss zwischen 0 und 1 liegen.", p))
            if _ist_zahl(w.get("p_basis")) and _ist_zahl(w.get("p_max")) \
                    and w["p_basis"] > w["p_max"]:
                befunde.append(Befund(FEHLER, "p_basis ist groesser als p_max.", p))
            if _ist_zahl(w.get("p_max")) and w["p_max"] >= 1.0:
                befunde.append(Befund(WARNUNG,
                                      "p_max = 1,0 heisst: jedes Exemplar hat diesen Mangel. "
                                      "Dann ist es kein Mangel, sondern eine Eigenschaft.", p))
        kosten = mg.get("reparaturkosten_eur")
        if not isinstance(kosten, dict):
            befunde.append(Befund(FEHLER, "reparaturkosten_eur fehlt (von, bis).", p))
            continue
        von, bis = kosten.get("von"), kosten.get("bis")
        if not isinstance(von, int) or not isinstance(bis, int) or von < 0 or bis < 0:
            befunde.append(Befund(FEHLER, "reparaturkosten_eur.von/.bis muessen Zahlen ab 0 sein.",
                                  p))
            continue
        if von > bis:
            befunde.append(Befund(FEHLER, f"reparaturkosten_eur.von ({von}) ist groesser "
                                          f"als .bis ({bis}).", p))
        if bis == 0 and not mg.get("hinweis"):
            befunde.append(Befund(WARNUNG,
                                  "Reparaturkosten 0 ohne Hinweis: ein Historienhinweis braucht "
                                  "eine Erklaerung, sonst sieht es nach Tippfehler aus.", p))
        if gebrauchtwert and bis > gebrauchtwert:
            befunde.append(Befund(FEHLER,
                                  f"Reparatur bis {bis} EUR liegt ueber dem Gebrauchtwert-Bezug "
                                  f"{gebrauchtwert} EUR ({int(GEBRAUCHT_ANTEIL * 100)} Prozent des "
                                  f"heutigen Neupreises). Eine Reparatur, die teurer ist als das "
                                  f"Auto, ist kein Mangel, sondern ein Totalschaden.", p))
        elif gebrauchtwert and bis > gebrauchtwert * MARGE_FRISST_ANTEIL:
            befunde.append(Befund(HINWEIS,
                                  f"Reparatur bis {bis} EUR frisst bei einem Gebrauchtwert von "
                                  f"{gebrauchtwert} EUR die ganze Marge. Bei den Fallen-Modellen "
                                  f"ist genau das die Absicht.", p))
            frisst += 1
    return frisst


def _pruefe_beliebtheit(modell: dict, pfad: str, kundentypen: set[str], regionen: set[str],
                        befunde: list[Befund]) -> None:
    beliebtheit = modell.get("beliebtheit")
    if not isinstance(beliebtheit, dict):
        befunde.append(Befund(FEHLER, "beliebtheit fehlt.", pfad))
        return
    for schluessel, erlaubt in (("kundentypen", kundentypen), ("regionen", regionen)):
        werte = beliebtheit.get(schluessel)
        p = f"{pfad}.beliebtheit.{schluessel}"
        if not isinstance(werte, dict) or not werte:
            befunde.append(Befund(FEHLER, f"{schluessel} fehlt oder ist leer.", p))
            continue
        for name, wert in werte.items():
            if name not in erlaubt:
                befunde.append(Befund(FEHLER, f"'{name}' ist keine Kanon-ID.", p))
            if not isinstance(wert, int) or not 0 <= wert <= 5:
                befunde.append(Befund(FEHLER, f"Wert fuer '{name}' muss 0 bis 5 sein.", p))
    regionswerte = beliebtheit.get("regionen")
    if isinstance(regionswerte, dict) and regionen and set(regionswerte) != regionen:
        fehlend = sorted(regionen - set(regionswerte))
        if fehlend:
            befunde.append(Befund(WARNUNG,
                                  f"Regionen ohne Wert: {', '.join(fehlend)}. Jede Region braucht "
                                  f"eine Zahl, sonst ist die Nachfrage dort undefiniert.",
                                  f"{pfad}.beliebtheit.regionen"))


def _pruefe_unterhalt(modell: dict, pfad: str, benutzte_antriebe: set[str],
                      befunde: list[Befund]) -> None:
    unterhalt = modell.get("unterhaltskosten")
    if not isinstance(unterhalt, dict):
        befunde.append(Befund(FEHLER, "unterhaltskosten fehlt.", pfad))
        return
    for feld in ("steuer_eur_jahr", "versicherung_eur_jahr", "wartung_eur_jahr"):
        wert = unterhalt.get(feld)
        if not isinstance(wert, int) or wert < 0:
            befunde.append(Befund(FEHLER, f"{feld} muss eine Zahl ab 0 sein.",
                                  f"{pfad}.unterhaltskosten"))
    if unterhalt.get("steuer_eur_jahr") == 0 and benutzte_antriebe and \
            "elektro" not in benutzte_antriebe:
        befunde.append(Befund(WARNUNG,
                              "Kfz-Steuer 0 ohne Elektroantrieb. Steuerfrei ist im Spiel nur "
                              "Elektro.", f"{pfad}.unterhaltskosten"))
    if not unterhalt.get("teilepreis_klasse"):
        befunde.append(Befund(FEHLER, "teilepreis_klasse fehlt.", f"{pfad}.unterhaltskosten"))


# ------------------------------------------------------------------------ hauptpruefung

def pruefe_katalog(daten: dict, kanon: dict, basis: str | None = None,
                   kanon_hinweis: str = "") -> list[Befund]:
    """Alle Pruefungen laufen lassen und die Befunde liefern."""
    befunde: list[Befund] = []
    if kanon_hinweis:
        befunde.append(Befund(WARNUNG,
                              f"Die Vorschlagsdateien unter daten/kanon_vorschlaege/ konnten nicht "
                              f"zusammengefuehrt werden, geprueft wurde nur gegen daten/kanon.json. "
                              f"Grund: {kanon_hinweis}", "daten/kanon_vorschlaege"))
    _pruefe_kopf(daten, kanon, befunde)
    zusatz = _zusatz_maengel(daten, befunde)

    marken_segmente = _marken_segmente(kanon)
    anker = _segment_anker(kanon)
    kanon_maengel = _kanon_maengel(kanon)
    karosserieformen = _kanon_ids(kanon, "karosserieformen")
    antrieb_ids = _kanon_ids(kanon, "antriebe")
    pruefstufen = _kanon_ids(kanon, "pruefstufen")
    kundentypen = _kanon_ids(kanon, "kundentypen")
    regionen = _regionen(kanon)
    segmente = set(anker) | _kanon_ids(kanon, "segmente")

    modelle = daten.get("modelle")
    if not isinstance(modelle, list):
        befunde.append(Befund(FEHLER, "modelle fehlt oder ist keine Liste.", "modelle"))
        return befunde

    unten, oben = MODELLE_GESAMT_SPANNE
    if not unten <= len(modelle) <= oben:
        befunde.append(Befund(FEHLER,
                              f"{len(modelle)} Modelle - die Aufgabe verlangt {unten} bis {oben}.",
                              "modelle"))

    ids: dict[str, int] = {}
    namen: list[str] = []
    frisst_gesamt = 0

    for index, modell in enumerate(modelle):
        pfad = f"modelle[{index}]"
        if not isinstance(modell, dict):
            befunde.append(Befund(FEHLER, "Modell muss ein Objekt sein.", pfad))
            continue
        for feld in PFLICHTFELDER:
            if feld not in modell or modell[feld] in (None, "", [], {}):
                befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt oder ist leer.", pfad))
        mid = modell.get("id")
        if isinstance(mid, str):
            pfad = f"modelle[{index}] {mid}"
            if not ID_MUSTER.match(mid):
                befunde.append(Befund(FEHLER,
                                      f"ID '{mid}' verstoesst gegen die ID-Regeln des Kanons "
                                      f"(nur a-z, 0-9, Unterstrich, hoechstens 48 Zeichen).", pfad))
            if mid in ids:
                befunde.append(Befund(FEHLER,
                                      f"ID '{mid}' kommt doppelt vor (auch in "
                                      f"modelle[{ids[mid]}]).", pfad))
            else:
                ids[mid] = index

        marke = modell.get("marke")
        if marke not in marken_segmente:
            befunde.append(Befund(FEHLER, f"Unbekannte Marke '{marke}'.", pfad))
        elif isinstance(mid, str) and not mid.startswith(f"{marke}_"):
            befunde.append(Befund(FEHLER,
                                  f"ID '{mid}' beginnt nicht mit der Marken-ID '{marke}_'.", pfad))

        segment = modell.get("segment")
        if segment not in segmente:
            befunde.append(Befund(FEHLER, f"Unbekanntes Segment '{segment}'.", pfad))
        elif marke in marken_segmente and marken_segmente[marke] \
                and segment not in marken_segmente[marke]:
            befunde.append(Befund(FEHLER,
                                  f"Segment '{segment}' steht nicht in der Segmentliste der Marke "
                                  f"'{marke}' ({', '.join(sorted(marken_segmente[marke]))}). "
                                  f"Der Kanon legt fest, in welchen Segmenten eine Marke baut.",
                                  pfad))

        formen = modell.get("karosserieformen")
        if not isinstance(formen, list) or not formen:
            befunde.append(Befund(FEHLER, "karosserieformen fehlt oder ist leer.", pfad))
        else:
            for form in formen:
                if form not in karosserieformen:
                    befunde.append(Befund(FEHLER, f"Unbekannte Karosserieform '{form}'.", pfad))
            if len(set(formen)) != len(formen):
                befunde.append(Befund(FEHLER, "karosserieformen enthaelt Dubletten.", pfad))

        name = modell.get("name")
        if isinstance(name, str) and name:
            namen.append(name)

        if modell.get("wertverlust_klasse") not in WERTVERLUST_KLASSEN:
            befunde.append(Befund(FEHLER,
                                  f"wertverlust_klasse '{modell.get('wertverlust_klasse')}' ist "
                                  f"keiner der erlaubten Werte "
                                  f"({', '.join(WERTVERLUST_KLASSEN)}).", pfad))
        if modell.get("seltenheit") not in SELTENHEITEN:
            befunde.append(Befund(FEHLER,
                                  f"seltenheit '{modell.get('seltenheit')}' ist keiner der "
                                  f"erlaubten Werte ({', '.join(SELTENHEITEN)}).", pfad))
        if modell.get("sammlerstatus") not in SAMMLERSTATUS:
            befunde.append(Befund(FEHLER,
                                  f"sammlerstatus '{modell.get('sammlerstatus')}' ist keiner der "
                                  f"erlaubten Werte ({', '.join(SAMMLERSTATUS)}).", pfad))
        rollen = modell.get("rollen")
        if not isinstance(rollen, list) or not rollen:
            befunde.append(Befund(FEHLER, "rollen fehlt oder ist leer.", pfad))
        else:
            for rolle in rollen:
                if rolle not in ROLLEN:
                    befunde.append(Befund(FEHLER, f"Unbekannte Rolle '{rolle}'.", pfad))

        zuv = modell.get("zuverlaessigkeit")
        if not isinstance(zuv, int) or not 1 <= zuv <= 5:
            befunde.append(Befund(FEHLER, "zuverlaessigkeit muss 1 bis 5 sein.", pfad))

        fahrleistung = modell.get("typische_jahresfahrleistung_km")
        if not isinstance(fahrleistung, int) or fahrleistung <= 0:
            befunde.append(Befund(FEHLER,
                                  "typische_jahresfahrleistung_km muss eine positive Zahl sein.",
                                  pfad))
        elif not FAHRLEISTUNG_SPANNE[0] <= fahrleistung <= FAHRLEISTUNG_SPANNE[1]:
            befunde.append(Befund(WARNUNG,
                                  f"typische_jahresfahrleistung_km {fahrleistung} liegt ausserhalb "
                                  f"{FAHRLEISTUNG_SPANNE[0]} bis {FAHRLEISTUNG_SPANNE[1]} km.",
                                  pfad))

        besonderheiten = modell.get("besonderheiten")
        if not isinstance(besonderheiten, list) or not besonderheiten:
            befunde.append(Befund(FEHLER, "besonderheiten fehlt oder ist leer.", pfad))
        charakter = modell.get("charakter")
        if not isinstance(charakter, str) or len(charakter) < 20:
            befunde.append(Befund(FEHLER, "charakter fehlt oder ist zu kurz fuer einen Satz.",
                                  pfad))

        nachfolger = modell.get("nachfolger")
        if nachfolger and not isinstance(nachfolger, str):
            befunde.append(Befund(FEHLER, "nachfolger muss eine Modell-ID sein.", pfad))

        _pruefe_bauzeitraum(modell, pfad, befunde)
        benutzte_antriebe = _pruefe_antriebe(modell, pfad, antrieb_ids, befunde)
        gebrauchtwert = _pruefe_preise(modell, pfad, daten, anker, befunde)
        frisst_gesamt += _pruefe_maengel(modell, pfad, gebrauchtwert, kanon_maengel, zusatz,
                                         pruefstufen, benutzte_antriebe, befunde)
        _pruefe_beliebtheit(modell, pfad, kundentypen, regionen, befunde)
        _pruefe_unterhalt(modell, pfad, benutzte_antriebe, befunde)

    # Nachfolger-Verweise
    for index, modell in enumerate(modelle):
        if not isinstance(modell, dict):
            continue
        nachfolger = modell.get("nachfolger")
        if isinstance(nachfolger, str) and nachfolger and nachfolger not in ids:
            befunde.append(Befund(FEHLER, f"nachfolger '{nachfolger}' ist kein Modell dieser "
                                          f"Datei.", f"modelle[{index}]"))

    gezaehlt = zaehlung([m for m in modelle if isinstance(m, dict)])

    # Modelle je Marke
    m_unten, m_oben = MODELLE_JE_MARKE_SPANNE
    for marke in sorted(marken_segmente):
        n = gezaehlt["je_marke"].get(marke, 0)
        if n == 0:
            befunde.append(Befund(FEHLER,
                                  f"Marke '{marke}' hat kein einziges Modell. Alle "
                                  f"Kanon-Marken muessen besetzt sein.", "modelle"))
        elif not m_unten <= n <= m_oben:
            befunde.append(Befund(FEHLER,
                                  f"Marke '{marke}' hat {n} Modelle - erlaubt sind {m_unten} "
                                  f"bis {m_oben}.", "modelle"))
    for marke in sorted(set(gezaehlt["je_marke"]) - set(marken_segmente)):
        befunde.append(Befund(FEHLER, f"Marke '{marke}' steht nicht im Kanon.", "modelle"))

    # Segmente ohne Modell
    for segment in sorted(segmente):
        if gezaehlt["je_segment"].get(segment, 0) == 0:
            befunde.append(Befund(FEHLER,
                                  f"Segment '{segment}' hat kein Modell. Jedes Kanon-Segment "
                                  f"braucht mindestens eines, sonst hat die Sammelachse "
                                  f"'Segmente' eine Luecke, die kein Spieler fuellen kann.",
                                  "modelle"))

    # Jahrzehnte ohne Modell
    for jz, n in gezaehlt["modelle_je_jahrzehnt"].items():
        if n == 0:
            befunde.append(Befund(FEHLER,
                                  f"Kein Modell wurde in den {jz} Jahren gebaut. Die Sammelachse "
                                  f"'Baujahrzehnte' haette dann ein unfuellbares Feld.", "modelle"))

    # Anteil Sammlerstuecke
    anzahl = len([m for m in modelle if isinstance(m, dict)])
    sammler = anzahl - gezaehlt["je_sammlerstatus"].get("nein", 0)
    if anzahl:
        anteil = sammler / anzahl
        if not SAMMLER_ANTEIL_SPANNE[0] <= anteil <= SAMMLER_ANTEIL_SPANNE[1]:
            befunde.append(Befund(WARNUNG,
                                  f"Anteil Sammlerfahrzeuge (Youngtimer, Oldtimer, Kultmodell) "
                                  f"{anteil * 100:.1f} Prozent liegt ausserhalb von "
                                  f"{SAMMLER_ANTEIL_SPANNE[0] * 100:.0f} bis "
                                  f"{SAMMLER_ANTEIL_SPANNE[1] * 100:.0f} Prozent.", "modelle"))

    # Mindestzahl je Rolle
    for rolle, minimum in sorted(ROLLEN_MINDESTZAHL.items()):
        n = gezaehlt["je_rolle"].get(rolle, 0)
        if n < minimum:
            befunde.append(Befund(FEHLER,
                                  f"Nur {n} Modelle mit der Rolle '{rolle}' - die Aufgabe verlangt "
                                  f"mindestens {minimum}.", "modelle"))

    # Zaehlblock in der Datei nachrechnen
    in_datei = daten.get("zaehlung")
    if not isinstance(in_datei, dict):
        befunde.append(Befund(WARNUNG, "Kein Block 'zaehlung' in der Datei.", "zaehlung"))
    else:
        for schluessel, wert in gezaehlt.items():
            if schluessel in in_datei and in_datei[schluessel] != wert:
                befunde.append(Befund(FEHLER,
                                      f"zaehlung.{schluessel} in der Datei stimmt nicht mit der "
                                      f"Nachrechnung ueberein. Datei: {in_datei[schluessel]}, "
                                      f"gerechnet: {wert}.", "zaehlung"))

    # Namenspruefung
    if basis:
        pfad = os.path.join(basis, PRUEFUNGSDATEI)
        if not os.path.exists(pfad):
            befunde.append(Befund(HINWEIS,
                                  f"{PRUEFUNGSDATEI} fehlt - die Namenspruefung kann nicht "
                                  f"gegengelesen werden.", PRUEFUNGSDATEI))
        else:
            with open(pfad, "r", encoding="utf-8") as f:
                text = f.read()
            fehlend = sorted({n for n in namen if n not in text})
            if fehlend:
                befunde.append(Befund(WARNUNG,
                                      f"{len(fehlend)} Modellnamen stehen nicht in "
                                      f"{PRUEFUNGSDATEI}: {', '.join(fehlend[:12])}"
                                      f"{' ...' if len(fehlend) > 12 else ''}", PRUEFUNGSDATEI))

    if frisst_gesamt:
        befunde.append(Befund(HINWEIS,
                              f"{frisst_gesamt} Einzelreparaturen kosten mehr als "
                              f"{int(MARGE_FRISST_ANTEIL * 100)} Prozent des Gebrauchtwerts. "
                              f"Das ist die Zahl, an der sich die Fallen-Modelle erkennen.",
                              "modelle"))
    return befunde


# -------------------------------------------------------------------------- ausgabe

def tabelle(daten: dict) -> str:
    """Uebersichtstabelle: je Marke, je Segment, je Jahrzehnt, je Rolle."""
    modelle = [m for m in daten.get("modelle", []) if isinstance(m, dict)]
    z = zaehlung(modelle)
    zeilen: list[str] = []

    zeilen.append("")
    zeilen.append(f"UEBERSICHT: {z['modelle_gesamt']} Modelle")
    zeilen.append("")
    zeilen.append("Marke        Mod  Segmente                              Preis heute (EUR)   Zuv  Sammler")
    zeilen.append("-" * 100)
    for marke in sorted(z["je_marke"]):
        eigene = [m for m in modelle if m.get("marke") == marke]
        segs = sorted({m.get("segment", "?") for m in eigene})
        preise = [m["neupreis_heute_vergleich"] for m in eigene
                  if isinstance(m.get("neupreis_heute_vergleich"), int)]
        zuv = [m["zuverlaessigkeit"] for m in eigene if isinstance(m.get("zuverlaessigkeit"), int)]
        sammler = sum(1 for m in eigene if m.get("sammlerstatus") != "nein")
        spanne = f"{min(preise):>7} - {max(preise):>7}" if preise else "        -        "
        schnitt = f"{sum(zuv) / len(zuv):.1f}" if zuv else "  -"
        segtext = ", ".join(segs)
        if len(segtext) > 36:
            segtext = segtext[:33] + "..."
        zeilen.append(f"{marke:<12} {len(eigene):>3}  {segtext:<36}  {spanne}   {schnitt}  "
                      f"{sammler:>3}")

    zeilen.append("")
    zeilen.append("Segment                Modelle   Neupreis-Spanne (EUR)")
    zeilen.append("-" * 100)
    for segment in sorted(z["je_segment"]):
        eigene = [m for m in modelle if m.get("segment") == segment]
        preise = [m["neupreis_heute_vergleich"] for m in eigene
                  if isinstance(m.get("neupreis_heute_vergleich"), int)]
        spanne = f"{min(preise):>7} - {max(preise):>7}" if preise else "-"
        zeilen.append(f"{segment:<22} {len(eigene):>7}   {spanne}")

    zeilen.append("")
    zeilen.append("Baujahrzehnt   Modelle im Bau")
    zeilen.append("-" * 100)
    for jz, n in z["modelle_je_jahrzehnt"].items():
        balken = "#" * n
        zeilen.append(f"{jz:<14} {n:>3}  {balken}")

    zeilen.append("")
    zeilen.append("Rolle                  Modelle")
    zeilen.append("-" * 100)
    for rolle in sorted(z["je_rolle"]):
        namen = sorted(f"{m.get('marke')} {m.get('name')}" for m in modelle
                       if rolle in (m.get("rollen") or []))
        zeilen.append(f"{rolle:<22} {len(namen):>3}  {', '.join(namen[:6])}"
                      f"{' ...' if len(namen) > 6 else ''}")

    zeilen.append("")
    zeilen.append("Sammlerstatus          Modelle")
    zeilen.append("-" * 100)
    for status in sorted(z["je_sammlerstatus"]):
        zeilen.append(f"{status:<22} {z['je_sammlerstatus'][status]:>3}")
    zeilen.append("")
    return "\n".join(zeilen)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Fahrzeugkatalog pruefen (daten/fahrzeuge.json).")
    parser.add_argument("--basis", default=None, help="Projektordner Autohaus/")
    parser.add_argument("--kurz", action="store_true", help="Nur Befunde und Ergebniszeile")
    parser.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    parser.add_argument("--tabelle", action="store_true", help="Nur die Uebersichtstabelle")
    args = parser.parse_args(argv)

    basis = args.basis or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

    try:
        kanon, kanon_hinweis = lade_kanon_robust(basis)
        daten = lies_katalog(basis)
    except (KanonFehler, OSError, json.JSONDecodeError) as e:
        print(f"FEHLER: {e}")
        return 1

    if args.tabelle:
        print(tabelle(daten))
        return 0

    befunde = pruefe_katalog(daten, kanon, basis, kanon_hinweis)
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]

    for stufe, liste in ((FEHLER, fehler), (WARNUNG, warnungen), (HINWEIS, hinweise)):
        if not liste:
            continue
        print(f"\n--- {stufe} ({len(liste)}) ---")
        for b in liste:
            print(f"  {b}")

    if not args.kurz:
        print(tabelle(daten))

    print(f"\nErgebnis: {len(fehler)} Fehler, {len(warnungen)} Warnungen, "
          f"{len(hinweise)} Hinweise.")
    if fehler:
        print("NICHT IN ORDNUNG.")
        return 1
    if args.streng and warnungen:
        print("NICHT IN ORDNUNG (--streng: Warnungen zaehlen wie Fehler).")
        return 1
    print("IN ORDNUNG: keine Fehler gefunden.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
