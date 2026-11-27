#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Auswertung der Steam-Erfolgsquoten (Benchmark fuer das Projekt "Autohaus").

Arbeitet **offline** aus den Rohdaten unter ``rohdaten/*.json`` und schreibt
``ergebnisse.json``. Keine Netzzugriffe, nur Standardbibliothek.

Aufruf:
    python3 auswertung.py                 # liest ./rohdaten, schreibt ./ergebnisse.json
    python3 auswertung.py --rohdaten DIR --ausgabe DATEI
    python3 auswertung.py --bericht       # zusaetzlich Kurzbericht auf der Konsole

Wichtige Einschraenkung (gilt fuer alle Zahlen hier): Die Steam-Quote eines
Erfolgs ist der Anteil der *Besitzer mit Statistiken* des Spiels, die ihn
freigeschaltet haben - nicht der Anteil derjenigen, die wirklich gespielt
haben. Kurzspieler, Verschenkte Kopien und Bundle-Kaeufer senken alle Quoten.
Vergleiche zwischen Spielen sind daher grob, nicht exakt.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import statistics
import sys
from typing import Any

# --------------------------------------------------------------------------
# Rohdaten lesen
# --------------------------------------------------------------------------

def lade_rohdaten(ordner: str) -> list[dict[str, Any]]:
    """Liest alle <appid>.json aus ``ordner``, sortiert nach appid."""
    dateien = sorted(
        f for f in os.listdir(ordner) if f.endswith(".json") and not f.startswith("_")
    )
    rohdaten = []
    for name in dateien:
        with open(os.path.join(ordner, name), encoding="utf-8") as f:
            rohdaten.append(json.load(f))
    return rohdaten


def erfolge_aus_roh(roh: dict[str, Any]) -> list[dict[str, Any]]:
    """Zieht die Liste [{name, percent}] aus einer Rohdatei. Leer, wenn keine."""
    quoten = roh.get("rohdaten_quoten")
    if not quoten:
        return []
    liste = (quoten.get("achievementpercentages") or {}).get("achievements") or []
    ergebnis = []
    for e in liste:
        try:
            ergebnis.append({"name": str(e["name"]), "quote": float(e["percent"])})
        except (KeyError, TypeError, ValueError):
            continue
    return ergebnis


# --------------------------------------------------------------------------
# Typ-Heuristik anhand der internen Erfolgsnamen
# --------------------------------------------------------------------------
# ACHTUNG: Das ist eine *Schaetzung* aus dem internen Namen, nicht die
# tatsaechliche Erfolgsbedingung. Interne Namen sind frei gewaehlt; viele
# Entwickler verwenden nichtssagende Namen (ACH_01, NEW_ACHIEVEMENT_1_42).
# Jede Zuordnung ist deshalb mit einer Sicherheit versehen:
#   "hoch"    - eindeutiges Muster (z. B. abschliessende Zahl >= 10)
#   "mittel"  - Schluesselwort im Namen
#   "keine"   - nichtssagender Name, Typ "unklar"
# Die Ergebnisse taugen fuer Verteilungsaussagen, nicht fuer Einzelurteile.

TYP_ERSTMAL = "erstmal"            # Erstmal-Aktion ("mach X zum ersten Mal")
TYP_SERIE_KLEIN = "serie_klein"    # kleine Serie (Zahl 2-9)
TYP_SERIE_GROSS = "serie_gross"    # grosse Serie / Grind-Verdacht (Zahl >= 10)
TYP_STORY = "story"                # Story, Kapitel, Abschluss
TYP_SAMMLUNG = "sammlung"          # Sammlung, Vollstaendigkeit
TYP_HERAUSFORDERUNG = "herausforderung"
TYP_ENTDECKUNG = "entdeckung"      # Entdeckung / Humor / Geheimnis
TYP_UNKLAR = "unklar"

TYPEN = [
    TYP_ERSTMAL,
    TYP_SERIE_KLEIN,
    TYP_SERIE_GROSS,
    TYP_STORY,
    TYP_SAMMLUNG,
    TYP_HERAUSFORDERUNG,
    TYP_ENTDECKUNG,
    TYP_UNKLAR,
]

# Schluesselwoerter, klein geschrieben, als Teilstring geprueft.
WORT_STORY = (
    "story", "chapter", "kapitel", "episode", "act_", "_act", "prolog",
    "ending", "finale", "campaign", "kampagne", "mission", "quest",
    "tutorial", "intro", "beat", "defeat", "boss", "final", "credits",
    "escape", "survive_day", "graduate",
)
WORT_SAMMLUNG = (
    "collect", "all_", "_all", "complete_all", "every", "full_", "_full",
    "sammlung", "album", "catalog", "katalog", "set_", "_set", "library",
    "encyclopedia", "unlock_all", "dex", "gallery", "museum", "komplett",
)
WORT_HERAUS = (
    "perfect", "nodamage", "no_damage", "without", "challenge", "hardcore",
    "hard_", "nightmare", "master", "expert", "speedrun", "under_", "flawless",
    "nohit", "no_hit", "nodeath", "no_death", "survive", "streak", "combo",
    "highscore", "record", "rank_s", "platin", "untouchable",
)
WORT_ENTDECKUNG = (
    "secret", "geheim", "easter", "egg", "fun", "funny", "lol", "oops",
    "fail", "death", "died", "crash", "joke", "surprise", "discover",
    "hidden", "curious", "accident", "whoops", "ouch",
)
WORT_ERSTMAL = ("first", "erste", "début", "debut", "begin", "start", "welcome", "hello")

# Nichtssagende Namen: ACH_1, TROPHY_32, achievement55, NEW_ACHIEVEMENT_1_12,
# CSD3_ACHIEVE_40, Achievement_14130004 ... Viele Entwickler nummerieren ihre
# Erfolge nur durch. Aus solchen Namen laesst sich **nichts** ableiten; sie
# duerfen weder einen Typ bekommen noch als Serie gezaehlt werden.
GENERISCHE_WOERTER = {
    "a", "ach", "achiev", "achieve", "achievement", "achievements", "achiv",
    "award", "csd", "dlc", "erfolg", "ex", "exp", "id", "new", "steam", "t",
    "trophies", "trophy", "unlock", "vsv", "xp", "nr", "no", "num",
}
RE_ZAHLEN = re.compile(r"\d+")
RE_WORT = re.compile(r"[a-z]+")


def ist_nichtssagend(name: str) -> bool:
    """True, wenn der Name nur aus generischen Woertern und Zahlen besteht."""
    woerter = RE_WORT.findall(name.lower())
    if not woerter:
        return True
    return all(w in GENERISCHE_WOERTER for w in woerter)


def zahlen_im_namen(name: str) -> list[int]:
    """Alle Zahlen im Namen, ohne reine Jahreszahlen (1900-2099)."""
    roh = [int(z) for z in RE_ZAHLEN.findall(name)]
    return [z for z in roh if not (1900 <= z <= 2099 and len(str(z)) == 4)]


def bestimme_typ(name: str) -> tuple[str, str, str]:
    """Schaetzt (Typ, Sicherheit, Begruendung) aus dem internen Erfolgsnamen."""
    k = name.lower()

    if ist_nichtssagend(name):
        return TYP_UNKLAR, "keine", "nichtssagender interner Name (nur durchnummeriert)"

    zahlen = zahlen_im_namen(name)
    hoechste = max(zahlen) if zahlen else None

    # 1) Zahl im Namen schlaegt Schluesselwoerter: das ist das klarste Signal
    #    fuer Serien ("washcar_100") bzw. Erstmal-Aktionen ("buycar_1").
    if hoechste is not None:
        if hoechste >= 10:
            return (
                TYP_SERIE_GROSS,
                "hoch",
                f"Zahl {hoechste} im Namen -> Serie/Grind-Verdacht",
            )
        if hoechste == 1 and len(zahlen) == 1:
            return TYP_ERSTMAL, "hoch", "Zahl 1 im Namen -> erste Aktion"
        if 2 <= hoechste <= 9:
            return (
                TYP_SERIE_KLEIN,
                "mittel",
                f"Zahl {hoechste} im Namen -> kleine Serie oder Stufe",
            )

    # 2) Schluesselwoerter, in fester Reihenfolge (erste Treffer gewinnt)
    for woerter, typ in (
        (WORT_ERSTMAL, TYP_ERSTMAL),
        (WORT_SAMMLUNG, TYP_SAMMLUNG),
        (WORT_HERAUS, TYP_HERAUSFORDERUNG),
        (WORT_ENTDECKUNG, TYP_ENTDECKUNG),
        (WORT_STORY, TYP_STORY),
    ):
        for w in woerter:
            if w in k:
                return typ, "mittel", f"Schluesselwort {w!r} im Namen"

    return TYP_UNKLAR, "keine", "kein Muster erkannt"


# --------------------------------------------------------------------------
# Kennzahlen
# --------------------------------------------------------------------------

def anteil_unter(quoten: list[float], grenze: float) -> float:
    """Anteil der Erfolge mit Quote < grenze, in Prozent, auf 1 Stelle."""
    if not quoten:
        return 0.0
    return round(100.0 * sum(1 for q in quoten if q < grenze) / len(quoten), 1)


def schiefe(werte: list[float]) -> float | None:
    """Stichproben-Schiefe (Fisher-Pearson, g1). None bei n < 3 oder sd 0."""
    n = len(werte)
    if n < 3:
        return None
    m = statistics.fmean(werte)
    sd = statistics.pstdev(werte)
    if sd == 0:
        return None
    return round(sum(((x - m) / sd) ** 3 for x in werte) / n, 3)


def pearson(xs: list[float], ys: list[float]) -> float | None:
    """Pearson-Korrelation. None, wenn nicht berechenbar."""
    n = len(xs)
    if n < 3 or n != len(ys):
        return None
    mx, my = statistics.fmean(xs), statistics.fmean(ys)
    zx = [x - mx for x in xs]
    zy = [y - my for y in ys]
    nenner = math.sqrt(sum(a * a for a in zx)) * math.sqrt(sum(b * b for b in zy))
    if nenner == 0:
        return None
    return round(sum(a * b for a, b in zip(zx, zy)) / nenner, 3)


def raenge(werte: list[float]) -> list[float]:
    """Raenge mit Mittelwert bei Bindungen (fuer Spearman)."""
    paare = sorted(range(len(werte)), key=lambda i: werte[i])
    r = [0.0] * len(werte)
    i = 0
    while i < len(paare):
        j = i
        while j + 1 < len(paare) and werte[paare[j + 1]] == werte[paare[i]]:
            j += 1
        mittel = (i + j) / 2.0 + 1.0
        for k in range(i, j + 1):
            r[paare[k]] = mittel
        i = j + 1
    return r


def spearman(xs: list[float], ys: list[float]) -> float | None:
    """Spearman-Rangkorrelation."""
    if len(xs) < 3 or len(xs) != len(ys):
        return None
    return pearson(raenge(xs), raenge(ys))


def histogramm(werte: list[float], kanten: list[float]) -> list[dict[str, Any]]:
    """Haeufigkeiten in den Klassen [kanten[i], kanten[i+1])."""
    aus = []
    for i in range(len(kanten) - 1):
        u, o = kanten[i], kanten[i + 1]
        if i == len(kanten) - 2:
            anzahl = sum(1 for w in werte if u <= w <= o)
        else:
            anzahl = sum(1 for w in werte if u <= w < o)
        aus.append(
            {
                "von": u,
                "bis": o,
                "anzahl": anzahl,
                "anteil_prozent": round(100.0 * anzahl / len(werte), 1) if werte else 0.0,
            }
        )
    return aus


KANTEN = [0, 1, 2, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100]


def werte_spiel(roh: dict[str, Any]) -> dict[str, Any]:
    """Alle Kennzahlen fuer ein Spiel."""
    erfolge = erfolge_aus_roh(roh)
    store = roh.get("rohdaten_store_auszug") or {}
    gesamt_store = (store.get("achievements") or {}).get("total")

    basis = {
        "appid": roh.get("appid"),
        "name": store.get("name") or roh.get("anzeigename"),
        "anzeigename": roh.get("anzeigename"),
        "abrufdatum": roh.get("abrufdatum"),
        "erscheinungsdatum": (store.get("release_date") or {}).get("date"),
        "entwickler": store.get("developers"),
        "genres": [g.get("description") for g in (store.get("genres") or [])],
        "dlc_anzahl": store.get("dlc_anzahl"),
        "anzahl_erfolge_api": len(erfolge),
        "anzahl_erfolge_store": gesamt_store,
        "anzahl_stimmt_ueberein": (
            None if gesamt_store is None else len(erfolge) == gesamt_store
        ),
        "fehler": roh.get("fehler"),
    }

    if not erfolge:
        basis["hat_erfolge"] = False
        basis["hinweis"] = (
            "Keine Erfolgsquoten abrufbar. Der Quoten-Endpunkt antwortet mit "
            "HTTP 403, und die Store-Daten enthalten kein Feld 'achievements' - "
            "beides zusammen spricht dafuer, dass das Spiel keine Steam-Erfolge "
            "hat (nicht gepruefte Restmoeglichkeit: Abruffehler)."
        )
        return basis

    basis["hat_erfolge"] = True
    quoten = sorted((e["quote"] for e in erfolge), reverse=True)
    q = statistics.quantiles(quoten, n=4, method="inclusive") if len(quoten) >= 2 else [None] * 3

    nach_quote = sorted(erfolge, key=lambda e: e["quote"])
    basis.update(
        {
            "mittelwert": round(statistics.fmean(quoten), 2),
            "median": round(statistics.median(quoten), 2),
            "q1": round(q[0], 2) if q[0] is not None else None,
            "q3": round(q[2], 2) if q[2] is not None else None,
            "iqr": round(q[2] - q[0], 2) if q[0] is not None else None,
            "standardabweichung": (
                round(statistics.pstdev(quoten), 2) if len(quoten) >= 2 else None
            ),
            "schiefe": schiefe(quoten),
            "minimum": round(min(quoten), 2),
            "maximum": round(max(quoten), 2),
            "spanne": round(max(quoten) - min(quoten), 2),
            "anteil_unter_50": anteil_unter(quoten, 50),
            "anteil_unter_20": anteil_unter(quoten, 20),
            "anteil_unter_10": anteil_unter(quoten, 10),
            "anteil_unter_5": anteil_unter(quoten, 5),
            "anteil_unter_1": anteil_unter(quoten, 1),
            "anteil_ueber_50": round(100.0 - anteil_unter(quoten, 50), 1),
            "stufen_anteile": stufen_anteile(quoten),
            "vergleichsgruppe": GRUPPEN.get(roh.get("appid")),
            "seltenster": {
                "name": nach_quote[0]["name"],
                "quote": nach_quote[0]["quote"],
            },
            "haeufigster": {
                "name": nach_quote[-1]["name"],
                "quote": nach_quote[-1]["quote"],
            },
        }
    )

    # Typ-Heuristik je Spiel
    typen: dict[str, dict[str, Any]] = {}
    for e in erfolge:
        typ, sicherheit, _ = bestimme_typ(e["name"])
        eintrag = typen.setdefault(typ, {"anzahl": 0, "quoten": [], "sicherheiten": {}})
        eintrag["anzahl"] += 1
        eintrag["quoten"].append(e["quote"])
        eintrag["sicherheiten"][sicherheit] = (
            eintrag["sicherheiten"].get(sicherheit, 0) + 1
        )
    basis["typen"] = {
        typ: {
            "anzahl": d["anzahl"],
            "anteil_prozent": round(100.0 * d["anzahl"] / len(erfolge), 1),
            "mittlere_quote": round(statistics.fmean(d["quoten"]), 2),
            "median_quote": round(statistics.median(d["quoten"]), 2),
            "sicherheiten": d["sicherheiten"],
        }
        for typ, d in sorted(typen.items())
    }
    return basis


def werte_uebergreifend(spiele: list[dict[str, Any]], alle: list[float]) -> dict[str, Any]:
    """Kennzahlen ueber alle Spiele mit Erfolgen hinweg."""
    mit = [s for s in spiele if s.get("hat_erfolge")]
    mittelwerte = [s["mittelwert"] for s in mit]
    anzahlen = [float(s["anzahl_erfolge_api"]) for s in mit]
    minima = [s["minimum"] for s in mit]
    maxima = [s["maximum"] for s in mit]

    aus: dict[str, Any] = {
        "spiele_gesamt": len(spiele),
        "spiele_mit_erfolgen": len(mit),
        "spiele_ohne_erfolge": [
            {"appid": s["appid"], "name": s["name"]}
            for s in spiele
            if not s.get("hat_erfolge")
        ],
        "erfolge_gesamt": len(alle),
        "gepoolte_verteilung": {
            "mittelwert": round(statistics.fmean(alle), 2),
            "median": round(statistics.median(alle), 2),
            "q1": round(statistics.quantiles(alle, n=4, method="inclusive")[0], 2),
            "q3": round(statistics.quantiles(alle, n=4, method="inclusive")[2], 2),
            "standardabweichung": round(statistics.pstdev(alle), 2),
            "schiefe": schiefe(alle),
            "anteil_unter_50": anteil_unter(alle, 50),
            "anteil_unter_20": anteil_unter(alle, 20),
            "anteil_unter_10": anteil_unter(alle, 10),
            "anteil_unter_5": anteil_unter(alle, 5),
            "anteil_unter_1": anteil_unter(alle, 1),
            "histogramm": histogramm(alle, KANTEN),
        },
        "streuung_der_mittelwerte": {
            "kleinster": round(min(mittelwerte), 2),
            "groesster": round(max(mittelwerte), 2),
            "median": round(statistics.median(mittelwerte), 2),
            "mittelwert": round(statistics.fmean(mittelwerte), 2),
            "standardabweichung": round(statistics.pstdev(mittelwerte), 2),
            "q1": round(statistics.quantiles(mittelwerte, n=4, method="inclusive")[0], 2),
            "q3": round(statistics.quantiles(mittelwerte, n=4, method="inclusive")[2], 2),
        },
        "seltenster_erfolg_je_spiel": {
            "median": round(statistics.median(minima), 2),
            "mittelwert": round(statistics.fmean(minima), 2),
            "kleinster": round(min(minima), 2),
            "groesster": round(max(minima), 2),
            "anteil_spiele_unter_1_prozent": round(
                100.0 * sum(1 for m in minima if m < 1.0) / len(minima), 1
            ),
            "anteil_spiele_unter_2_prozent": round(
                100.0 * sum(1 for m in minima if m < 2.0) / len(minima), 1
            ),
            "hinweis": (
                "Die Quote des seltensten Erfolgs ist die *Obergrenze* fuer den "
                "Anteil der Besitzer mit 100 Prozent. Mehr Spieler koennen den "
                "letzten Erfolg nicht haben, als ihn tatsaechlich haben."
            ),
        },
        "haeufigster_erfolg_je_spiel": {
            "median": round(statistics.median(maxima), 2),
            "kleinster": round(min(maxima), 2),
            "groesster": round(max(maxima), 2),
            "hinweis": (
                "Der haeufigste Erfolg ist ein Anhaltspunkt dafuer, wie viele "
                "Besitzer das Spiel ueberhaupt starten und die erste Huerde "
                "nehmen. Werte deutlich unter 90 Prozent zeigen, wie viele "
                "Kaeufer nie richtig anfangen."
            ),
        },
        "zusammenhang_anzahl_mittelwert": {
            "pearson": pearson(anzahlen, mittelwerte),
            "spearman": spearman(anzahlen, mittelwerte),
            "stichprobe": len(mit),
            "deutung_hinweis": (
                "Negative Werte bedeuten: je mehr Erfolge ein Spiel hat, desto "
                "niedriger die mittlere Freischaltquote. Zusammenhang, nicht "
                "Ursache - lange Listen stecken oft in grossen, lange "
                "unterstuetzten Spielen mit vielen Gelegenheitskaeufern."
            ),
        },
        "zusammenhang_anzahl_anteil_unter_5": {
            "pearson": pearson(anzahlen, [s["anteil_unter_5"] for s in mit]),
            "spearman": spearman(anzahlen, [s["anteil_unter_5"] for s in mit]),
        },
    }

    # Typen ueber alle Spiele
    typ_sammel: dict[str, list[float]] = {}
    for s in mit:
        for typ, d in (s.get("typen") or {}).items():
            typ_sammel.setdefault(typ, []).extend([d["mittlere_quote"]] * d["anzahl"])
    aus["typen_uebergreifend"] = {
        typ: {
            "erfolge": len(werte),
            "mittlere_quote_gewichtet": round(statistics.fmean(werte), 2),
        }
        for typ, werte in sorted(typ_sammel.items())
    }
    aus["typen_uebergreifend_hinweis"] = (
        "Die Typen sind aus den internen Erfolgsnamen *geschaetzt* (siehe "
        "bestimme_typ). Nichtssagende Namen landen in 'unklar'. Fuer "
        "Einzelerfolge ist die Zuordnung unsicher, fuer Verteilungen taugt sie."
    )
    return aus


# --------------------------------------------------------------------------
# Vergleichsgruppen
# --------------------------------------------------------------------------
# Die Einteilung ist eine *Einschaetzung* (Vorschlag), kein Steam-Merkmal.
# Sie dient dazu, die fuer "Autohaus" wirklich passende Vergleichsgruppe
# (Laden- und Haendlersimulationen) von grossen Management-Spielen zu trennen.

GRUPPEN: dict[int, str] = {
    # Laden-, Handels- und Haendlersimulationen (naechste Verwandte)
    2248760: "handel_laden",   # Car For Sale Simulator
    2670630: "handel_laden",   # Supermarket Simulator
    2709570: "handel_laden",   # Supermarket Together
    3070070: "handel_laden",   # TCG Card Shop Simulator
    1149620: "handel_laden",   # Gas Station Simulator
    1563180: "handel_laden",   # Internet Cafe Simulator 2
    949290: "handel_laden",    # Winkeltje
    1139980: "handel_laden",   # Travellers Rest
    1258080: "handel_laden",   # Shop Titans
    1874490: "handel_laden",   # Potionomics
    606150: "handel_laden",    # Moonlighter
    70400: "handel_laden",     # Recettear
    770810: "handel_laden",    # Good Pizza, Great Pizza
    1338330: "handel_laden",   # Lemon Cake
    1331550: "handel_laden",   # Big Ambitions
    3298720: "handel_laden",   # Fish Shop Simulator
    1904360: "handel_laden",   # Pawn Shop Simulator
    682990: "handel_laden",    # Drug Dealer Simulator
    # Auto- und Werkstattspiele
    1190000: "auto_werkstatt",  # CMS 2021
    645630: "auto_werkstatt",   # CMS 2018
    1433570: "auto_werkstatt",  # Car Detailing Simulator
    671970: "auto_werkstatt",   # Junkyard Simulator
    516750: "auto_werkstatt",   # My Summer Car
    1369670: "auto_werkstatt",  # Motor Town
    976590: "auto_werkstatt",   # Bus Simulator 21
    # Taetigkeits-/Auftragssimulationen
    1290000: "taetigkeit",      # PowerWash Simulator
    2968420: "taetigkeit",      # PowerWash Simulator 2
    613100: "taetigkeit",       # House Flipper
    1190970: "taetigkeit",      # House Flipper 2
    1000030: "taetigkeit",      # Cook, Serve, Delicious! 3
    1599600: "taetigkeit",      # PlateUp!
    # Grosse Management-/Aufbauspiele
    535930: "management_gross",   # Two Point Hospital
    703080: "management_gross",   # Planet Zoo
    255710: "management_gross",   # Cities: Skylines
    949230: "management_gross",   # Cities: Skylines II
    289070: "management_gross",   # Civilization VI
    239820: "management_gross",   # Game Dev Tycoon
    362620: "management_gross",   # Software Inc.
    # Zum Vergleich: gelobte Spiele mit anderem Schwerpunkt
    413150: "vergleich_andere",   # Stardew Valley
    1868140: "vergleich_andere",  # Dave the Diver
    1794680: "vergleich_andere",  # Vampire Survivors
    239030: "vergleich_andere",   # Papers, Please
}

# Seltenheitsstufen fuer die Kalibrierung (Untergrenze einschliesslich)
STUFEN = [
    ("haeufig_ueber_50", 50.0, 100.01),
    ("mittel_20_bis_50", 20.0, 50.0),
    ("selten_5_bis_20", 5.0, 20.0),
    ("sehr_selten_unter_5", -0.01, 5.0),
]


def stufen_anteile(quoten: list[float]) -> dict[str, float]:
    """Anteil der Erfolge je Seltenheitsstufe, in Prozent."""
    n = len(quoten)
    if not n:
        return {s[0]: 0.0 for s in STUFEN}
    return {
        name: round(100.0 * sum(1 for q in quoten if u <= q < o) / n, 1)
        for name, u, o in STUFEN
    }


def werte_gruppen(rohdaten: list[dict[str, Any]], spiele: list[dict[str, Any]]) -> dict[str, Any]:
    """Kennzahlen je Vergleichsgruppe plus die Stufenanteile je Spiel."""
    nach_appid = {s["appid"]: s for s in spiele}
    quoten_je_spiel = {
        r["appid"]: [e["quote"] for e in erfolge_aus_roh(r)] for r in rohdaten
    }

    gruppen: dict[str, dict[str, Any]] = {}
    for appid, gruppe in GRUPPEN.items():
        q = quoten_je_spiel.get(appid) or []
        if not q:
            continue
        g = gruppen.setdefault(
            gruppe, {"spiele": [], "alle_quoten": [], "mittelwerte": [], "anzahlen": []}
        )
        g["spiele"].append(
            {
                "appid": appid,
                "name": nach_appid[appid]["name"],
                "anzahl": len(q),
                "mittelwert": round(statistics.fmean(q), 2),
                "median": round(statistics.median(q), 2),
                "minimum": round(min(q), 2),
                "maximum": round(max(q), 2),
                "stufen_anteile": stufen_anteile(q),
            }
        )
        g["alle_quoten"].extend(q)
        g["mittelwerte"].append(statistics.fmean(q))
        g["anzahlen"].append(len(q))

    aus: dict[str, Any] = {}
    for name, g in sorted(gruppen.items()):
        q = g["alle_quoten"]
        # Median der je-Spiel-Stufenanteile: robuster als der gepoolte Anteil,
        # weil grosse Spiele die Summe sonst dominieren.
        stufen_median = {
            s[0]: round(
                statistics.median([sp["stufen_anteile"][s[0]] for sp in g["spiele"]]), 1
            )
            for s in STUFEN
        }
        aus[name] = {
            "spiele_anzahl": len(g["spiele"]),
            "erfolge_gesamt": len(q),
            "anzahl_erfolge_median": round(statistics.median(g["anzahlen"]), 1),
            "anzahl_erfolge_spanne": [min(g["anzahlen"]), max(g["anzahlen"])],
            "mittelwert_gepoolt": round(statistics.fmean(q), 2),
            "median_gepoolt": round(statistics.median(q), 2),
            "mittelwert_je_spiel_median": round(statistics.median(g["mittelwerte"]), 2),
            "stufen_anteile_gepoolt": stufen_anteile(q),
            "stufen_anteile_median_je_spiel": stufen_median,
            "seltenster_median": round(
                statistics.median([sp["minimum"] for sp in g["spiele"]]), 2
            ),
            "haeufigster_median": round(
                statistics.median([sp["maximum"] for sp in g["spiele"]]), 2
            ),
            "spiele": sorted(g["spiele"], key=lambda s: -s["mittelwert"]),
        }
    aus["_hinweis"] = (
        "Die Gruppenzuordnung ist eine Einschaetzung des Autors (Vorschlag), "
        "kein Steam-Merkmal. Sie steht in GRUPPEN und ist aenderbar. "
        "'handel_laden' ist die fuer 'Autohaus' naechste Vergleichsgruppe."
    )
    return aus


# --------------------------------------------------------------------------
# Serien ueber alle Spiele: wie viele Spieler erreichen die letzte Stufe?
# --------------------------------------------------------------------------

def finde_serien(erfolge: list[dict[str, Any]], mindest_stufen: int = 2) -> list[dict[str, Any]]:
    """Gruppiert Erfolge mit gleichem Namensstamm und verschiedenen Zahlen.

    Beispiel: washcar_1 / washcar_10 / washcar_50 / washcar_100 ist eine
    Serie mit 4 Stufen. Der Vergleich der hoechsten mit der niedrigsten Quote
    zeigt, wie viele Spieler bis zur letzten Stufe durchhalten.
    """
    gruppen: dict[str, list[dict[str, Any]]] = {}
    for e in erfolge:
        if not RE_ZAHLEN.search(e["name"]):
            continue
        # Durchnummerierte Namen (Ach_29, TROPHY_32) sind keine Serie, sondern
        # nur eine Liste. Sie wuerden das Ergebnis voellig verfaelschen.
        if ist_nichtssagend(e["name"]):
            continue
        stamm = RE_ZAHLEN.sub("#", e["name"]).strip("_#- ")
        if not stamm:
            continue
        gruppen.setdefault(stamm, []).append(e)

    aus = []
    for stamm, mitglieder in sorted(gruppen.items()):
        if len(mitglieder) < mindest_stufen:
            continue
        s = sorted(mitglieder, key=lambda m: -m["quote"])
        hoch, tief = s[0]["quote"], s[-1]["quote"]
        aus.append(
            {
                "stamm": stamm,
                "stufen": len(mitglieder),
                "quote_hoechste_stufe": round(hoch, 2),
                "quote_niedrigste_stufe": round(tief, 2),
                "abfall_prozentpunkte": round(hoch - tief, 2),
                "verbleib_prozent": round(100.0 * tief / hoch, 1) if hoch else None,
            }
        )
    return aus


def werte_serien(rohdaten: list[dict[str, Any]], spiele: list[dict[str, Any]]) -> dict[str, Any]:
    """Serien-Durchhaltequote ueber alle Spiele."""
    nach_appid = {s["appid"]: s for s in spiele}
    je_spiel = []
    alle_verbleib: list[float] = []
    for r in rohdaten:
        erfolge = erfolge_aus_roh(r)
        if not erfolge:
            continue
        serien = finde_serien(erfolge)
        if not serien:
            continue
        verbleib = [s["verbleib_prozent"] for s in serien if s["verbleib_prozent"] is not None]
        if not verbleib:
            continue
        alle_verbleib.extend(verbleib)
        je_spiel.append(
            {
                "appid": r["appid"],
                "name": nach_appid[r["appid"]]["name"],
                "serien_anzahl": len(serien),
                "erfolge_in_serien": sum(s["stufen"] for s in serien),
                "anteil_erfolge_in_serien": round(
                    100.0 * sum(s["stufen"] for s in serien) / len(erfolge), 1
                ),
                "verbleib_median": round(statistics.median(verbleib), 1),
                "verbleib_kleinster": round(min(verbleib), 1),
                "serien": sorted(serien, key=lambda s: s["verbleib_prozent"] or 0),
            }
        )
    return {
        "spiele_mit_serien": len(je_spiel),
        "serien_gesamt": len(alle_verbleib),
        "verbleib_letzte_stufe_prozent": {
            "median": round(statistics.median(alle_verbleib), 1),
            "mittelwert": round(statistics.fmean(alle_verbleib), 1),
            "q1": round(statistics.quantiles(alle_verbleib, n=4, method="inclusive")[0], 1),
            "q3": round(statistics.quantiles(alle_verbleib, n=4, method="inclusive")[2], 1),
            "kleinster": round(min(alle_verbleib), 1),
            "groesster": round(max(alle_verbleib), 1),
            "anteil_serien_unter_25_prozent": round(
                100.0 * sum(1 for v in alle_verbleib if v < 25) / len(alle_verbleib), 1
            ),
            "anteil_serien_unter_10_prozent": round(
                100.0 * sum(1 for v in alle_verbleib if v < 10) / len(alle_verbleib), 1
            ),
        },
        "deutung": (
            "'verbleib_prozent' = Quote der letzten Stufe geteilt durch die "
            "Quote der ersten Stufe. 100 bedeutet: wer anfaengt, macht fertig. "
            "10 bedeutet: 9 von 10 Spielern, die die Serie beginnen, brechen "
            "sie ab. Das ist die harte Zahl gegen Grind-Erfolge."
        ),
        "einschraenkung": (
            "Serien werden am internen Namen erkannt (gleicher Stamm, "
            "verschiedene Zahlen). Serien mit uneinheitlichen Namen werden "
            "nicht gefunden; Nicht-Serien mit Zahlen koennen falsch "
            "zusammengefasst werden."
        ),
        "je_spiel": sorted(je_spiel, key=lambda s: s["verbleib_median"]),
    }


# --------------------------------------------------------------------------
# Detailauswertung Car For Sale Simulator
# --------------------------------------------------------------------------

CFSS_APPID = 2248760


def cfss_detail(rohdaten: list[dict[str, Any]]) -> dict[str, Any] | None:
    """Alle Erfolge des Vorbilds einzeln, mit Typ und Quote."""
    roh = next((r for r in rohdaten if r.get("appid") == CFSS_APPID), None)
    if roh is None:
        return None
    erfolge = erfolge_aus_roh(roh)
    if not erfolge:
        return None

    liste = []
    for e in sorted(erfolge, key=lambda x: -x["quote"]):
        typ, sicherheit, begruendung = bestimme_typ(e["name"])
        liste.append(
            {
                "name": e["name"],
                "quote": e["quote"],
                "typ_geschaetzt": typ,
                "sicherheit": sicherheit,
                "begruendung": begruendung,
            }
        )

    # Serien zusammenfassen: gleicher Namensstamm, verschiedene Zahlen
    serien_aus = finde_serien(erfolge)
    for s in serien_aus:
        s["stufen_namen"] = sorted(
            (
                e["name"]
                for e in erfolge
                if RE_ZAHLEN.sub("#", e["name"]).strip("_#- ") == s["stamm"]
            ),
            key=lambda n: -next(e["quote"] for e in erfolge if e["name"] == n),
        )
    serien_aus.sort(key=lambda s: -s["abfall_prozentpunkte"])

    typ_gruppen: dict[str, list[float]] = {}
    for e in liste:
        typ_gruppen.setdefault(e["typ_geschaetzt"], []).append(e["quote"])

    quoten = [e["quote"] for e in erfolge]
    return {
        "appid": CFSS_APPID,
        "name": (roh.get("rohdaten_store_auszug") or {}).get("name"),
        "abrufdatum": roh.get("abrufdatum"),
        "anzahl": len(erfolge),
        "mittelwert": round(statistics.fmean(quoten), 2),
        "median": round(statistics.median(quoten), 2),
        "erfolge": liste,
        "typen": {
            typ: {
                "anzahl": len(w),
                "anteil_prozent": round(100.0 * len(w) / len(erfolge), 1),
                "mittlere_quote": round(statistics.fmean(w), 2),
                "median_quote": round(statistics.median(w), 2),
                "kleinste_quote": round(min(w), 2),
                "groesste_quote": round(max(w), 2),
            }
            for typ, w in sorted(typ_gruppen.items())
        },
        "serien": serien_aus,
        "abbruchstellen": abbruchstellen(erfolge),
    }


def abbruchstellen(erfolge: list[dict[str, Any]], mindest_sprung: float = 5.0) -> list[dict[str, Any]]:
    """Grosse Spruenge in der absteigend sortierten Quotenliste.

    Ein grosser Sprung zwischen zwei benachbarten Erfolgen bedeutet: zwischen
    diesen beiden Punkten verliert das Spiel auffaellig viele Spieler.
    """
    sortiert = sorted(erfolge, key=lambda e: -e["quote"])
    aus = []
    for i in range(len(sortiert) - 1):
        sprung = sortiert[i]["quote"] - sortiert[i + 1]["quote"]
        if sprung >= mindest_sprung:
            aus.append(
                {
                    "position": i + 1,
                    "von_erfolg": sortiert[i]["name"],
                    "von_quote": sortiert[i]["quote"],
                    "nach_erfolg": sortiert[i + 1]["name"],
                    "nach_quote": sortiert[i + 1]["quote"],
                    "sprung_prozentpunkte": round(sprung, 2),
                }
            )
    aus.sort(key=lambda a: -a["sprung_prozentpunkte"])
    return aus


# --------------------------------------------------------------------------
# Hauptprogramm
# --------------------------------------------------------------------------

def auswerten(ordner: str) -> dict[str, Any]:
    rohdaten = lade_rohdaten(ordner)
    spiele = [werte_spiel(r) for r in rohdaten]
    alle_quoten = [
        e["quote"] for r in rohdaten for e in erfolge_aus_roh(r)
    ]
    abrufdaten = sorted({r.get("abrufdatum") for r in rohdaten if r.get("abrufdatum")})
    return {
        "meta": {
            "zweck": (
                "Benchmark der Steam-Erfolgsquoten zur Kalibrierung der Erfolge "
                "im Projekt 'Autohaus'."
            ),
            "abrufdaten": abrufdaten,
            "quelle_quoten": (
                "https://api.steampowered.com/ISteamUserStats/"
                "GetGlobalAchievementPercentagesForApp/v0002/"
            ),
            "quelle_gesamtzahl": "https://store.steampowered.com/api/appdetails",
            "sicherheitsstufe": "A (Primaerdaten von Steam, ohne Zwischenschritt)",
            "einschraenkungen": [
                "Quoten beziehen sich auf alle Besitzer mit Statistiken, nicht "
                "auf aktive Spieler. Kurzspieler, Geschenke und Bundle-Kaeufe "
                "senken alle Quoten.",
                "Spiele unterscheiden sich in Schwierigkeit, Alter, Preis und "
                "Vertriebsweg; ein Vergleich der Mittelwerte ist grob.",
                "DLC-Erfolge sind in der Liste eines Spiels enthalten, aber nur "
                "DLC-Besitzer koennen sie freischalten. Das senkt die Quoten "
                "von Spielen mit viel DLC systematisch.",
                "Die Typzuordnung ist aus internen Namen geschaetzt, nicht aus "
                "den echten Erfolgsbedingungen.",
                "Stand der Daten: siehe abrufdaten. Quoten verschieben sich mit "
                "jedem Verkaufsschub.",
            ],
        },
        "spiele": sorted(spiele, key=lambda s: (not s.get("hat_erfolge"), s["name"] or "")),
        "uebergreifend": werte_uebergreifend(spiele, alle_quoten),
        "vergleichsgruppen": werte_gruppen(rohdaten, spiele),
        "serien_analyse": werte_serien(rohdaten, spiele),
        "car_for_sale_simulator": cfss_detail(rohdaten),
    }


def kurzbericht(e: dict[str, Any]) -> str:
    z = []
    u = e["uebergreifend"]
    z.append(f"Spiele: {u['spiele_gesamt']} ({u['spiele_mit_erfolgen']} mit Erfolgen)")
    z.append(f"Erfolge insgesamt: {u['erfolge_gesamt']}")
    g = u["gepoolte_verteilung"]
    z.append(
        f"Gepoolt: Mittel {g['mittelwert']}  Median {g['median']}  "
        f"Q1 {g['q1']}  Q3 {g['q3']}  Schiefe {g['schiefe']}"
    )
    z.append(
        f"  unter 50/20/10/5/1 %: {g['anteil_unter_50']} / {g['anteil_unter_20']} / "
        f"{g['anteil_unter_10']} / {g['anteil_unter_5']} / {g['anteil_unter_1']} %"
    )
    s = u["streuung_der_mittelwerte"]
    z.append(
        f"Mittelwerte je Spiel: {s['kleinster']} bis {s['groesster']}  "
        f"(Median {s['median']}, sd {s['standardabweichung']})"
    )
    k = u["zusammenhang_anzahl_mittelwert"]
    z.append(f"Anzahl vs. Mittelwert: Pearson {k['pearson']}, Spearman {k['spearman']}")
    m = u["seltenster_erfolg_je_spiel"]
    z.append(
        f"Seltenster Erfolg je Spiel: Median {m['median']} %, "
        f"{m['anteil_spiele_unter_1_prozent']} % der Spiele unter 1 %"
    )
    z.append("")
    z.append(f"{'Spiel':<34}{'n':>5}{'Mittel':>8}{'Median':>8}{'<5%':>7}{'min':>7}{'max':>7}")
    for sp in e["spiele"]:
        if not sp.get("hat_erfolge"):
            continue
        z.append(
            f"{(sp['name'] or '')[:33]:<34}{sp['anzahl_erfolge_api']:>5}"
            f"{sp['mittelwert']:>8}{sp['median']:>8}{sp['anteil_unter_5']:>7}"
            f"{sp['minimum']:>7}{sp['maximum']:>7}"
        )
    return "\n".join(z)


def main(argv: list[str] | None = None) -> int:
    hier = os.path.dirname(os.path.abspath(__file__))
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--rohdaten", default=os.path.join(hier, "rohdaten"))
    p.add_argument("--ausgabe", default=os.path.join(hier, "ergebnisse.json"))
    p.add_argument("--bericht", action="store_true", help="Kurzbericht ausgeben")
    a = p.parse_args(argv)

    ergebnis = auswerten(a.rohdaten)
    with open(a.ausgabe, "w", encoding="utf-8", newline="\n") as f:
        json.dump(ergebnis, f, ensure_ascii=False, indent=1, sort_keys=False)
        f.write("\n")
    print(f"geschrieben: {a.ausgabe}")
    if a.bericht:
        print()
        print(kurzbericht(ergebnis))
    return 0


if __name__ == "__main__":
    sys.exit(main())
