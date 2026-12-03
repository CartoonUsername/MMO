# -*- coding: utf-8 -*-
"""Preis- und Wirtschaftssimulation fuer das Spiel "Autohaus" (Arbeitstitel), Kapitel K1.

Zweck: die Formeln aus docs/kapitel/K1-Preise-und-Verkaeufe.md ausfuehrbar machen, sie an den
belegten Marktzahlen pruefen und zeigen, dass keine Spielstrategie unbegrenzt oder unrealistisch
waechst.

Status: Vorschlag (Claude). Alle Zahlen sind Platzhalter aus daten/preismodell.json.
Nur Standardbibliothek (Python 3.13). Determinismus: gleicher Seed, gleiches Ergebnis.

Benutzung als Bibliothek:
    from preissim import Fahrzeug, tag_aus_spieltag, marktwert, standkosten, max_einkaufspreis
    f = Fahrzeug(segment="kompaktklasse", marke="vorlander", antrieb="benzin", alter_jahre=8, km=112000)
    marktwert(f, tag_aus_spieltag(1))

Benutzung auf der Kommandozeile:
    python3 tools/preissim.py --beispiele          # die durchgerechneten Beispiele des Kapitels
    python3 tools/preissim.py --anker              # Plausibilitaetsprobe gegen die Marktanker
    python3 tools/preissim.py --strategien         # Strategievergleich (Standard: 4 Seeds, 3 Jahre)
    python3 tools/preissim.py --stufen             # Fortschrittsstufen (fuer fortschritt_referenz)
    python3 tools/preissim.py --pruefe             # alle Pruefungen, Exit-Code 0 oder 1
    python3 tools/preissim.py --schreibe-referenz  # fortschritt_referenz und belohnungsdeckel eintragen
"""

from __future__ import annotations

import argparse
import copy
import hashlib
import json
import math
import os
import random
import statistics
import sys
from dataclasses import dataclass, field

__all__ = [
    "Fahrzeug", "Tag", "Markt", "Betrieb", "STRATEGIEN",
    "lade_modell", "lade_kanon_daten", "tag_aus_spieltag",
    "marktwert", "inseratsniveau", "inseratspreis_vorschlag", "preislabel",
    "nachfrage_index", "verkaufswahrscheinlichkeit", "standzeit_prognose", "standkosten",
    "max_einkaufspreis", "zahlungsbereitschaft", "reparaturkosten", "aufbereitungswirkung",
    "gewaehrleistungsrisiko", "differenzbesteuerung", "saisonfaktor", "regionsfaktor", "marktindex",
    "zielrohertrag", "verhandlungsnachlass", "simuliere_strategie", "simuliere_stufen", "pruefe_alles",
    "winterlager", "saisonlager_rechnung",
]

# --------------------------------------------------------------------------- Dateien

MODELL_DATEI = os.path.join("daten", "preismodell.json")
KANON_DATEI = os.path.join("daten", "kanon.json")


def _basis(basis: str | None = None) -> str:
    if basis:
        return os.path.abspath(basis)
    aus_umgebung = os.environ.get("AUTOHAUS_BASIS")
    if aus_umgebung:
        return os.path.abspath(aus_umgebung)
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


_MODELL_CACHE: dict[str, dict] = {}
_KANON_CACHE: dict[str, dict] = {}


def lade_modell(basis: str | None = None) -> dict:
    """daten/preismodell.json laden (gecacht)."""
    wurzel = _basis(basis)
    if wurzel not in _MODELL_CACHE:
        with open(os.path.join(wurzel, MODELL_DATEI), "r", encoding="utf-8") as f:
            _MODELL_CACHE[wurzel] = json.load(f)
    return _MODELL_CACHE[wurzel]


def lade_kanon_daten(basis: str | None = None) -> dict:
    """daten/kanon.json laden und die fuer K1 gebrauchten Teile als Nachschlagetabellen aufbereiten."""
    wurzel = _basis(basis)
    if wurzel in _KANON_CACHE:
        return _KANON_CACHE[wurzel]
    with open(os.path.join(wurzel, KANON_DATEI), "r", encoding="utf-8") as f:
        rohdaten = json.load(f)
    aufbereitet = {
        "segmente": {s["id"]: s for s in rohdaten["segmente"]},
        "marken": {m["id"]: m for m in rohdaten["marken"]},
        "antriebe": {a["id"]: a for a in rohdaten["antriebe"]},
        "bauteile": {b["id"]: b for b in rohdaten["bauteile"]},
        "regionen": {r["id"]: r for r in rohdaten["welt"]["regionen"]},
        "preislabels": [p["id"] for p in rohdaten["preislabels"]],
        "haendlerraenge": {r["id"]: r for r in rohdaten["haendlerraenge"]},
        "kundentypen": {k["id"]: k for k in rohdaten["kundentypen"]},
        "einkaufsquellen": [q["id"] for q in rohdaten["einkaufsquellen"]],
        "verkaufskanaele": [k["id"] for k in rohdaten["verkaufskanaele"]],
        "monate": rohdaten["welt"]["kalender"]["monate"],
        "kalender": rohdaten["welt"]["kalender"],
        "marktzeit_faktor": rohdaten["welt"]["marktzeit"]["faktor_standard"],
        "_roh": rohdaten,
    }
    _KANON_CACHE[wurzel] = aufbereitet
    return aufbereitet


# --------------------------------------------------------------------------- Zeit

@dataclass(frozen=True)
class Tag:
    """Ein Stichtag. 'spieltag' ist der Kalender, 'markttag' die Wirtschaftsuhr (Kanon-Faktor 7)."""
    spieltag: int
    markttag: int
    monat: int          # 1 bis 12, Kalendermonat
    spieljahr: int      # 1-basiert, 336 Spieltage je Spieljahr


def tag_aus_spieltag(spieltag: int, modell: dict | None = None) -> Tag:
    """Spieltag 1 ist Montag, 1. Oktober, Jahr 1 (Kanon welt.startdatum)."""
    modell = modell or lade_modell()
    faktor = modell["zeit"]["marktzeit_faktor"]
    je_monat = modell["zeit"]["spieltage_je_monat"]
    je_jahr = modell["zeit"]["spieltage_je_jahr"]
    n = max(1, int(spieltag))
    monatsindex = ((n - 1) // je_monat + 9) % 12          # 9 = Oktober als Startmonat (0-basiert)
    return Tag(spieltag=n, markttag=(n - 1) * faktor, monat=monatsindex + 1,
               spieljahr=(n - 1) // je_jahr + 1)


def tag_aus_markttag(markttag: int, modell: dict | None = None) -> Tag:
    modell = modell or lade_modell()
    faktor = modell["zeit"]["marktzeit_faktor"]
    return tag_aus_spieltag(int(markttag) // faktor + 1, modell)


# --------------------------------------------------------------------------- Zufall

def _samen(*teile) -> int:
    """Stabiler Ganzzahl-Samen aus beliebigen Teilen (ueber alle Laeufe und Rechner gleich).

    SHA-256, erste 7 Bytes gross-endian - genau wie der Godot-Kern (godot/kern/zufall/strom.gd,
    tools/kern_ref.zufall). Bis M1 stand hier BLAKE2b; Godot bietet BLAKE2b nicht an, und ohne
    denselben Zufall koennen Python und Godot nicht auf den Cent gleich rechnen (Kapitel 04, 8.3).
    """
    text = "|".join(str(t) for t in teile)
    return int.from_bytes(hashlib.sha256(text.encode("utf-8")).digest()[:7], "big")


def _gleichverteilt(*teile) -> float:
    """Deterministische Zahl in [0,1) aus den Teilen. Ersetzt jeden versteckten Zufall."""
    return (_samen(*teile) % 10_000_000) / 10_000_000.0


def _dreieck(u: float, unten: float, modus: float, oben: float) -> float:
    """Dreiecksverteilung aus einer Gleichverteilung u (ohne random-Modul, damit rein deterministisch)."""
    if oben <= unten:
        return unten
    schwelle = (modus - unten) / (oben - unten)
    if u < schwelle:
        return unten + math.sqrt(u * (oben - unten) * (modus - unten))
    return oben - math.sqrt((1 - u) * (oben - unten) * (oben - modus))


# --------------------------------------------------------------------------- Fahrzeug

STANDARDZUSTAND = {"motor": 2, "getriebe": 2, "karosserie": 2, "fahrwerk": 2, "bremsen": 2,
                   "reifen": 2, "elektrik": 2, "innenraum": 2, "lack": 2}


@dataclass
class Fahrzeug:
    """Ein Fahrzeug, soweit K1 es fuer die Preisbildung braucht."""
    segment: str = "kompaktklasse"
    marke: str = "vorlander"
    antrieb: str = "benzin"
    alter_jahre: float = 6.0
    km: int = 84000
    zustand: dict[str, int] = field(default_factory=lambda: dict(STANDARDZUSTAND))
    ausstattung: list[str] = field(default_factory=lambda: ["basis"])
    region: str = "walbek"
    unfall: str = "keine"                       # keine, bagatelle, leicht, mittel, schwer
    unfall_reparaturkosten_eur: float = 0.0
    unfall_offengelegt: bool = True
    tacho_manipuliert: bool = False
    tacho_nachgewiesen: bool = False
    km_echt: int | None = None                  # echter Stand, falls manipuliert
    historienluecken: int = 0
    vorbesitzer: int = 2
    hu_gueltig: bool = True
    hu_markttage_seit: int = 500
    hu_ueberfaellig: bool = False
    scheckheft: bool = False
    batteriezustand: str = "belegt_mittel"
    wasserschaden: bool = False
    aufbereitung: str = "keine"
    fotos: int = 0
    historie_offengelegt: bool = False
    beschreibung_vollstaendig: bool = False
    kanaele: list[str] = field(default_factory=lambda: ["hof"])
    einkaufsquelle: str = "privatinserat"
    einkaufspreis_eur: float = 0.0
    notloesungen: int = 0
    gewaehrleistung_verkuerzt: bool = False
    garantie_enthalten: bool = False
    gutachten_vorhanden: bool = False

    def fahrbereit(self) -> bool:
        return max(self.zustand.values()) < 5

    def zustandsstufe_gesamt(self) -> int:
        """Die schlechteste Stufe bestimmt die Gesamtstufe - ein Auto ist so gut wie sein schwaechstes Teil."""
        return max(self.zustand.values())


# --------------------------------------------------------------------------- Markt

class Markt:
    """Marktzustand: Marktindex je Segment, benannte Ursachen, Trend und Saettigung.

    Zufall ausschliesslich ueber den Seed. Jede Preisbewegung hat eine benannte Ursache
    (Kanon-Leitplanke, R1 Abschnitt 5.7).
    """

    def __init__(self, seed: str, modell: dict | None = None, kanon: dict | None = None,
                 markttage: int = 2352 * 4):
        self.seed = str(seed)
        self.modell = modell or lade_modell()
        self.kanon = kanon or lade_kanon_daten()
        self.markttage = int(markttage)
        self.segmente = list(self.kanon["segmente"])
        self._ursachen = self._baue_ursachen()
        self._grundwelle = self._baue_grundwelle()
        self.eigene_verkaeufe: dict[tuple[str, str], list[int]] = {}
        self.eigene_kaeufe: dict[str, list[int]] = {}
        self.saettigungsmeldungen = 0

    # -- Ursachen ---------------------------------------------------------
    def _baue_ursachen(self) -> list[dict]:
        """Zeitplan der benannten Ursachen, deterministisch aus dem Seed."""
        cfg = self.modell["marktindex"]
        marktjahre = self.markttage / self.modell["zeit"]["markttage_je_marktjahr"]
        plan: list[dict] = []
        for ursache in cfg["ursachen"]:
            # floor(x + 0,5) statt round(): Python rundet .5 auf die gerade Zahl, GDScript weg
            # von null - der Kern muss dieselbe Zahl von Ursachen erzeugen.
            anzahl = max(0, int(math.floor(ursache["haeufigkeit_je_marktjahr"] * marktjahre + 0.5)))
            for i in range(anzahl):
                u1 = _gleichverteilt(self.seed, "ursache", ursache["id"], i, "start")
                u2 = _gleichverteilt(self.seed, "ursache", ursache["id"], i, "dauer")
                start = int(u1 * max(1, self.markttage))
                d_min, d_max = ursache["dauer_markttage"]
                dauer = int(d_min + u2 * (d_max - d_min))
                marke = None
                if "marke" in ursache["wirkung"]:
                    marken = list(self.kanon["marken"])
                    marke = marken[_samen(self.seed, ursache["id"], i, "marke") % len(marken)]
                plan.append({"id": ursache["id"], "start": start, "ende": start + dauer,
                             "wirkung": ursache["wirkung"], "marke": marke,
                             "quelle": ursache.get("quelle", "")})
        plan.sort(key=lambda p: p["start"])
        return plan

    def aktive_ursachen(self, markttag: int) -> list[dict]:
        aktiv = [u for u in self._ursachen if u["start"] <= markttag < u["ende"]]
        return aktiv[: self.modell["marktindex"]["max_gleichzeitig"]]

    # -- Grundwelle -------------------------------------------------------
    def _baue_grundwelle(self) -> dict[str, list[float]]:
        """Ruhige Eigenbewegung je Segment, als gebremster Zufallsweg in Marktwochen."""
        cfg = self.modell["marktindex"]
        schritt = cfg["grundschwankung"] / 4.0          # je Marktwoche
        unten, oben = cfg["grenzen"]
        wochen = self.markttage // 7 + 2
        welle: dict[str, list[float]] = {}
        for segment in self.segmente:
            werte = [1.0]
            for w in range(1, wochen):
                u = _gleichverteilt(self.seed, "welle", segment, w)
                vorher = werte[-1]
                # Rueckkehr zur Mitte, damit der Index nicht wegdriftet
                neu = vorher + (u - 0.5) * 2 * schritt + (1.0 - vorher) * 0.08
                werte.append(min(oben, max(unten, neu)))
            welle[segment] = werte
        return welle

    # -- Index ------------------------------------------------------------
    def index(self, segment: str, markttag: int, marke: str | None = None) -> dict:
        cfg = self.modell["marktindex"]
        welle = self._grundwelle[segment][min(int(markttag) // 7, len(self._grundwelle[segment]) - 1)]
        wert = welle
        gruende: list[str] = []
        for u in self.aktive_ursachen(markttag):
            w = u["wirkung"]
            delta = 0.0
            if "alle" in w:
                delta += w["alle"]
            if segment in w:
                delta += w[segment]
            if "marke" in w and marke is not None and u["marke"] == marke:
                delta += w["marke"]
            # Antriebswirkungen stehen in derselben Wirkungstabelle, werden aber getrennt in
            # index_antrieb ausgewertet, damit sie nicht doppelt zaehlen.
            if delta != 0.0:
                wert += delta
                gruende.append(u["id"])
        unten, oben = cfg["grenzen"]
        return {"wert": min(oben, max(unten, wert)), "ursachen": gruende}

    def index_antrieb(self, antrieb: str, markttag: int) -> float:
        """Antriebsbezogener Teil des Marktindex (Spritpreis, Foerderung, Umweltzone)."""
        wert = 1.0
        for u in self.aktive_ursachen(markttag):
            if antrieb in u["wirkung"]:
                wert += u["wirkung"][antrieb]
        unten, oben = self.modell["marktindex"]["grenzen"]
        return min(oben, max(unten, wert))

    def trend(self, segment: str, spieljahr: int) -> float:
        cfg = self.modell["nachfrage"]
        jahres = cfg["segmenttrend_je_spieljahr"].get(segment, 0.0)
        unten, oben = cfg["trend_deckel"]
        return min(oben, max(unten, (1.0 + jahres) ** max(0, spieljahr - 1)))

    # -- Saettigung -------------------------------------------------------
    def melde_verkauf(self, segment: str, region: str, markttag: int) -> None:
        self.eigene_verkaeufe.setdefault((segment, region), []).append(int(markttag))

    def melde_kauf(self, segment: str, markttag: int) -> None:
        self.eigene_kaeufe.setdefault(segment, []).append(int(markttag))

    def saettigung(self, segment: str, region: str, markttag: int) -> float:
        cfg = self.modell["exploitschutz"]
        fenster = cfg["marktsaettigung_fenster_markttage"]
        verkaeufe = sum(1 for t in self.eigene_verkaeufe.get((segment, region), [])
                        if markttag - fenster < t <= markttag)
        tiefe = self.modell["nachfrage"]["markttiefe_je_marktmonat"].get(segment, 20)
        regionsanteil = self.modell["region"]["nachfrage_grundfaktor"].get(region, 1.0) / 4.0
        tiefe_region = max(1.0, tiefe * regionsanteil)
        faktor = 1.0 / (1.0 + cfg["marktsaettigung_k"] * verkaeufe / tiefe_region)
        if faktor < 0.9:
            self.saettigungsmeldungen += 1
        return max(cfg["marktsaettigung_untergrenze"], faktor)

    def einkaufsaufschlag(self, segment: str, markttag: int) -> float:
        cfg = self.modell["einkauf"]["einkaufsaufschlag_bei_eigener_nachfrage"]
        kaeufe = sum(1 for t in self.eigene_kaeufe.get(segment, [])
                     if markttag - 28 < t <= markttag)
        return min(cfg["deckel"], cfg["je_eigener_kauf_28_markttage"] * kaeufe)


_MARKT_CACHE: dict[tuple, tuple] = {}


def _markt(seed: str = "autohaus", modell: dict | None = None, kanon: dict | None = None) -> Markt:
    """Gecachter Markt. Der Schluessel enthaelt Modell und Kanon, damit ein Test mit
    veraenderten Parametern nicht den Markt eines fruehreren Laufs weiterbenutzt."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    schluessel = (str(seed), id(modell), id(kanon))
    if schluessel not in _MARKT_CACHE:
        # Modell und Kanon mit ablegen: das haelt die Objekte am Leben, damit id() eindeutig bleibt.
        _MARKT_CACHE[schluessel] = (Markt(seed, modell, kanon), modell, kanon)
    return _MARKT_CACHE[schluessel][0]


# --------------------------------------------------------------------------- Teilfaktoren

def alterskurve(alter_jahre: float, segment: str, antrieb: str = "benzin", marke: str | None = None,
                modell: dict | None = None, kanon: dict | None = None) -> float:
    """Restwertanteil vom Neupreis. Jahr 1 belegt (24 bis 25 Prozent Verlust), danach relativer Verfall."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["alterskurve"]
    klasse = kanon["segmente"][segment]["wertverlust_klasse"]
    k_seg = cfg["klassenfaktor"][klasse]
    k_marke = 1.0
    if marke is not None:
        tendenz = kanon["marken"][marke]["wertverlust_tendenz"]
        k_marke = cfg["markenfaktor"][tendenz]

    def k_antrieb(jahr: float) -> float:
        a = cfg["antriebsfaktor"]
        if antrieb == "elektro":
            return a["elektro_bis_jahr_4"] if jahr <= 4 else a["elektro_ab_jahr_5"]
        return a.get(antrieb, 1.0)

    alter = max(0.0, float(alter_jahre))
    gesamt = k_seg * k_marke
    # Jahr 1
    verlust1 = min(0.6, cfg["verlust_jahr_eins"] * gesamt * k_antrieb(1))
    if alter <= 1.0:
        return 1.0 - verlust1 * alter
    wert = 1.0 - verlust1
    jahr = 1.0
    while jahr < alter:
        schritt = min(1.0, alter - jahr)
        naechstes_jahr = jahr + 1
        if naechstes_jahr <= 5:
            rate = cfg["verfall_jahr_2_bis_5"]
        elif naechstes_jahr <= 12:
            rate = cfg["verfall_jahr_6_bis_12"]
        else:
            rate = cfg["verfall_ab_jahr_13"]
        rate = min(0.45, rate * gesamt * k_antrieb(naechstes_jahr))
        wert *= (1.0 - rate) ** schritt
        jahr = naechstes_jahr
    # Oldtimer-Wiederanstieg nur unter engen Bedingungen (R1 Abschnitt 1.4)
    old = cfg["oldtimer"]
    if alter >= old["ab_jahr"] and segment in old["nur_bei_segmenten"]:
        jahre_darueber = alter - old["ab_jahr"]
        wert *= min(old["deckel_faktor"], (1.0 + old["wiederanstieg_je_jahr"]) ** jahre_darueber)
    return max(0.0, wert)


def kilometerfaktor(km: int, alter_jahre: float, modell: dict | None = None) -> float:
    modell = modell or lade_modell()
    cfg = modell["kilometer"]
    norm = cfg["normlaufleistung_je_jahr"] * max(0.0, float(alter_jahre))
    delta = float(km) - norm
    if delta <= 0:
        faktor = 1.0 + min(cfg["zuschlag_deckel"],
                           cfg["zuschlag_je_10000km_unter_norm"] * (-delta) / 10000.0)
    else:
        grenze = max(0.0, 150000.0 - norm)
        teil1 = min(delta, grenze)
        teil2 = max(0.0, delta - teil1)
        faktor = 1.0 - cfg["abschlag_je_10000km_bis_150000"] * teil1 / 10000.0 \
                     - cfg["abschlag_je_10000km_ab_150000"] * teil2 / 10000.0
    for schwelle in cfg["schwellen_km"]:
        if km >= schwelle:
            faktor *= (1.0 - cfg["schwellenabschlag"])
    return max(cfg["faktor_untergrenze"], faktor)


def optikfaktor(fahrzeug: Fahrzeug, modell: dict | None = None) -> float:
    modell = modell or lade_modell()
    cfg = modell["zustand"]
    abschlag = 0.0
    for bauteil, gewicht in cfg["optikbauteile"].items():
        if bauteil.startswith("_"):
            continue
        stufe = fahrzeug.zustand.get(bauteil, 2)
        abschlag += gewicht * cfg["optikabschlag_je_stufe"][str(stufe)]
    unten, oben = cfg["optikfaktor_grenzen"]
    return min(oben, max(unten, 1.0 - abschlag))


def ausstattungsfaktor(fahrzeug: Fahrzeug, modell: dict | None = None) -> float:
    modell = modell or lade_modell()
    cfg = modell["ausstattung"]
    zuschlag = 0.0
    for gruppe in fahrzeug.ausstattung:
        if gruppe == "sonderaufbau" and fahrzeug.segment not in cfg["sonderaufbau_nur_segmente"]:
            continue
        zuschlag += cfg["zuschlag"].get(gruppe, 0.0)
    zuschlag = min(cfg["deckel"], zuschlag)
    rest = max(cfg["alterungsrest_min"], 1.0 - cfg["alterungsabschlag_je_jahr"] * fahrzeug.alter_jahre)
    return 1.0 + zuschlag * rest


def antriebsfaktor(fahrzeug: Fahrzeug, modell: dict | None = None) -> float:
    modell = modell or lade_modell()
    cfg = modell["antrieb"]
    faktor = cfg["preisfaktor"].get(fahrzeug.antrieb, 1.0)
    bat = cfg["batteriezustand"]
    if fahrzeug.antrieb in bat["gilt_fuer"]:
        faktor *= bat.get(fahrzeug.batteriezustand, bat["unbelegt"])
    if fahrzeug.antrieb == "diesel" and fahrzeug.region in cfg["diesel_umweltzone_regionen"]:
        faktor *= cfg["diesel_umweltzone_faktor"]
    return faktor


def saisonfaktor(segment: str, monat: int, modell: dict | None = None) -> float:
    """Kanon-Schnittstelle saisonfaktor(segment, monat)."""
    modell = modell or lade_modell()
    cfg = modell["saison"]
    amplitude = cfg["amplitude"].get(segment, cfg["amplitude"]["standard"])
    hoch = cfg["hochmonat"].get(segment, cfg["hochmonat"]["standard"])
    return 1.0 + amplitude * math.cos(2 * math.pi * (int(monat) - hoch) / 12.0)


def regionsfaktor(segment: str, region: str, modell: dict | None = None,
                  kanon: dict | None = None) -> float:
    """Kanon-Schnittstelle regionsfaktor(segment, region)."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["region"]
    faktor = cfg["grundfaktor"].get(region, 1.0)
    schwerpunkte = kanon["regionen"].get(region, {}).get("nachfrage_schwerpunkt", [])
    if segment in schwerpunkte:
        faktor *= (1.0 + cfg["schwerpunktzuschlag"])
    else:
        faktor *= (1.0 - cfg["nichtschwerpunktabschlag"])
    unten, oben = cfg["faktor_grenzen"]
    return min(oben, max(unten, faktor))


def marktindex(segment: str, tag: Tag, seed: str = "autohaus", marke: str | None = None,
               markt: Markt | None = None) -> dict:
    """Kanon-Schnittstelle marktindex(segment, tag, seed): Wert plus benannte Ursachen."""
    m = markt or _markt(seed)
    ergebnis = m.index(segment, tag.markttag, marke)
    ergebnis["trend"] = m.trend(segment, tag.spieljahr)
    return ergebnis


def historienfaktor(fahrzeug: Fahrzeug, modell: dict | None = None) -> float:
    modell = modell or lade_modell()
    cfg = modell["historie"]
    faktor = 1.0
    if fahrzeug.unfall != "keine" and fahrzeug.unfall_offengelegt:
        if fahrzeug.unfall == "bagatelle" and \
                fahrzeug.unfall_reparaturkosten_eur <= cfg["unfall_deklariert"]["bagatellgrenze_reparaturkosten_eur"]:
            faktor *= 1.0
        else:
            faktor *= cfg["unfall_deklariert"].get(fahrzeug.unfall, 1.0)
    if fahrzeug.tacho_nachgewiesen:
        faktor *= cfg["tachomanipulation"]["faktor_nach_nachweis"]
    if fahrzeug.historienluecken > 0:
        faktor *= max(cfg["historienluecke"]["faktor_untergrenze"],
                      cfg["historienluecke"]["faktor_je_luecke"] ** fahrzeug.historienluecken)
    if cfg["vorbesitzer"]["wirkt_auf_preis"]:
        if fahrzeug.vorbesitzer >= 5:
            faktor *= cfg["vorbesitzer"]["faktor_ab_5"]
        elif fahrzeug.vorbesitzer >= 3:
            faktor *= cfg["vorbesitzer"]["faktor_3_bis_4"]
    hu = cfg["hu"]
    if not fahrzeug.hu_gueltig:
        faktor *= hu["faktor_ohne_gueltige_hu"]
    elif fahrzeug.hu_ueberfaellig:
        faktor *= hu["faktor_ueberfaellig"]
    elif fahrzeug.hu_markttage_seit <= hu["frisch_bis_markttage"]:
        faktor *= hu["faktor_frisch"]
    if fahrzeug.scheckheft:
        faktor *= cfg["scheckheft_vollstaendig_faktor"]
    if fahrzeug.wasserschaden:
        faktor *= cfg["wasserschaden_faktor"]
    return faktor


def bodenwert(fahrzeug: Fahrzeug, modell: dict | None = None, kanon: dict | None = None) -> dict:
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["bodenwert"]
    anker = kanon["segmente"][fahrzeug.segment]["neupreis_anker_eur"]
    schrott = min(cfg["schrottwert_max_eur"],
                  max(cfg["schrottwert_min_eur"], cfg["schrottwert_anteil_am_anker"] * anker))
    nutz = cfg["nutzwertfaktor"].get(fahrzeug.segment, 1.0)
    return {"schrottwert": schrott, "bodenwert": cfg["basis_eur"] * nutz + schrott}


# --------------------------------------------------------------------------- Reparatur und Aufbereitung

def reparaturkosten(fahrzeug: Fahrzeug, bauteil: str, qualitaetsstufe: str = "standard",
                    werkstatt: str = "eigene_werkstatt", stufe: int | None = None,
                    modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Kanon-Schnittstelle reparaturkosten(fahrzeug, bauteil, qualitaetsstufe): Teile, Arbeit, Dauer."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["reparatur"]
    s = int(stufe if stufe is not None else fahrzeug.zustand.get(bauteil, 2))
    stufenfaktor = cfg["stufenfaktor"][str(s)]
    if stufenfaktor == 0.0:
        return {"teile_eur": 0.0, "arbeit_eur": 0.0, "gesamt_eur": 0.0, "stunden": 0.0,
                "dauer_markttage": 0.0, "stufe_nachher": s}
    teile = (cfg["teile_basis_eur"][bauteil]
             * cfg["segment_teilefaktor"][fahrzeug.segment]
             * cfg["teile_basis_eur"].get("_", 1.0)
             * modell["marke"]["teilefaktor"][kanon["marken"][fahrzeug.marke]["teilepreise"]]
             * stufenfaktor * cfg["qualitaetsfaktor"][qualitaetsstufe])
    stunden = cfg["arbeitsstunden_stufe4"][bauteil] * stufenfaktor
    satz = cfg["stundensatz_eur"][werkstatt]
    if fahrzeug.antrieb in ("elektro", "plugin_hybrid", "vollhybrid", "mild_hybrid"):
        satz *= (1.0 + cfg["hochvolt_aufschlag"])
    arbeit = stunden * satz
    return {"teile_eur": teile, "arbeit_eur": arbeit, "gesamt_eur": teile + arbeit,
            "stunden": stunden, "dauer_markttage": stunden * cfg["durchlaufzeit_markttage_je_stunde"],
            "stufe_nachher": cfg["zielstufe_nach_reparatur"] if qualitaetsstufe != "notloesung" else 3}


def maengelabzug(fahrzeug: Fahrzeug, modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Marktabzug fuer bekannte Technikmaengel: Reparaturkosten mal Risikoaufschlag."""
    modell = modell or lade_modell()
    cfg = modell["zustand"]
    summe = 0.0
    posten: list[tuple[str, float]] = []
    for bauteil in cfg["technikbauteile"]:
        stufe = fahrzeug.zustand.get(bauteil, 2)
        if stufe <= 2:
            continue
        kosten = reparaturkosten(fahrzeug, bauteil, "standard", "fremd_frei", stufe,
                                 modell, kanon)["gesamt_eur"]
        betrag = kosten * cfg["maengelabzug_faktor"]
        summe += betrag
        posten.append((bauteil, betrag))
    return {"summe_eur": summe, "posten": posten}


def hu_erwartungskosten(fahrzeug: Fahrzeug, modell: dict | None = None,
                        kanon: dict | None = None) -> dict:
    """Erwartete Kosten, ein Fahrzeug ohne gueltige HU durch die Hauptuntersuchung zu bringen.

    Belegt sind die Gebuehr (rund 163 EUR), die Nachpruefung (rund 20 EUR) und die
    Durchfallquote von rund 20 Prozent (R2 Abschnitt 6, Quelle 28 bis 33). Die Staffelung
    der Quote nach Zustandsstufe ist Schaetzung. Wer durchfaellt, muss nachbessern: als
    Erwartungswert wird die Instandsetzung der teuersten noch mangelhaften Baugruppe
    angesetzt, mindestens aber ein Pauschalbetrag fuer Kleinkram (Bremsen, Licht, Reifen).
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["hu"]
    # Die HU prueft Technik, nicht Optik: ein stumpfer Lack faellt nicht durch, eine
    # verschlissene Bremse schon. Darum zaehlt hier die schlechteste TECHNISCHE Baugruppe.
    technikstufe = max([fahrzeug.zustand.get(b, 2) for b in modell["zustand"]["technikbauteile"]])
    quote = cfg["durchfallquote_nach_zustandsstufe"][str(technikstufe)]
    teuerste = 0.0
    for bauteil in modell["zustand"]["technikbauteile"]:
        if fahrzeug.zustand.get(bauteil, 2) > 2:
            teuerste = max(teuerste, reparaturkosten(fahrzeug, bauteil, "standard", "eigene_werkstatt",
                                                     None, modell, kanon)["gesamt_eur"])
    nachbesserung = max(cfg["nachbesserung_pauschal_eur"], teuerste)
    erwartet = quote * (nachbesserung + cfg["nachpruefung_eur"])
    return {"gebuehr_eur": cfg["kosten_eur"], "durchfallquote": quote,
            "nachbesserung_erwartet_eur": erwartet,
            "gesamt_eur": cfg["kosten_eur"] + erwartet}


def aufbereitungswirkung(fahrzeug: Fahrzeug, umfang: str = "standard",
                         modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Kanon-Schnittstelle aufbereitungswirkung(fahrzeug, umfang). Technik bleibt unberuehrt."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["aufbereitung"]
    daten = cfg["umfang"][umfang]
    kosten = daten["kosten_eur"] * cfg["segment_kostenfaktor"][fahrzeug.segment]
    vorher = marktwert(fahrzeug, tag_aus_spieltag(1), modell=modell, kanon=kanon)["marktwert_eur"]
    nachher_fahrzeug = copy.deepcopy(fahrzeug)
    if umfang != "keine":
        hebung = cfg["stufen_hebung"][umfang]
        beste = cfg["beste_erreichbare_stufe"][umfang]
        for bauteil in daten["hebt_optikstufen"]:
            alt = nachher_fahrzeug.zustand.get(bauteil, 2)
            nachher_fahrzeug.zustand[bauteil] = max(beste, alt - hebung)
    nachher_fahrzeug.aufbereitung = umfang
    nachher = marktwert(nachher_fahrzeug, tag_aus_spieltag(1), modell=modell, kanon=kanon)["marktwert_eur"]
    deckel = vorher * (1.0 + cfg["preiswirkung_deckel"])
    nachher = min(nachher, deckel)
    return {"kosten_eur": kosten, "dauer_markttage": daten["dauer_markttage"],
            "wert_vorher_eur": vorher, "wert_nachher_eur": nachher,
            "preiswirkung_eur": nachher - vorher,
            "preiswirkung_prozent": (nachher - vorher) / vorher if vorher > 0 else 0.0,
            "unwirtschaftlich": kosten > cfg["unwirtschaftlich_ab_kostenanteil"] * max(1.0, vorher),
            "zustand_nachher": nachher_fahrzeug.zustand}


# --------------------------------------------------------------------------- Marktwert

def marktwert(fahrzeug: Fahrzeug, tag: Tag, markt: Markt | None = None, seed: str = "autohaus",
              modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Kanon-Schnittstelle marktwert(fahrzeug, tag): erzielbarer Transaktionspreis in EUR.

    Rueckgabe ist ein Wortverzeichnis mit dem Ergebnis und allen Teilfaktoren, damit jede Zahl
    im Spiel erklaerbar bleibt.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    m = markt or _markt(seed, modell, kanon)

    anker = kanon["segmente"][fahrzeug.segment]["neupreis_anker_eur"]
    f_niveau = modell["niveau"]["faktor_anker_zu_marktwert"]
    f_alter = alterskurve(fahrzeug.alter_jahre, fahrzeug.segment, fahrzeug.antrieb,
                          fahrzeug.marke, modell, kanon)
    km_sichtbar = fahrzeug.km
    f_km = kilometerfaktor(km_sichtbar, fahrzeug.alter_jahre, modell)

    grundwert = anker * f_niveau * f_alter * f_km
    boden = bodenwert(fahrzeug, modell, kanon)
    if fahrzeug.fahrbereit():
        grundwert = max(grundwert, boden["bodenwert"])

    f_optik = optikfaktor(fahrzeug, modell)
    f_ausstattung = ausstattungsfaktor(fahrzeug, modell)
    f_antrieb = antriebsfaktor(fahrzeug, modell)
    f_marke = modell["marke"]["preisfaktor"].get(fahrzeug.marke, 1.0)
    f_saison = saisonfaktor(fahrzeug.segment, tag.monat, modell)
    f_region = regionsfaktor(fahrzeug.segment, fahrzeug.region, modell, kanon)
    f_historie = historienfaktor(fahrzeug, modell)

    idx = m.index(fahrzeug.segment, tag.markttag, fahrzeug.marke)
    idx_antrieb = m.index_antrieb(fahrzeug.antrieb, tag.markttag)
    nachfrage_roh = idx["wert"] * idx_antrieb * m.trend(fahrzeug.segment, tag.spieljahr)
    elast = modell["nachfrage"]["preiselastizitaet_auf_wert"]
    f_nachfrage = 1.0 + elast * (nachfrage_roh - 1.0)

    wert = (grundwert * f_optik * f_ausstattung * f_antrieb * f_marke
            * f_saison * f_region * f_historie * f_nachfrage)

    abzug = maengelabzug(fahrzeug, modell, kanon)
    deckel = modell["zustand"]["maengelabzug_deckel_anteil_am_wert"] * wert
    abzug_wirksam = min(abzug["summe_eur"], deckel)
    wert_nach_maengeln = max(boden["schrottwert"], wert - abzug_wirksam)

    return {
        "marktwert_eur": wert_nach_maengeln,
        "inseratsniveau_eur": wert_nach_maengeln * (1.0 + modell["niveau"]["inseratspuffer_markt"]),
        "neupreis_anker_eur": anker,
        "faktoren": {
            "niveau": f_niveau, "alter": f_alter, "kilometer": f_km, "optik": f_optik,
            "ausstattung": f_ausstattung, "antrieb": f_antrieb, "marke": f_marke,
            "saison": f_saison, "region": f_region, "historie": f_historie,
            "nachfrage": f_nachfrage,
        },
        "grundwert_eur": grundwert,
        "wert_vor_maengeln_eur": wert,
        "maengelabzug_eur": abzug_wirksam,
        "maengelposten": abzug["posten"],
        "bodenwert_eur": boden["bodenwert"],
        "schrottwert_eur": boden["schrottwert"],
        "marktursachen": idx["ursachen"],
        "nachfrage_roh": nachfrage_roh,
    }


def inseratsniveau(fahrzeug: Fahrzeug, tag: Tag, **kw) -> float:
    """Preisniveau, auf dem vergleichbare Fahrzeuge ausgeschrieben sind (Bezug fuer Label und Standzeit)."""
    return marktwert(fahrzeug, tag, **kw)["inseratsniveau_eur"]


def preislabel(inseratspreis_eur: float, inseratsniveau_eur: float,
               modell: dict | None = None) -> dict:
    """Kanon-Schnittstelle preislabel(inseratspreis_eur, marktwert_eur) - Bezug ist das Inseratsniveau."""
    modell = modell or lade_modell()
    if inseratsniveau_eur <= 0:
        return {"label": "fairer_preis", "abweichung": 0.0}
    abweichung = (inseratspreis_eur - inseratsniveau_eur) / inseratsniveau_eur
    for stufe in modell["preislabel"]["schwellen"]:
        grenze = stufe["bis_abweichung"]
        if grenze is None or abweichung <= grenze:
            return {"label": stufe["id"], "abweichung": abweichung}
    return {"label": "hoch", "abweichung": abweichung}


def inseratspreis_vorschlag(fahrzeug: Fahrzeug, tag: Tag, ziel_standzeit_markttage: int | None = None,
                            **kw) -> dict:
    """Kanon-Schnittstelle inseratspreis_vorschlag: Preis plus erwartete Standzeit."""
    modell = kw.get("modell") or lade_modell()
    bewertung = marktwert(fahrzeug, tag, **kw)
    niveau = bewertung["inseratsniveau_eur"]
    ziel = ziel_standzeit_markttage or modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"]
    cfg = modell["verkaufswahrscheinlichkeit"]
    # Preis so waehlen, dass die erwartete Standzeit dem Ziel entspricht
    p_ziel = 1.0 / max(1, ziel)
    p_basis = _p_ohne_abweichung(fahrzeug, niveau, tag, modell=modell, **{k: v for k, v in kw.items() if k != "modell"})
    if p_basis <= 0:
        preis = niveau
    else:
        abweichung = -math.log(p_ziel / p_basis) / cfg["k"]
        abweichung = max(-0.25, min(0.25, abweichung))
        preis = niveau * (1.0 + abweichung)
    prognose = standzeit_prognose(fahrzeug, preis, tag, **kw)
    return {"inseratspreis_eur": preis, "inseratsniveau_eur": niveau,
            "marktwert_eur": bewertung["marktwert_eur"],
            "label": preislabel(preis, niveau, modell)["label"],
            "erwartete_standzeit_markttage": prognose["standzeit_markttage"],
            "erwartete_standkosten_eur": prognose["standkosten_eur"]}


# --------------------------------------------------------------------------- Nachfrage und Verkauf

def nachfrage_index(segment: str, region: str, tag: Tag, markt: Markt | None = None,
                    seed: str = "autohaus", modell: dict | None = None,
                    kanon: dict | None = None) -> dict:
    """Kanon-Schnittstelle nachfrage(segment, region, tag): Faktor auf die Grundnachfrage."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    m = markt or _markt(seed, modell, kanon)
    idx = m.index(segment, tag.markttag)
    regionsniveau = modell["region"]["nachfrage_grundfaktor"].get(region, 1.0)
    schwerpunkte = kanon["regionen"].get(region, {}).get("nachfrage_schwerpunkt", [])
    schwerpunkt = 1.0 + modell["region"]["schwerpunktzuschlag"] * 2 if segment in schwerpunkte else 1.0
    saison_nachfrage = 1.0 + (saisonfaktor(segment, tag.monat, modell) - 1.0) \
        * modell["saison"]["nachfrage_amplitude_faktor"]
    ursachenwirkung = 1.0 + (idx["wert"] - 1.0) * modell["marktindex"]["wirkt_auf_nachfrage_faktor"]
    saettigung = m.saettigung(segment, region, tag.markttag)
    wert = (modell["nachfrage"]["grundniveau"] * regionsniveau * schwerpunkt * saison_nachfrage
            * ursachenwirkung * m.trend(segment, tag.spieljahr) * saettigung)
    return {"wert": max(0.15, wert), "ursachen": idx["ursachen"], "saettigung": saettigung,
            "saison": saison_nachfrage, "region": regionsniveau * schwerpunkt}


def _preisklassenfaktor(preis_eur: float, modell: dict) -> float:
    punkte = modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"]
    if preis_eur <= punkte[0][0]:
        return punkte[0][1]
    for (x1, y1), (x2, y2) in zip(punkte, punkte[1:]):
        if preis_eur <= x2:
            anteil = (preis_eur - x1) / (x2 - x1) if x2 > x1 else 0.0
            return y1 + anteil * (y2 - y1)
    return punkte[-1][1]


def _p_ohne_abweichung(fahrzeug: Fahrzeug, preis_eur: float, tag: Tag, markt: Markt | None = None,
                       seed: str = "autohaus", modell: dict | None = None, kanon: dict | None = None,
                       reputation: float = 1.0) -> float:
    """Alle Faktoren der Verkaufswahrscheinlichkeit ausser der Preisabweichung."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["verkaufswahrscheinlichkeit"]
    nachfrage = nachfrage_index(fahrzeug.segment, fahrzeug.region, tag, markt, seed, modell, kanon)
    # Inseratsqualitaet, normiert: das Referenzinserat hat genau den Faktor 1,0 (siehe
    # preismodell.json, verkaufswahrscheinlichkeit.sichtbarkeit._normierung).
    sicht = cfg["sichtbarkeit"]
    summe = sum(sicht["kanal"].get(k, 0.0) for k in fahrzeug.kanaele)
    sichtbarkeit = min(sicht["summe_deckel"], summe)
    if fahrzeug.fotos >= sicht["fotos_gut_ab_anzahl"]:
        sichtbarkeit *= sicht["faktor_fotos_gut"]
    elif fahrzeug.fotos > 0:
        sichtbarkeit *= sicht["faktor_wenige_fotos"]
    else:
        sichtbarkeit *= sicht["faktor_ohne_fotos"]
    if not fahrzeug.historie_offengelegt:
        sichtbarkeit *= sicht["faktor_historie_nicht_offengelegt"]
    if not fahrzeug.beschreibung_vollstaendig:
        sichtbarkeit *= sicht["faktor_beschreibung_unvollstaendig"]
    unten, oben = cfg["reputationsfaktor_grenzen"]
    rep = min(oben, max(unten, reputation))
    return (cfg["p0"] * nachfrage["wert"] * sichtbarkeit * rep
            * _preisklassenfaktor(preis_eur, modell)
            * cfg["antriebsfaktor"].get(fahrzeug.antrieb, 1.0)
            * cfg["zustandsfaktor"][str(fahrzeug.zustandsstufe_gesamt())])


def verkaufswahrscheinlichkeit(fahrzeug: Fahrzeug, preis_eur: float, tag: Tag,
                               markt: Markt | None = None, seed: str = "autohaus",
                               modell: dict | None = None, kanon: dict | None = None,
                               reputation: float = 1.0) -> dict:
    """Kanon-Schnittstelle verkaufswahrscheinlichkeit_markttag(fahrzeug, preis, tag)."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["verkaufswahrscheinlichkeit"]
    bewertung = marktwert(fahrzeug, tag, markt, seed, modell, kanon)
    niveau = bewertung["inseratsniveau_eur"]
    # Belegtes Vertrauen (offene Historie, Gutachten, frische HU, Garantie) laesst Kaeufer einen
    # hoeheren Preis ohne laengere Standzeit akzeptieren - dieselben Bonusse und derselbe Deckel
    # wie in zahlungsbereitschaft(). Vorher wirkten sie nur auf die Zahlungsbereitschaft, nicht
    # auf die Verkaufsgeschwindigkeit; ein geprueftes Auto stand so lange wie ein ungeprueftes.
    # Die Standzeit-Eichung (R1 Q11, 55 bis 56 Tage beim Inseratsniveau) beschreibt den Markt im
    # Durchschnitt aller Inserate, ohne diese Vertrauenswirkung. Ein Haendler, der vollstaendig
    # offenlegt, darf schneller verkaufen; das deckt K1s Standzeitziel von 30 bis 70 Markttagen.
    # Ein Versuch am 2026-11-28, nur Vertrauen ueber der Offenlegung zaehlen zu lassen, liess die
    # Stufenleiter einbrechen (Spezialist mit Verlust) - die schnellere Standzeit ehrlicher
    # Haendler traegt das Geschaeft mit V8-Margen.
    if cfg.get("vertrauen_hebt_inseratsniveau", False):
        niveau *= 1.0 + vertrauensbonus(fahrzeug, modell)
    abweichung = (preis_eur - niveau) / niveau if niveau > 0 else 0.0
    p_basis = _p_ohne_abweichung(fahrzeug, preis_eur, tag, markt, seed, modell, kanon, reputation)
    p = p_basis * math.exp(-cfg["k"] * abweichung)
    if preis_eur > niveau * modell["exploitschutz"]["inseratspreis_deckel_faktor"]:
        p = cfg["p0"] * cfg["p_untergrenze_anteil_von_p0"]
    p = max(cfg["p0"] * cfg["p_untergrenze_anteil_von_p0"], min(cfg["p_deckel"], p))
    return {"p": p, "abweichung": abweichung, "inseratsniveau_eur": niveau,
            "marktwert_eur": bewertung["marktwert_eur"],
            "label": preislabel(preis_eur, niveau, modell)["label"]}


def standzeit_prognose(fahrzeug: Fahrzeug, preis_eur: float, tag: Tag, **kw) -> dict:
    """Kanon-Schnittstelle standzeit_prognose(fahrzeug, preis): Markttage und Standkosten."""
    modell = kw.get("modell") or lade_modell()
    p = verkaufswahrscheinlichkeit(fahrzeug, preis_eur, tag, **kw)["p"]
    tage = 1.0 / p if p > 0 else 9999.0
    kosten = standkosten(tage, fahrzeug, tag, **kw)
    return {"standzeit_markttage": tage, "standkosten_eur": kosten["gesamt_eur"],
            "satz_eur_je_markttag": kosten["satz_eur_je_markttag"], "p_markttag": p}


# --------------------------------------------------------------------------- Kosten

def standkosten(markttage: float, fahrzeug: Fahrzeug, tag: Tag | None = None,
                markt: Markt | None = None, seed: str = "autohaus", modell: dict | None = None,
                kanon: dict | None = None, wert_eur: float | None = None,
                flaechenfaktor: float = 1.0) -> dict:
    """Kanon-Schnittstelle standkosten(markttage, fahrzeug).

    Satz = Stellplatzkosten(Region) + Pflege und Standschaeden
           + (Wertverlustrate + Finanzierungszins) * Marktwert / Markttage je Jahr.
    Kalibriert auf die belegten rund 25 EUR je Standtag beim durchschnittlichen Haendlerfahrzeug.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["standkosten"]
    tag = tag or tag_aus_spieltag(1)
    if wert_eur is None:
        wert_eur = marktwert(fahrzeug, tag, markt, seed, modell, kanon)["marktwert_eur"]
    stellplatz = (modell["region"]["stellplatzkosten_eur_je_markttag"].get(fahrzeug.region, 9.0)
                  * flaechenfaktor)
    pflege = cfg["pflege_und_standschaeden_eur_je_markttag"]
    alter = fahrzeug.alter_jahre
    acfg = modell["alterskurve"]
    if alter <= 5:
        rate = acfg["verfall_jahr_2_bis_5"]
    elif alter <= 12:
        rate = acfg["verfall_jahr_6_bis_12"]
    else:
        rate = acfg["verfall_ab_jahr_13"]
    rate *= acfg["klassenfaktor"][kanon["segmente"][fahrzeug.segment]["wertverlust_klasse"]]
    zins = cfg["finanzierungszins_jahr"]
    # Wertverlust und Zins sind Jahresraten. Geteilt wird durch die Markttage eines MARKTjahres
    # (336), nicht durch die eines Spieljahres (2352): ein Markttag entspricht einem echten Tag,
    # ein Spieljahr enthaelt sieben Marktjahre (Kanon welt.marktzeit, K1 Abschnitt 2).
    wertanteil = (rate + zins) * wert_eur / modell["zeit"]["markttage_je_marktjahr"]
    satz = stellplatz + pflege + wertanteil
    unten, oben = cfg["satz_grenzen_eur"]
    satz = min(oben, max(unten, satz))
    return {"satz_eur_je_markttag": satz, "gesamt_eur": satz * max(0.0, markttage),
            "stellplatz_eur": stellplatz, "pflege_eur": pflege, "wertanteil_eur": wertanteil,
            "wertverlustrate_jahr": rate, "zinsrate_jahr": zins}


def winterlager(fahrzeug: Fahrzeug, einkaufspreis_eur: float, spieltage: int,
                rang: str = "fachhaendler", modell: dict | None = None) -> dict:
    """Kosten, ein abgemeldetes Fahrzeug ausserhalb des Marktes zu lagern (K1 Abschnitt 12.4).

    Ein eingelagertes Fahrzeug ist nicht inseriert und nimmt nicht am Markt teil. Seine Kosten
    laufen deshalb in SPIELzeit (Kalender), nicht in Marktzeit: Lagerplatz je Spieltag, Zins auf
    das gebundene Kapital je Kalenderjahr und einmal Ein- und Auslagern. Der Wertverlust steckt
    allein in der Alterskurve, weil das Fahrzeugalter im Kalender laeuft.
    """
    modell = modell or lade_modell()
    cfg = modell["winterlager"]
    tage = max(int(spieltage), int(cfg["mindestdauer_spieltage"]))
    lager = cfg["lagerplatz_eur_je_spieltag"] * tage
    zins = (cfg["zins_jahr_auf_einkaufspreis"] * max(0.0, einkaufspreis_eur)
            * tage / modell["zeit"]["spieltage_je_jahr"])
    return {"kosten_eur": lager + zins + cfg["ein_und_auslagern_eur"], "lager_eur": lager,
            "zins_eur": zins, "ein_und_auslagern_eur": cfg["ein_und_auslagern_eur"],
            "spieltage": tage, "plaetze": cfg["plaetze_je_rang"].get(rang, 0),
            "verkauf_aus_dem_lager": cfg["verkauf_aus_dem_lager"]}


def saisonlager_rechnung(fahrzeug: Fahrzeug, einkaufspreis_eur: float, kauftag: Tag,
                         verkaufstag: Tag, aufbereitung: str = "standard",
                         markt: Markt | None = None, seed: str = "autohaus",
                         modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Deckungsbeitrag zweier Wege fuer dasselbe Fahrzeug zum selben Einkaufspreis:
    sofort aufbereiten und verkaufen, oder einlagern und in der Saison verkaufen.

    Beide Wege tragen dieselben Verkaufskosten (Aufbereitung, Standkosten der Zielstandzeit,
    Gewaehrleistung, Nebenkosten, Umsatzsteuer auf die Marge); der Lagerweg zusaetzlich die
    Lagerkosten. Das Alter waechst um die Lagerdauer.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    m = markt or _markt(seed, modell, kanon)

    def weg(f: Fahrzeug, tag: Tag) -> dict:
        g = max_einkaufspreis(f, tag, None, aufbereitung, None, "eigene_werkstatt", True, m, seed,
                              modell, kanon)
        v = g["marktwert_nach_arbeit_eur"]
        steuer = differenzbesteuerung(einkaufspreis_eur, v, modell)["umsatzsteuer_eur"]
        db = (v - einkaufspreis_eur - steuer - g["reparatur_eur"] - g["aufbereitung_eur"]
              - g["standkosten_eur"] - g["gewaehrleistungsruecklage_eur"] - g["nebenkosten_eur"])
        return {"marktwert_eur": v, "umsatzsteuer_eur": steuer, "deckungsbeitrag_eur": db}

    sofort = weg(fahrzeug, kauftag)
    lagertage = max(0, verkaufstag.spieltag - kauftag.spieltag)
    spaeter_fz = copy.deepcopy(fahrzeug)
    spaeter_fz.alter_jahre = fahrzeug.alter_jahre + lagertage / modell["zeit"]["spieltage_je_jahr"]
    spaeter = weg(spaeter_fz, verkaufstag)
    lager = winterlager(fahrzeug, einkaufspreis_eur, lagertage, modell=modell)
    spaeter["lagerkosten_eur"] = lager["kosten_eur"]
    spaeter["deckungsbeitrag_eur"] -= lager["kosten_eur"]
    return {"sofort": sofort, "nach_lager": spaeter, "lagertage": lager["spieltage"],
            "vorteil_lager_eur": spaeter["deckungsbeitrag_eur"] - sofort["deckungsbeitrag_eur"],
            "lager": lager}


def gewaehrleistungsrisiko(fahrzeug: Fahrzeug, verkaufspreis_eur: float,
                           alle_maengel_offengelegt: bool = True,
                           modell: dict | None = None) -> dict:
    """Kanon-Schnittstelle gewaehrleistungsrisiko(fahrzeug, verkauf): Ruecklage je Verkauf."""
    modell = modell or lade_modell()
    cfg = modell["gewaehrleistung"]
    r = cfg["risikofaktor"]
    risiko = r["grundwert"]
    risiko += r["je_jahr_ueber_acht"] * max(0.0, fahrzeug.alter_jahre - 8)
    risiko += r["je_notloesung"] * fahrzeug.notloesungen
    for bauteil in modell["zustand"]["technikbauteile"]:
        stufe = fahrzeug.zustand.get(bauteil, 2)
        if stufe == 3:
            risiko += r["je_technikbauteil_stufe3"]
        elif stufe >= 4:
            risiko += r["je_technikbauteil_stufe4"]
    if alle_maengel_offengelegt:
        risiko += r["alle_maengel_offengelegt"]
    unten, oben = r["grenzen"]
    risiko = min(oben, max(unten, risiko))
    grund = min(cfg["ruecklage_max_eur"],
                max(cfg["ruecklage_min_eur"], cfg["ruecklage_satz_vom_verkaufspreis"] * verkaufspreis_eur))
    ruecklage = grund * risiko
    if fahrzeug.gewaehrleistung_verkuerzt:
        ruecklage *= (1.0 - cfg["verkuerzung_senkt_ruecklage_um"])
    return {"ruecklage_eur": ruecklage, "risikofaktor": risiko, "grundbetrag_eur": grund,
            "haftung_monate": cfg["haftung_monate_verkuerzt"] if fahrzeug.gewaehrleistung_verkuerzt
            else cfg["haftung_monate_standard"],
            "beweislast_monate": cfg["beweislast_monate"]}


def differenzbesteuerung(einkaufspreis_eur: float, verkaufspreis_eur: float,
                         modell: dict | None = None) -> dict:
    """Kanon-Schnittstelle differenzbesteuerung(einkauf, verkauf): Paragraf 25a UStG, eine Zeile."""
    modell = modell or lade_modell()
    cfg = modell["steuern"]
    marge = verkaufspreis_eur - einkaufspreis_eur
    if marge <= 0 and cfg["negative_marge_ergibt_null"]:
        steuer = 0.0
    else:
        steuer = marge * cfg["faktor_in_der_marge"]
    return {"marge_eur": marge, "umsatzsteuer_eur": steuer, "marge_nach_steuer_eur": marge - steuer,
            "zeile": f"VK {verkaufspreis_eur:,.0f} - EK {einkaufspreis_eur:,.0f} = Marge "
                     f"{marge:,.0f}, davon USt {steuer:,.0f}".replace(",", ".")}


def zielrohertrag(marktwert_eur: float, modell: dict | None = None) -> dict:
    """Zielrohertrag als Grundbetrag plus Anteil: bei billigen Fahrzeugen prozentual viel, absolut wenig."""
    modell = modell or lade_modell()
    cfg = modell["einkauf"]
    betrag = cfg["zielrohertrag_grundbetrag_eur"] + cfg["zielrohertrag_anteil_vom_marktwert"] * marktwert_eur
    unten, oben = cfg["zielrohertrag_grenzen_prozent"]
    betrag = min(oben * marktwert_eur, max(unten * marktwert_eur, betrag))
    return {"betrag_eur": betrag,
            "prozent": betrag / marktwert_eur if marktwert_eur > 0 else 0.0}


def max_einkaufspreis(fahrzeug: Fahrzeug, tag: Tag, zielrohertrag_prozent: float | None = None,
                      aufbereitung: str = "standard", ziel_standzeit_markttage: int | None = None,
                      werkstatt: str = "eigene_werkstatt", reparieren: bool = True,
                      markt: Markt | None = None, seed: str = "autohaus",
                      modell: dict | None = None, kanon: dict | None = None,
                      pruefstufe: str = "sichtpruefung", flaechenfaktor: float = 1.0,
                      eigener_aufbereiter: bool = False) -> dict:
    """Kanon-Schnittstelle max_einkaufspreis(fahrzeug, zielrohertrag_prozent).

    Top-down-Rechnung der Branche. Mit Differenzbesteuerung gilt exakt:
        EK = V - 1,19 * (Zielrohertrag + alle uebrigen Kosten)
    weil die Umsatzsteuer 19/119 der Marge betraegt und die Marge selbst von EK abhaengt.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    nach = copy.deepcopy(fahrzeug)
    reparatur_eur = 0.0
    reparatur_markttage = 0.0
    if reparieren:
        for bauteil in modell["zustand"]["technikbauteile"]:
            if nach.zustand.get(bauteil, 2) > 2:
                r = reparaturkosten(nach, bauteil, "standard", werkstatt, None, modell, kanon)
                reparatur_eur += r["gesamt_eur"]
                reparatur_markttage += r["dauer_markttage"]
                nach.zustand[bauteil] = modell["reparatur"]["zielstufe_nach_reparatur"]
    wirkung = aufbereitungswirkung(nach, aufbereitung, modell, kanon)
    for bauteil, stufe in wirkung["zustand_nachher"].items():
        nach.zustand[bauteil] = stufe
    nach.aufbereitung = aufbereitung
    aufbereitung_eur = wirkung["kosten_eur"]
    # Eigener Aufbereiter: sein Lohn steht schon in den Fixkosten, je Fahrzeug faellt nur noch
    # das Material an - dasselbe Prinzip wie der niedrige Satz der eigenen Werkstatt.
    if eigener_aufbereiter:
        aufbereitung_eur *= modell["aufbereitung"]["kostenanteil_mit_eigenem_aufbereiter"]
    aufbereitung_markttage = wirkung["dauer_markttage"]

    bewertung = marktwert(nach, tag, markt, seed, modell, kanon)
    v = bewertung["marktwert_eur"]
    ziel = ziel_standzeit_markttage or modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"]
    satz = standkosten(1, nach, tag, markt, seed, modell, kanon, wert_eur=v,
                       flaechenfaktor=flaechenfaktor)["satz_eur_je_markttag"]
    standtage = ziel + reparatur_markttage + aufbereitung_markttage
    standkosten_eur = satz * standtage
    gewaehr = gewaehrleistungsrisiko(nach, v, True, modell)["ruecklage_eur"]
    nk = modell["nebenkosten"]
    pruefkosten_eur = modell["einkauf"]["pruefstufen"][pruefstufe]["kosten_eur"]
    hu_eur = hu_erwartungskosten(nach, modell, kanon)["gesamt_eur"] if not fahrzeug.hu_gueltig \
        else 0.0
    nebenkosten_eur = (nk["transport_selbst_eur"]
                       + nk["inseratsgebuehr_eur_je_marktmonat"]["onlineboerse"] * standtage / 28.0
                       + pruefkosten_eur + hu_eur)
    if fahrzeug.einkaufsquelle == "haendlerauktion":
        nebenkosten_eur += nk["auktion_kommission_fix_eur"]

    if zielrohertrag_prozent is None:
        ziel_eur = zielrohertrag(v, modell)["betrag_eur"]
    else:
        ziel_eur = zielrohertrag_prozent * v

    kosten_ohne_ek = reparatur_eur + aufbereitung_eur + standkosten_eur + gewaehr + nebenkosten_eur
    steuerhebel = 1.0 / (1.0 - modell["steuern"]["faktor_in_der_marge"])  # = 1,19
    ek = v - steuerhebel * (ziel_eur + kosten_ohne_ek)
    handelbar = ek > 0
    return {
        "max_einkaufspreis_eur": ek,
        "handelbar": handelbar,
        "marktwert_nach_arbeit_eur": v,
        "reparatur_eur": reparatur_eur,
        "aufbereitung_eur": aufbereitung_eur,
        "standkosten_eur": standkosten_eur,
        "standtage_erwartet": standtage,
        "gewaehrleistungsruecklage_eur": gewaehr,
        "nebenkosten_eur": nebenkosten_eur,
        "pruefkosten_eur": pruefkosten_eur,
        "zielrohertrag_eur": ziel_eur,
        "zielrohertrag_prozent": ziel_eur / v if v > 0 else 0.0,
        "steuerhebel": steuerhebel,
        "handelsspanne_eur": v - ek if handelbar else None,
        "handelsspanne_prozent": (v - ek) / v if (handelbar and v > 0) else None,
        "fahrzeug_nach_arbeit": nach,
    }


def vertrauensbonus(fahrzeug: Fahrzeug, modell: dict | None = None) -> float:
    """Belegtes Vertrauen als Anteil am Wert: offene Historie, Gutachten, frische HU, Garantie.

    Gedeckelt (zahlungsbereitschaft.vertrauensbonus.deckel). Genutzt von der
    Zahlungsbereitschaft und - seit der Stufen-Neuauslegung - vom Inseratsniveau, an dem die
    Verkaufswahrscheinlichkeit die Preisabweichung misst.
    """
    modell = modell or lade_modell()
    vb = modell["zahlungsbereitschaft"]["vertrauensbonus"]
    vertrauen = 0.0
    if fahrzeug.historie_offengelegt:
        vertrauen += vb["vollstaendige_offenlegung"]
    if fahrzeug.gutachten_vorhanden:
        vertrauen += vb["gutachten_vorhanden"]
    if fahrzeug.hu_gueltig and fahrzeug.hu_markttage_seit <= modell["historie"]["hu"]["frisch_bis_markttage"]:
        vertrauen += vb["hu_frisch"]
    if fahrzeug.garantie_enthalten:
        vertrauen += vb["garantie_enthalten"]
    return min(vb["deckel"], vertrauen)


def zahlungsbereitschaft(kundentyp: str, fahrzeug: Fahrzeug, tag: Tag, budget_eur: float | None = None,
                         passung: float = 0.5, finanzierung: bool = False,
                         markt: Markt | None = None, seed: str = "autohaus",
                         modell: dict | None = None, kanon: dict | None = None) -> dict:
    """Kanon-Schnittstelle zahlungsbereitschaft(kunde, fahrzeug, tag) - Grundlage fuer K2."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    cfg = modell["zahlungsbereitschaft"]
    v = marktwert(fahrzeug, tag, markt, seed, modell, kanon)["marktwert_eur"]
    aufschlag = cfg["aufschlag_kundentyp"].get(kundentyp, 0.0)
    passungsbonus = cfg["passungsbonus_deckel"] * max(0.0, min(1.0, passung))
    vb = cfg["vertrauensbonus"]
    vertrauen = vertrauensbonus(fahrzeug, modell)
    if fahrzeug.tacho_nachgewiesen or (fahrzeug.unfall != "keine" and not fahrzeug.unfall_offengelegt):
        vertrauen += vb["verschweigen_aufgedeckt"]
    if fahrzeug.gewaehrleistung_verkuerzt:
        vertrauen += vb["gewaehrleistung_verkuerzt"]
    wert = v * (1.0 + aufschlag + passungsbonus + vertrauen)
    grenze = None
    if budget_eur is not None:
        grenze = budget_eur * (cfg["budget_deckel_mit_finanzierung"] if finanzierung else 1.0)
        wert = min(wert, grenze)
    return {"zahlungsbereitschaft_eur": wert, "marktwert_eur": v, "aufschlag_kundentyp": aufschlag,
            "passungsbonus": passungsbonus, "vertrauensbonus": vertrauen, "budgetgrenze_eur": grenze}


def verhandlungsnachlass(u: float, standtage: int = 0, kundentyp: str = "familie",
                         modell: dict | None = None) -> float:
    """Nachlass auf den Inseratspreis als Anteil. Verteilung aus R1 Abschnitt 3.6."""
    modell = modell or lade_modell()
    cfg = modell["nachlass"]
    wert = _dreieck(u, cfg["min_prozent"], cfg["modus_prozent"], cfg["max_prozent"])
    schwellen = sorted((s for s in cfg["zuschlag_standtage"] if not s.startswith("_")), key=int)
    for schwelle in schwellen:
        if standtage >= int(schwelle):
            wert += cfg["zuschlag_standtage"][schwelle]
    wert += cfg["zuschlag_kundentyp"].get(kundentyp, 0.0)
    return max(0.0, min(cfg["harte_obergrenze_prozent"], wert))


# --------------------------------------------------------------------------- Fahrzeugerzeugung

_SEGMENT_GEWICHT = {
    "kleinstwagen": 0.07, "kleinwagen": 0.19, "kompaktklasse": 0.24, "mittelklasse": 0.14,
    "obere_mittelklasse": 0.07, "oberklasse": 0.03, "suv_gelaendewagen": 0.13,
    "transporter": 0.08, "cabrio_roadster": 0.03, "sportwagen_coupe": 0.02,
}
_ANTRIEB_GEWICHT = {
    "benzin": 0.45, "diesel": 0.25, "mild_hybrid": 0.07, "vollhybrid": 0.07,
    "plugin_hybrid": 0.04, "elektro": 0.1, "autogas": 0.02,
}
_QUELLE_GEWICHT = {
    "privatinserat": 0.42, "haendlerauktion": 0.2, "inzahlungnahme": 0.12, "insolvenzposten": 0.03,
    "behoerdenverkauf": 0.03, "leasingrueckgabe": 0.08, "haendlerkollege": 0.06, "import": 0.04,
    "nachlass": 0.02,
}


def _waehle(gewichte: dict[str, float], u: float) -> str:
    summe = sum(gewichte.values())
    ziel = u * summe
    laufend = 0.0
    for schluessel, g in gewichte.items():
        laufend += g
        if ziel <= laufend:
            return schluessel
    return list(gewichte)[-1]


def erzeuge_angebot(seed: str, nummer: int, tag: Tag, region: str, modell: dict, kanon: dict,
                    segment: str | None = None, gewichte: dict | None = None) -> Fahrzeug:
    """Ein Marktangebot, vollstaendig aus dem Seed bestimmt. gewichte: Segmentmix (AP115, Schalter
    fahrzeugvielfalt); ohne die feste Tabelle _SEGMENT_GEWICHT wie vor AP115."""
    s = (seed, "angebot", nummer)
    mix = _SEGMENT_GEWICHT if gewichte is None else {k: float(v) for k, v in gewichte.items() if not k.startswith("_")}
    seg = segment or _waehle(mix, _gleichverteilt(*s, "segment"))
    moegliche_marken = [m for m, d in kanon["marken"].items() if seg in d["segmente"]] or list(kanon["marken"])
    marke = moegliche_marken[_samen(*s, "marke") % len(moegliche_marken)]
    antrieb = _waehle(_ANTRIEB_GEWICHT, _gleichverteilt(*s, "antrieb"))
    if seg in ("transporter",) and antrieb in ("cabrio_roadster",):
        antrieb = "diesel"
    quelle = _waehle(_QUELLE_GEWICHT, _gleichverteilt(*s, "quelle"))
    lebensdauer = kanon["segmente"][seg]["typische_lebensdauer_jahre"]
    u_alter = _gleichverteilt(*s, "alter")
    alter = 1.0 + (u_alter ** 1.5) * (lebensdauer + 4)
    km_streuung = 0.55 + 0.95 * _gleichverteilt(*s, "km")
    km = int(max(3000, modell["kilometer"]["normlaufleistung_je_jahr"] * alter * km_streuung))
    zustand = dict(STANDARDZUSTAND)
    verschleiss = min(1.0, (alter / max(6.0, lebensdauer)) * (0.6 + 0.8 * _gleichverteilt(*s, "pflege")))
    for i, bauteil in enumerate(STANDARDZUSTAND):
        u = _gleichverteilt(*s, "bauteil", bauteil)
        schwelle = verschleiss * (0.9 + 0.4 * ((i % 3) / 2.0))
        if u < schwelle * 0.12:
            zustand[bauteil] = 4
        elif u < schwelle * 0.55:
            zustand[bauteil] = 3
        elif u > 0.97 and alter < 4:
            zustand[bauteil] = 1
    ausstattung = ["basis"]
    for gruppe in ("komfort", "sicherheit", "infotainment", "winter", "optik", "zugkraft"):
        if _gleichverteilt(*s, "aus", gruppe) < 0.38:
            ausstattung.append(gruppe)
    f = Fahrzeug(
        segment=seg, marke=marke, antrieb=antrieb, alter_jahre=round(alter, 2), km=km,
        zustand=zustand, ausstattung=ausstattung, region=region, einkaufsquelle=quelle,
        vorbesitzer=1 + int(_gleichverteilt(*s, "vb") * 4),
        hu_gueltig=_gleichverteilt(*s, "hu") > 0.22,
        hu_markttage_seit=int(_gleichverteilt(*s, "hus") * 700),
        scheckheft=_gleichverteilt(*s, "sh") < 0.35,
        batteriezustand="belegt_gut" if _gleichverteilt(*s, "bat") < 0.3 else
                        ("belegt_mittel" if _gleichverteilt(*s, "bat") < 0.75 else "unbelegt"),
        historienluecken=1 if _gleichverteilt(*s, "lu") < 0.22 else 0,
    )
    u_unfall = _gleichverteilt(*s, "unfall")
    if u_unfall < 0.06:
        f.unfall, f.unfall_reparaturkosten_eur = "schwer", 9000.0
    elif u_unfall < 0.14:
        f.unfall, f.unfall_reparaturkosten_eur = "mittel", 4600.0
    elif u_unfall < 0.26:
        f.unfall, f.unfall_reparaturkosten_eur = "leicht", 1800.0
    elif u_unfall < 0.34:
        f.unfall, f.unfall_reparaturkosten_eur = "bagatelle", 450.0
    rate = modell["historie"]["tachomanipulation"].get(f"rate_{quelle}", 0.0)
    if _gleichverteilt(*s, "tacho") < rate:
        f.tacho_manipuliert = True
        f.km_echt = f.km
        rueck = modell["historie"]["tachomanipulation"]["typischer_rueckdreh_km"]
        f.km = max(3000, f.km - int(rueck[0] + _gleichverteilt(*s, "rd") * (rueck[1] - rueck[0])))
        f.historienluecken += 1
    if _gleichverteilt(*s, "wasser") < 0.02:
        f.wasserschaden = True
    return f


# --------------------------------------------------------------------------- Strategien

STRATEGIEN: dict[str, dict] = {
    "lehrbuch": {
        "reserve_marktmonate": 1.5,
        "pruefstufe": "vollcheck",
        "beschreibung": "Top-down-Disziplin: kauft nur unter der eigenen Einkaufsgrenze, bereitet auf, "
                        "repariert was sich rechnet, inseriert zum Vorschlagspreis",
        "zielrohertrag": None, "aufbereitung": "standard", "reparieren": True,
        "preisaufschlag": 0.0, "kanaele": ["hof", "onlineboerse"], "fotos": 12,
        "offenlegen": True, "senkung_je_schwelle": 0.04, "grosshandel_ab": 105,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "kredit": 0.5, "sicherheitsabstand": 0.0,
    },
    "billigkauf_flipper": {
        "reserve_marktmonate": 1.0,
        "pruefstufe": "sichtpruefung",
        "beschreibung": "Nur billige Fahrzeuge, keine Reparatur, kleinste Aufbereitung, hohe Stueckzahl",
        "zielrohertrag": None, "aufbereitung": "basis", "reparieren": False,
        "preisaufschlag": 0.01, "kanaele": ["hof", "onlineboerse"], "fotos": 6,
        "offenlegen": False, "senkung_je_schwelle": 0.05, "grosshandel_ab": 90,
        "wertfilter": (0, 9000), "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "kredit": 0.4, "sicherheitsabstand": 0.0,
    },
    "qualitaetsfokus": {
        "reserve_marktmonate": 2.0,
        "pruefstufe": "gutachten",
        "beschreibung": "Nur junge, gut erhaltene Fahrzeuge, Premium-Aufbereitung, hoher Preis, Geduld",
        "zielrohertrag": None, "aufbereitung": "premium", "reparieren": True,
        "preisaufschlag": 0.05, "kanaele": ["hof", "onlineboerse"], "fotos": 16,
        "offenlegen": True, "senkung_je_schwelle": 0.03, "grosshandel_ab": 140,
        "wertfilter": (9000, 10 ** 9), "zustandsfilter": 3, "altersfilter": (0, 10),
        "quellenfilter": None, "kredit": 0.6, "sicherheitsabstand": 0.0,
    },
    "reparatur_flip": {
        "reserve_marktmonate": 1.5,
        "pruefstufe": "technikpruefung",
        "beschreibung": "Kauft absichtlich Fahrzeuge mit Technikmaengeln und setzt sie instand",
        "zielrohertrag": None, "aufbereitung": "standard", "reparieren": True,
        "preisaufschlag": 0.0, "kanaele": ["hof", "onlineboerse"], "fotos": 12,
        "offenlegen": True, "senkung_je_schwelle": 0.04, "grosshandel_ab": 110,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "braucht_mangel": True, "kredit": 0.55, "sicherheitsabstand": 0.0,
    },
    "preisdruecker": {
        "reserve_marktmonate": 1.0,
        "pruefstufe": "probefahrt",
        "beschreibung": "Inseriert deutlich unter dem Inseratsniveau fuer kurze Standzeiten",
        "zielrohertrag": None, "aufbereitung": "basis", "reparieren": False,
        "preisaufschlag": -0.08, "kanaele": ["hof", "onlineboerse"], "fotos": 10,
        "offenlegen": True, "senkung_je_schwelle": 0.03, "grosshandel_ab": 75,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "kredit": 0.5, "sicherheitsabstand": 0.08,
    },
    "inserat_spam": {
        "reserve_marktmonate": 1.0,
        "pruefstufe": "sichtpruefung",
        "beschreibung": "Alle Kanaele, viele Fotos, hoher Preis - testet die Inseratsgebuehren",
        "zielrohertrag": None, "aufbereitung": "basis", "reparieren": False,
        "preisaufschlag": 0.12, "kanaele": ["hof", "onlineboerse", "anzeigenblatt", "stammkunde"],
        "fotos": 20, "offenlegen": True, "senkung_je_schwelle": 0.02, "grosshandel_ab": 160,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "kredit": 0.6, "sicherheitsabstand": 0.0,
    },
    "auktions_arbitrage": {
        "reserve_marktmonate": 1.2,
        "pruefstufe": "probefahrt",
        "beschreibung": "Kauft nur auf Haendlerauktionen und verkauft schnell weiter",
        "zielrohertrag": None, "aufbereitung": "standard", "reparieren": True,
        "preisaufschlag": -0.03, "kanaele": ["hof", "onlineboerse"], "fotos": 12,
        "offenlegen": True, "senkung_je_schwelle": 0.04, "grosshandel_ab": 95,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None,
        "quellenfilter": ["haendlerauktion", "insolvenzposten", "behoerdenverkauf", "leasingrueckgabe"],
        "kredit": 0.6, "sicherheitsabstand": 0.0,
    },
    "kredithebel": {
        "reserve_marktmonate": 0.15,
        "pruefstufe": "technikpruefung",
        "beschreibung": "Reizt die Kreditlinie aus und haelt den Hof dauerhaft voll",
        "zielrohertrag": None, "aufbereitung": "standard", "reparieren": True,
        "preisaufschlag": 0.0, "kanaele": ["hof", "onlineboerse"], "fotos": 12,
        "offenlegen": True, "senkung_je_schwelle": 0.04, "grosshandel_ab": 105,
        "wertfilter": None, "zustandsfilter": None, "altersfilter": None, "quellenfilter": None,
        "kredit": 1.0, "sicherheitsabstand": -0.02,
    },
}


# --------------------------------------------------------------------------- Betrieb

@dataclass
class Posten:
    """Ein Fahrzeug im Bestand mit allen bisherigen Kosten."""
    fahrzeug: Fahrzeug
    einkauf_eur: float
    gekauft_am: int                 # Markttag
    reparatur_eur: float = 0.0
    aufbereitung_eur: float = 0.0
    nebenkosten_eur: float = 0.0
    bereit_ab: int = 0              # Markttag, ab dem inseriert wird
    inseratspreis_eur: float = 0.0
    standkosten_eur: float = 0.0
    satz_eur: float = 0.0
    verkaufstag: int = 10 ** 9
    senkungen: int = 0
    marktwert_bei_einkauf_eur: float = 0.0


class Betrieb:
    """Ein Autohaus auf einer Fortschrittsstufe, gesteuert von einer Strategie."""

    def __init__(self, seed: str, strategie: str, stufe_id: str = "fachhaendler",
                 jahre: int = 3, region: str = "walbek", modell: dict | None = None,
                 kanon: dict | None = None, standorte: int = 1):
        self.modell = modell or lade_modell()
        self.kanon = kanon or lade_kanon_daten()
        self.seed = f"{seed}|{strategie}|{stufe_id}"
        self.strategie_name = strategie
        self.strategie = STRATEGIEN[strategie]
        self.stufe = next(s for s in self.modell["fortschritt_referenz"]["stufen"]
                          if s["id"] == stufe_id)
        self.jahre = int(jahre)
        self.region = region
        self.markttage_gesamt = self.jahre * self.modell["zeit"]["markttage_je_jahr"]
        self.markt = Markt(self.seed, self.modell, self.kanon, self.markttage_gesamt + 400)

        # Das Eigenkapital der Stufe gehoert dem ganzen Betrieb; jeder Standort bekommt
        # seinen Anteil. Die Privatentnahme des Inhabers faellt nur einmal an, nicht je Hof.
        self.standorte = max(1, int(standorte))
        # Ein Hof im Dorf ist kleiner als einer in der Innenstadt. Die Stufe nennt die
        # Groesse fuer Walbek (dort wurde kalibriert); jeder andere Standort wird mit der
        # Nachfrage seiner Region skaliert. Ohne das verhungert ein 44-Platz-Hof in
        # Oberdorne an der Marktsaettigung, obwohl das Geschaeft als solches tragfaehig ist.
        grund = self.modell["region"]["nachfrage_grundfaktor"]
        self.regionsgroesse = grund.get(region, 1.0) / grund["walbek"]
        self.plaetze = max(5, int(round(self.stufe["stellplaetze"] * self.regionsgroesse)))
        self.buehnen = max(1, int(round(self.stufe["hebebuehnen"] * self.regionsgroesse)))
        voll = list(self.stufe["mitarbeiter"])
        anzahl = int(round(len(voll) * self.regionsgroesse))
        self.mitarbeiter = voll[:max(0, min(len(voll), anzahl))]
        # Verkaeufer: bis zur Stufen-Neuauslegung (2026-11-28) reine Kosten ohne Wirkung - er
        # verkaufte kein Auto schneller, und seine Provision wurde nie gebucht. Jetzt hebt er
        # die Verkaufswahrscheinlichkeit und kostet je Verkauf Provision.
        self.verkaeufer = sum(1 for r in self.mitarbeiter if r == "verkaeufer")
        self.eigenkapital = float(self.stufe["eigenkapital_start_eur"]) / self.standorte
        self.liquiditaet = self.eigenkapital
        self.kredit = 0.0
        self.bestand: list[Posten] = []
        self.angebotsnummer = 0
        self.reputation = 1.0

        # Buch
        self.umsatz = 0.0
        self.einkaufsvolumen = 0.0
        self.handelsspanne = 0.0
        self.umsatzsteuer = 0.0
        self.rohertrag = 0.0
        self.deckungsbeitrag = 0.0
        self.standkosten_gesamt = 0.0
        self.fixkosten_gesamt = 0.0
        self.reparatur_gesamt = 0.0
        self.aufbereitung_gesamt = 0.0
        self.nebenkosten_gesamt = 0.0
        self.gewaehrleistung_gesamt = 0.0
        self.zinsen_gesamt = 0.0
        self.ertragsteuer_gesamt = 0.0
        self.service_db_gesamt = 0.0
        self.provision_gesamt = 0.0
        self.notverkaeufe = 0
        # Umsatz der Werkstatt mit fremden Kunden. Er gehoert in den Nenner der Umsatzrendite:
        # die belegte Branchenrendite von 1,0 bis 1,4 Prozent (V8, R1 Abschnitt 3.3) bezieht
        # sich auf den Gesamtumsatz, nicht auf den Fahrzeugumsatz allein. Ohne ihn erschien ein
        # kleiner Hof mit Werkstatt bis zu einem Fuenftel rentabler, als er ist.
        self.umsatz_service = 0.0
        self.zusatz_db_gesamt = 0.0
        self.grosshandelsverluste = 0.0

        self.verkaeufe: list[dict] = []
        self.abgaben_grosshandel = 0
        self.kapitalkurve: list[tuple[int, float, float]] = []   # (markttag, eigenkapital, liquiditaet)
        self.jahresergebnis: list[float] = []
        self.zahlungsunfaehig_am: int | None = None
        self.liquiditaetswarnungen = 0
        self._tagesburn = 0.0
        self._ergebnis_jahr = 0.0
        self._ergebnis_quartal = 0.0

    # -- Hilfen -----------------------------------------------------------
    def fixkosten_je_markttag(self) -> float:
        cfg = self.modell["fixkosten"]
        sid = self.stufe["id"]
        betrieb = sum(posten[sid] for name, posten in cfg["betrieb_eur_je_marktmonat"].items()
                      if not name.startswith("_"))
        # Ein Zweigbetrieb in einer schwachen Region ist kleiner (Stellplaetze, Buehnen, Personal
        # werden schon mit der Regionsgroesse skaliert) - dann auch Gebaeude, Versicherung,
        # Werbung. Bis zur Stufen-Neuauslegung (2026-11-28) zahlte der Hof in Oberdorne die vollen
        # Betriebskosten des Haupthauses und ging als einziger Standort pleite, obwohl K1 selbst
        # verlangt: Zweigbetrieb nur kostendeckend (exploitschutz.zweigbetrieb_nur_kostendeckend).
        if cfg.get("betrieb_skaliert_mit_regionsgroesse", False):
            betrieb *= self.regionsgroesse
        loehne = 0.0
        lcfg = cfg["loehne_eur_je_marktmonat"]
        for rolle in self.mitarbeiter:
            loehne += lcfg["verkaeufer_fixum"] if rolle == "verkaeufer" else lcfg.get(rolle, 3000)
        loehne *= (1.0 + lcfg["arbeitgeberaufschlag"])
        # Die Arbeit des Inhabers ist nicht gratis: seine Privatentnahme ist eine Kostenzeile
        # wie jede andere, sonst rechnet sich der Betrieb zu gut.
        entnahme = cfg["inhaberentnahme_eur_je_marktmonat"][sid] / self.standorte
        return (betrieb + loehne + entnahme) / self.modell["zeit"]["markttage_je_marktmonat"]

    def service_je_markttag(self) -> float:
        """Deckungsbeitrag der Werkstatt je Markttag.

        Eine Hebebuehne verdient nur, wenn jemand an ihr arbeitet. Ohne Mechaniker oder
        Werkstattmeister schraubt der Inhaber selbst und schafft nur einen Teil davon.
        """
        cfg = self.modell["servicegeschaeft"]
        personal = sum(1 for r in self.mitarbeiter if r in ("mechaniker", "werkstattmeister"))
        bedient = min(self.buehnen, max(1, personal))
        satz = cfg["deckungsbeitrag_je_hebebuehne_je_markttag_eur"]
        if personal == 0:
            satz *= cfg["deckungsbeitrag_ohne_werkstattpersonal_anteil"]
        return satz * bedient

    def kreditlinie(self) -> float:
        cfg = self.modell["finanzierung"]
        bestandswert = sum(p.einkauf_eur for p in self.bestand)
        return (cfg["kreditlinie_anteil_bestandswert"] * bestandswert
                + cfg["kreditlinie_anteil_eigenkapital"] * max(0.0, self.eigenkapital)) \
            * self.strategie["kredit"]

    def flaechenfaktor(self) -> float:
        return self.modell["region"]["stellplatzkosten_rangfaktor"][self.stufe["id"]]

    def _satz(self, posten: Posten, tag: Tag) -> float:
        return standkosten(1, posten.fahrzeug, tag, self.markt, self.seed, self.modell,
                           self.kanon, wert_eur=posten.marktwert_bei_einkauf_eur,
                           flaechenfaktor=self.flaechenfaktor())["satz_eur_je_markttag"]

    # -- Einkauf ----------------------------------------------------------
    def _angebote(self, tag: Tag) -> list[Fahrzeug]:
        cfg = self.modell["einkauf"]["angebote_je_marktwoche_je_segment"]
        anteil = min(cfg["deckel_anteil_von_markttiefe"],
                     cfg["anteil_von_markttiefe_je_rang"][self.stufe["id"]])
        angebote: list[Fahrzeug] = []
        for segment, tiefe in self.modell["nachfrage"]["markttiefe_je_marktmonat"].items():
            if segment.startswith("_") or segment not in self.kanon["segmente"]:
                continue  # AP115: Segmente aus dem Kanon-Vorschlag w14 nur dort, wo der Kanon sie kennt
            anzahl = max(cfg["mindestens"], int(round(tiefe / 4.0 * anteil)))
            for _ in range(anzahl):
                self.angebotsnummer += 1
                angebote.append(erzeuge_angebot(self.seed, self.angebotsnummer, tag, self.region,
                                                self.modell, self.kanon, segment))
        # Die Auktionshalle in Lindhafen ist ein eigener Strom mit eigener Tiefe (R2 Abschnitt 11).
        auktionen = int(round(self.modell["einkauf"]["auktion_je_marktwoche_je_rang"]
                              [self.stufe["id"]] * self.regionsgroesse))
        for _ in range(max(1, auktionen)):
            self.angebotsnummer += 1
            f = erzeuge_angebot(self.seed, self.angebotsnummer, tag, self.region,
                                self.modell, self.kanon)
            f.einkaufsquelle = "haendlerauktion"
            angebote.append(f)
        return angebote

    def _einkaufspreis(self, fahrzeug: Fahrzeug, marktwert_eur: float, tag: Tag) -> float:
        cfg = self.modell["einkauf"]["abschlag_erwartet"]
        grund = cfg.get(fahrzeug.einkaufsquelle, 0.2)
        u = _gleichverteilt(self.seed, "abschlag", self.angebotsnummer)
        abschlag = grund + (u - 0.5) * 2 * cfg["streuung"]
        if marktwert_eur < cfg["kleinbetrag_grenze_eur"]:
            anteil = 1.0 - marktwert_eur / cfg["kleinbetrag_grenze_eur"]
            abschlag += (cfg["kleinbetrag_abschlag_max"] - grund) * anteil
        abschlag -= self.markt.einkaufsaufschlag(fahrzeug.segment, tag.markttag)
        abschlag = max(0.0, min(0.6, abschlag))
        preis = marktwert_eur * (1.0 - abschlag)
        if fahrzeug.einkaufsquelle == "haendlerauktion":
            nk = self.modell["nebenkosten"]
            preis += nk["auktion_kommission_fix_eur"] + nk["auktion_kommission_anteil"] * preis
        return preis

    def _passt(self, fahrzeug: Fahrzeug, marktwert_eur: float) -> bool:
        s = self.strategie
        band = self.stufe["preisband_marktwert_eur"]
        if not (band[0] <= marktwert_eur <= band[1]):
            return False
        if s["wertfilter"] and not (s["wertfilter"][0] <= marktwert_eur <= s["wertfilter"][1]):
            return False
        if s["zustandsfilter"] and fahrzeug.zustandsstufe_gesamt() > s["zustandsfilter"]:
            return False
        if s["altersfilter"] and not (s["altersfilter"][0] <= fahrzeug.alter_jahre <= s["altersfilter"][1]):
            return False
        if s["quellenfilter"] and fahrzeug.einkaufsquelle not in s["quellenfilter"]:
            return False
        if s.get("braucht_mangel") and fahrzeug.zustandsstufe_gesamt() < 3:
            return False
        if fahrzeug.zustandsstufe_gesamt() >= 5:
            return False
        return True

    def _kaufe(self, tag: Tag) -> None:
        freie_plaetze = self.plaetze - len(self.bestand)
        if freie_plaetze <= 0:
            return
        s = self.strategie
        werkstatt = "eigene_werkstatt" if self.buehnen >= 1 else "fremd_frei"
        gekauft = 0
        for fahrzeug in self._angebote(tag):
            if gekauft >= freie_plaetze:
                break
            roh = marktwert(fahrzeug, tag, self.markt, self.seed, self.modell, self.kanon)
            if not self._passt(fahrzeug, roh["marktwert_eur"]):
                continue
            # Bestandsdeckel je Segment (Exploitschutz)
            gleiche = sum(1 for p in self.bestand if p.fahrzeug.segment == fahrzeug.segment)
            if gleiche > self.modell["exploitschutz"]["bestandsdeckel_gleiche_segment_region"] \
                    * self.plaetze:
                continue
            grenze = max_einkaufspreis(fahrzeug, tag, s["zielrohertrag"], s["aufbereitung"],
                                       None, werkstatt, s["reparieren"], self.markt, self.seed,
                                       self.modell, self.kanon, s["pruefstufe"],
                                       self.flaechenfaktor(), "aufbereiter" in self.mitarbeiter)
            preis = self._einkaufspreis(fahrzeug, roh["marktwert_eur"], tag)
            # Der Haendler kennt den Marktwert nicht genau. Er entscheidet mit seiner
            # Schaetzung, bezahlt aber den echten Preis und verkauft zum echten Wert.
            fehler = self._schaetzfehler(fahrzeug)
            schwelle = (grenze["max_einkaufspreis_eur"] + fehler * roh["marktwert_eur"]) \
                * (1.0 - s["sicherheitsabstand"])
            if preis > schwelle or preis <= 0:
                continue
            if self._schon_weg(fahrzeug, preis, schwelle, roh["marktwert_eur"]):
                continue
            # Liquiditaetsreserve: ein disziplinierter Haendler kauft nicht bis zum letzten
            # Euro der Kreditlinie. Ohne diese Reserve stand der Hof immer voll und die Linie
            # immer am Anschlag - jede Kostenspitze fuehrte zur Zahlungsunfaehigkeit
            # (Fehler im ersten Entwurf). Die Reserve ist der Risikohebel der Strategien.
            verfuegbar = self.liquiditaet + (self.kreditlinie() - self.kredit) - self._reserve()
            gesamtaufwand = preis + grenze["reparatur_eur"] + grenze["aufbereitung_eur"] \
                + grenze["nebenkosten_eur"]
            if gesamtaufwand > verfuegbar:
                continue
            self._buche_kauf(fahrzeug, preis, grenze, tag, werkstatt)
            gekauft += 1

    def _schon_weg(self, fahrzeug: Fahrzeug, preis: float, schwelle: float,
                   marktwert_eur: float) -> bool:
        """Hat ein Mitbewerber das Angebot zuerst gehabt?

        Je weiter ein Angebot unter dem eigenen Grenzpreis liegt, desto wahrscheinlicher war
        ein anderer Haendler schneller. Ohne diesen Griff der Konkurrenz kauft ein
        disziplinierter Spieler nur noch das beste Zehntel des Marktes.
        """
        cfg = self.modell["wettbewerb"]
        if marktwert_eur <= 0:
            return False
        vorteil = max(0.0, (schwelle - preis) / marktwert_eur)
        p_weg = min(cfg["abgriff_deckel"],
                    cfg["abgriff_je_prozentpunkt_unter_grenze"] * vorteil * 100.0)
        p_weg *= max(0.0, 1.0 - cfg["vorsprung_je_rang"] * (self.stufe["stufe"] - 1))
        return _gleichverteilt(self.seed, "wettbewerb", self.angebotsnummer) < p_weg

    def _reserve(self) -> float:
        """Liquiditaet, die der Betrieb nicht in Fahrzeuge steckt, in Marktmonaten Fixkosten.

        Mit leerem Hof gilt keine Reserve: ohne Fahrzeug gibt es keinen Umsatz, und die Reserve
        wird ohnehin von den Fixkosten aufgezehrt. Bis zur Stufen-Neuauslegung (2026-11-28)
        hielt der Haendler sein Geld mit leerem Hof zurueck und ging so in einer von zwoelf
        Startvarianten des Hinterhofs pleite, ohne ein einziges Fahrzeug im Bestand.
        """
        if not self.bestand and self.modell["finanzierung"].get("reserve_entfaellt_bei_leerem_hof", False):
            return 0.0
        return (self.fixkosten_je_markttag() * self.modell["zeit"]["markttage_je_marktmonat"]
                * self.strategie["reserve_marktmonate"])

    def _schaetzfehler(self, fahrzeug: Fahrzeug) -> float:
        """Schaetzfehler auf den Marktwert, abhaengig von der gewaehlten Pruefstufe.

        Dreieckverteilt um 0: der typische Fehler ist klein, der belegte Hoechstwert
        (25 Prozent ohne Pruefung, R2 Abschnitt 20.2) wird nur selten erreicht. Die
        Pruefstufe ist damit der wichtigste Meisterschaftshebel im Einkauf.
        """
        spanne = self.modell["einkauf"]["schaetzfehler_ohne_pruefung"][self.strategie["pruefstufe"]]
        u = _gleichverteilt(self.seed, "schaetzfehler", self.angebotsnummer)
        return _dreieck(u, -spanne, 0.0, spanne)

    def _buche_kauf(self, fahrzeug: Fahrzeug, preis: float, grenze: dict, tag: Tag,
                    werkstatt: str) -> None:
        nach: Fahrzeug = grenze["fahrzeug_nach_arbeit"]
        nach = copy.deepcopy(nach)
        nach.fotos = self.strategie["fotos"]
        nach.kanaele = list(self.strategie["kanaele"])
        nach.historie_offengelegt = self.strategie["offenlegen"]
        nach.beschreibung_vollstaendig = self.strategie["offenlegen"]
        # Wer beim Einkauf ein Gutachten bezahlt, hat es beim Verkauf in der Hand. Bis zur
        # Stufen-Neuauslegung (2026-11-28) fehlte diese Zeile: die Strategie Qualitaetsfokus
        # zahlte 299 EUR je Fahrzeug und bekam den Vertrauensbonus nie.
        nach.gutachten_vorhanden = (self.strategie["pruefstufe"] == "gutachten"
                                    or fahrzeug.gutachten_vorhanden)
        nach.einkaufspreis_eur = preis
        nebenkosten = grenze["nebenkosten_eur"]
        if not fahrzeug.hu_gueltig:
            nach.hu_gueltig = True
            nach.hu_markttage_seit = 0
        arbeitstage = int(math.ceil(grenze["standtage_erwartet"]
                                    - self.modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"]))
        posten = Posten(fahrzeug=nach, einkauf_eur=preis, gekauft_am=tag.markttag,
                        reparatur_eur=grenze["reparatur_eur"],
                        aufbereitung_eur=grenze["aufbereitung_eur"],
                        nebenkosten_eur=nebenkosten,
                        bereit_ab=tag.markttag + max(0, arbeitstage),
                        marktwert_bei_einkauf_eur=grenze["marktwert_nach_arbeit_eur"])
        self.bestand.append(posten)
        self.liquiditaet -= preis + grenze["reparatur_eur"] + grenze["aufbereitung_eur"] + nebenkosten
        self.einkaufsvolumen += preis
        self.reparatur_gesamt += grenze["reparatur_eur"]
        self.aufbereitung_gesamt += grenze["aufbereitung_eur"]
        self.nebenkosten_gesamt += nebenkosten
        # Reparatur, Aufbereitung und Nebenkosten mindern das Jahres- UND das Quartalsergebnis.
        # Im ersten Entwurf fehlte die Quartalszeile: die Ertragsteuer wurde dann auf einen
        # Gewinn erhoben, den es nicht gab (beim Spezialisten 113.638 statt 24.770 EUR je
        # Marktjahr). Die Umsatzsteuer der Differenzbesteuerung bleibt davon unberuehrt -
        # dort mindern Reparaturen die Bemessungsgrundlage wirklich nicht (Paragraf 25a UStG).
        aufwand = grenze["reparatur_eur"] + grenze["aufbereitung_eur"] + nebenkosten
        self._ergebnis_jahr -= aufwand
        self._ergebnis_quartal -= aufwand
        posten.satz = self._satz(posten, tag)
        self._tagesburn += posten.satz
        self.markt.melde_kauf(nach.segment, tag.markttag)

    # -- Inserat und Verkauf ---------------------------------------------
    def _inseriere(self, posten: Posten, tag: Tag) -> None:
        vorschlag = inseratspreis_vorschlag(posten.fahrzeug, tag, None, markt=self.markt,
                                            seed=self.seed, modell=self.modell, kanon=self.kanon)
        posten.inseratspreis_eur = vorschlag["inseratsniveau_eur"] * (1.0 + self.strategie["preisaufschlag"])
        self._plane_verkauf(posten, tag)

    def _plane_verkauf(self, posten: Posten, tag: Tag) -> None:
        p = verkaufswahrscheinlichkeit(posten.fahrzeug, posten.inseratspreis_eur, tag, self.markt,
                                       self.seed, self.modell, self.kanon, self.reputation)["p"]
        p *= self._verkaeuferfaktor()
        u = _gleichverteilt(self.seed, "verkauf", posten.gekauft_am, posten.senkungen,
                            int(posten.inseratspreis_eur))
        u = min(0.999999, max(1e-6, u))
        schritte = max(1, int(math.ceil(math.log(1.0 - u) / math.log(1.0 - min(0.5, p)))))
        posten.verkaufstag = tag.markttag + schritte

    def _verkaeuferfaktor(self) -> float:
        """Wie viel schneller verkauft wird, weil eigene Verkaeufer Anfragen und Gespraeche fuehren."""
        cfg = self.modell["fixkosten"]["loehne_eur_je_marktmonat"]
        hebel = cfg.get("verkaeufer_hebt_verkaufswahrscheinlichkeit", 0.0)
        return 1.0 + min(cfg.get("verkaeufer_hebel_deckel", 0.0), hebel * self.verkaeufer)

    def _provision(self, spanne_eur: float, umsatzsteuer_eur: float) -> float:
        """Provision der Verkaeufer je Verkauf (fixkosten.loehne_eur_je_marktmonat)."""
        if not self.verkaeufer:
            return 0.0
        cfg = self.modell["fixkosten"]["loehne_eur_je_marktmonat"]
        return max(cfg["verkaeufer_provision_min_eur"],
                   cfg["verkaeufer_provision_anteil_rohertrag"] * max(0.0, spanne_eur - umsatzsteuer_eur)) \
            * (1.0 + cfg["arbeitgeberaufschlag"])

    def _senke_preis(self, posten: Posten, tag: Tag) -> None:
        posten.senkungen += 1
        posten.inseratspreis_eur *= (1.0 - self.strategie["senkung_je_schwelle"])
        self._plane_verkauf(posten, tag)

    def _verkaufe(self, posten: Posten, tag: Tag) -> None:
        standtage = tag.markttag - posten.bereit_ab
        u = _gleichverteilt(self.seed, "nachlass", posten.gekauft_am, tag.markttag)
        kundentyp = list(self.kanon["kundentypen"])[_samen(self.seed, "kunde", tag.markttag,
                                                           posten.gekauft_am) % len(self.kanon["kundentypen"])]
        nachlass = verhandlungsnachlass(u, standtage, kundentyp, self.modell)
        vk = posten.inseratspreis_eur * (1.0 - nachlass)
        zb = zahlungsbereitschaft(kundentyp, posten.fahrzeug, tag, None, 0.6, False, self.markt,
                                  self.seed, self.modell, self.kanon)["zahlungsbereitschaft_eur"]
        vk = min(vk, max(zb, posten.inseratspreis_eur * 0.8))
        self._buche_verkauf(posten, vk, tag, standtage, kundentyp)

    def _buche_verkauf(self, posten: Posten, vk: float, tag: Tag, standtage: int,
                       kundentyp: str, grosshandel: bool = False) -> None:
        steuer = differenzbesteuerung(posten.einkauf_eur, vk, self.modell)
        gewaehr = 0.0 if grosshandel else gewaehrleistungsrisiko(
            posten.fahrzeug, vk, self.strategie["offenlegen"], self.modell)["ruecklage_eur"]
        spanne = vk - posten.einkauf_eur
        provision = 0.0 if grosshandel else self._provision(spanne, steuer["umsatzsteuer_eur"])
        rohertrag = (spanne - steuer["umsatzsteuer_eur"] - posten.aufbereitung_eur
                     - posten.reparatur_eur - posten.nebenkosten_eur - gewaehr - provision)
        db = rohertrag - posten.standkosten_eur
        zusatz = 0.0
        if not grosshandel:
            zusatz = self._zusatzgeschaeft(posten, vk, tag)
        self.liquiditaet += vk - steuer["umsatzsteuer_eur"] - gewaehr + zusatz - provision
        self.provision_gesamt += provision
        self.umsatz += vk
        self.handelsspanne += spanne
        self.umsatzsteuer += steuer["umsatzsteuer_eur"]
        self.rohertrag += rohertrag
        self.deckungsbeitrag += db
        self.gewaehrleistung_gesamt += gewaehr
        self.zusatz_db_gesamt += zusatz
        self._ergebnis_jahr += spanne - steuer["umsatzsteuer_eur"] - gewaehr + zusatz - provision
        self._ergebnis_quartal += spanne - steuer["umsatzsteuer_eur"] - gewaehr + zusatz - provision
        if grosshandel:
            self.abgaben_grosshandel += 1
            self.grosshandelsverluste += max(0.0, -db)
        self.verkaeufe.append({
            "segment": posten.fahrzeug.segment, "antrieb": posten.fahrzeug.antrieb,
            "einkauf_eur": posten.einkauf_eur, "verkauf_eur": vk, "standtage": standtage,
            "handelsspanne_eur": spanne, "umsatzsteuer_eur": steuer["umsatzsteuer_eur"],
            "aufbereitung_eur": posten.aufbereitung_eur, "reparatur_eur": posten.reparatur_eur,
            "nebenkosten_eur": posten.nebenkosten_eur, "gewaehrleistung_eur": gewaehr,
            "standkosten_eur": posten.standkosten_eur, "rohertrag_eur": rohertrag,
            "deckungsbeitrag_eur": db, "zusatz_eur": zusatz, "grosshandel": grosshandel,
            "kundentyp": kundentyp, "markttag": tag.markttag,
            "marktwert_eur": posten.marktwert_bei_einkauf_eur,
        })
        self.markt.melde_verkauf(posten.fahrzeug.segment, posten.fahrzeug.region, tag.markttag)
        self._tagesburn -= posten.satz
        self.bestand.remove(posten)

    def _zusatzgeschaeft(self, posten: Posten, vk: float, tag: Tag) -> float:
        cfg = self.modell["gewaehrleistung"]["garantieprodukt"]
        db = 0.0
        u = _gleichverteilt(self.seed, "garantie", posten.gekauft_am, tag.markttag)
        if u < cfg["abschlussquote"]:
            erloes = cfg["erloes_eur"][0] + (cfg["erloes_eur"][1] - cfg["erloes_eur"][0]) \
                * min(1.0, vk / 30000.0)
            db += erloes * (1.0 - cfg["eigener_aufwand_anteil"])
        fcfg = self.modell["finanzierung"]
        u2 = _gleichverteilt(self.seed, "finanzierung", posten.gekauft_am, tag.markttag)
        if u2 < fcfg["vermittlungsquote"]:
            db += fcfg["vermittlungsprovision_eur"][0] + \
                (fcfg["vermittlungsprovision_eur"][1] - fcfg["vermittlungsprovision_eur"][0]) \
                * min(1.0, vk / 40000.0)
        return db

    def _grosshandel(self, posten: Posten, tag: Tag) -> None:
        cfg = self.modell["grosshandel"]
        gebot = posten.marktwert_bei_einkauf_eur * cfg["gebot_anteil_am_marktwert"] - cfg["abzug_fix_eur"]
        self._buche_verkauf(posten, max(0.0, gebot), tag, tag.markttag - posten.bereit_ab,
                            "haendlerkollege", grosshandel=True)

    # -- Lauf -------------------------------------------------------------
    def laufe(self) -> dict:
        fix_je_tag = self.fixkosten_je_markttag()
        service_je_tag = self.service_je_markttag()
        schwellen = self.modell["verkaufswahrscheinlichkeit"]["standtagsschwellen_markttage"]
        faktor = self.modell["zeit"]["marktzeit_faktor"]
        je_marktmonat = self.modell["zeit"]["markttage_je_marktmonat"]
        for markttag in range(0, self.markttage_gesamt):
            tag = tag_aus_markttag(markttag, self.modell)
            # laufende Kosten und Service
            self.liquiditaet -= self._tagesburn + fix_je_tag
            self.standkosten_gesamt += self._tagesburn
            self.fixkosten_gesamt += fix_je_tag
            self._ergebnis_jahr -= self._tagesburn + fix_je_tag
            self._ergebnis_quartal -= self._tagesburn + fix_je_tag
            self.liquiditaet += service_je_tag
            self.service_db_gesamt += service_je_tag
            self.umsatz_service += service_je_tag / self.modell["servicegeschaeft"][
                "deckungsbeitrag_anteil_am_werkstattumsatz"]
            self._ergebnis_jahr += service_je_tag
            self._ergebnis_quartal += service_je_tag
            for posten in self.bestand:
                posten.standkosten_eur += posten.satz
            # Zinsen und Inseratsgebuehren je Marktmonat
            if markttag % je_marktmonat == 0 and markttag > 0:
                self._monatliches(tag, je_marktmonat)
            # Einkauf einmal je Marktwoche
            if markttag % 7 == 0:
                self._kaufe(tag)
            # Inserate, Schwellen, Verkaeufe
            for posten in list(self.bestand):
                if posten.inseratspreis_eur == 0.0 and markttag >= posten.bereit_ab:
                    self._inseriere(posten, tag)
                    continue
                if posten.inseratspreis_eur == 0.0:
                    continue
                standtage = markttag - posten.bereit_ab
                if standtage >= self.strategie["grosshandel_ab"]:
                    self._grosshandel(posten, tag)
                    continue
                if posten.senkungen < len(schwellen) and standtage >= schwellen[posten.senkungen]:
                    self._senke_preis(posten, tag)
                if markttag >= posten.verkaufstag:
                    self._verkaufe(posten, tag)
            # Liquiditaet: Kreditlinie ziehen, wenn das Konto leer ist ...
            schwelle = fix_je_tag * je_marktmonat * \
                self.modell["finanzierung"]["liquiditaetswarnschwelle_marktmonate"]
            if self.liquiditaet < 0:
                moeglich = min(self.kreditlinie() - self.kredit, -self.liquiditaet + schwelle)
                if moeglich > 0:
                    self.kredit += moeglich
                    self.liquiditaet += moeglich
            # ... und sie zurueckzahlen, sobald Geld ueber der Warnschwelle liegt. Ohne
            # diese Zeile waechst der Kredit nur, das Konto traegt gleichzeitig Guthaben,
            # und der Betrieb stirbt an Zinsen, die er nie haette zahlen muessen
            # (Fehler im ersten Entwurf: alle vier Saaten gingen in die Zahlungsunfaehigkeit).
            elif self.kredit > 0 and self.liquiditaet > schwelle:
                rueckzahlung = min(self.kredit, self.liquiditaet - schwelle)
                self.kredit -= rueckzahlung
                self.liquiditaet -= rueckzahlung
            # Notverkauf: Konto leer und Kreditlinie ausgeschoepft - dann geht das am laengsten
            # stehende inserierte Fahrzeug an den Grosshandel, bis das Konto wieder im Plus ist.
            # Das kostet Marge, rettet aber den Betrieb, solange Bestand da ist. Bis zur
            # Stufen-Neuauslegung (2026-11-28) fehlte diese Regel (K1 Abschnitt 22, offener Punkt):
            # der Hinterhof ging in zwei von sechs Saaten im ersten Jahr pleite, mit vollem Hof.
            if self.liquiditaet < 0 and self.modell["finanzierung"].get("notverkauf_an_grosshandel", False):
                while self.liquiditaet < 0:
                    inseriert = [p for p in self.bestand if p.inseratspreis_eur > 0.0]
                    if not inseriert:
                        break
                    aeltester = max(inseriert, key=lambda p: markttag - p.bereit_ab)
                    self._grosshandel(aeltester, tag)
                    self.notverkaeufe += 1
            if self.liquiditaet < schwelle:
                self.liquiditaetswarnungen += 1
            if self.liquiditaet < self.modell["finanzierung"]["zahlungsunfaehig_wenn_liquiditaet_unter"]:
                self.zahlungsunfaehig_am = markttag
                break
            self.eigenkapital = self.liquiditaet + sum(
                p.einkauf_eur + p.reparatur_eur + p.aufbereitung_eur for p in self.bestand) - self.kredit
            if markttag % (faktor * 7) == 0:
                self.kapitalkurve.append((markttag, self.eigenkapital, self.liquiditaet))
            if markttag > 0 and markttag % self.modell["zeit"]["markttage_je_jahr"] == 0:
                self.jahresergebnis.append(self._ergebnis_jahr)
                self._ergebnis_jahr = 0.0
        self.jahresergebnis.append(self._ergebnis_jahr)
        return self.bericht()

    def _monatliches(self, tag: Tag, je_marktmonat: int) -> None:
        fcfg = self.modell["finanzierung"]
        # Die Kreditlinie schrumpft, wenn Bestand verkauft und Eigenkapital kleiner wird.
        # Der Kredit kann sie dann ueberschreiten. Die Auslastung wird gedeckelt, sonst
        # waechst der Zinssatz ins Unendliche (Fehler im ersten Entwurf: 98 Mio. EUR Zinsen).
        auslastung = min(fcfg["auslastung_deckel"], self.kredit / max(1.0, self.kreditlinie()))
        zins = min(fcfg["zinssatz_deckel_jahr"],
                   fcfg["betriebsmittelkredit_zins_jahr"]
                   + fcfg["zinsaufschlag_je_10prozent_auslastung"] * (auslastung * 10))
        monatszins = self.kredit * zins / 12.0
        self.liquiditaet -= monatszins
        self.zinsen_gesamt += monatszins
        self._ergebnis_jahr -= monatszins
        self._ergebnis_quartal -= monatszins
        gebuehren = 0.0
        for posten in self.bestand:
            if posten.inseratspreis_eur > 0:
                for kanal in posten.fahrzeug.kanaele:
                    gebuehren += self.modell["nebenkosten"]["inseratsgebuehr_eur_je_marktmonat"].get(kanal, 0)
        self.liquiditaet -= gebuehren
        self.nebenkosten_gesamt += gebuehren
        self._ergebnis_jahr -= gebuehren
        self._ergebnis_quartal -= gebuehren
        # Ertragsteuer je Marktquartal, vereinfacht. Verluste werden vorgetragen: ohne
        # Verlustvortrag zahlt der Betrieb in guten Quartalen Steuer und bekommt in
        # schlechten nichts zurueck, was den Satz von 30 Prozent auf ueber 80 Prozent
        # treibt (Fehler im ersten Entwurf).
        if (tag.markttag // je_marktmonat) % 3 == 0:
            if self._ergebnis_quartal > 0:
                steuer = self._ergebnis_quartal \
                    * self.modell["steuern"]["ertragsteuer_satz_vereinfacht"]
                self.liquiditaet -= steuer
                self.ertragsteuer_gesamt += steuer
                self._ergebnis_jahr -= steuer
                self._ergebnis_quartal = 0.0
            # negatives Quartalsergebnis bleibt stehen und mindert das naechste

    def bericht(self) -> dict:
        echte = [v for v in self.verkaeufe if not v["grosshandel"]]
        standtage = [v["standtage"] for v in self.verkaeufe]
        ergebnis = (self.handelsspanne - self.umsatzsteuer - self.aufbereitung_gesamt - self.provision_gesamt
                    - self.reparatur_gesamt - self.nebenkosten_gesamt - self.gewaehrleistung_gesamt
                    - self.standkosten_gesamt - self.fixkosten_gesamt - self.zinsen_gesamt
                    - self.ertragsteuer_gesamt + self.service_db_gesamt + self.zusatz_db_gesamt)
        spieltage = self.markttage_gesamt / self.modell["zeit"]["marktzeit_faktor"]
        gesamt_db = self.deckungsbeitrag + self.service_db_gesamt + self.zusatz_db_gesamt
        return {
            "strategie": self.strategie_name,
            "stufe": self.stufe["id"],
            "seed": self.seed,
            "geschaefte": len(self.verkaeufe),
            "verkaeufe_regulaer": len(echte),
            "abgaben_grosshandel": self.abgaben_grosshandel,
            "umsatz_eur": self.umsatz,
            "einkaufsvolumen_eur": self.einkaufsvolumen,
            "handelsspanne_eur": self.handelsspanne,
            "handelsspanne_prozent": self.handelsspanne / self.umsatz if self.umsatz else 0.0,
            "rohertrag_eur": self.rohertrag,
            "rohertrag_prozent": self.rohertrag / self.umsatz if self.umsatz else 0.0,
            "rohertrag_je_fahrzeug_eur": self.rohertrag / len(self.verkaeufe) if self.verkaeufe else 0.0,
            "deckungsbeitrag_eur": self.deckungsbeitrag,
            "deckungsbeitrag_prozent": self.deckungsbeitrag / self.umsatz if self.umsatz else 0.0,
            "standkosten_eur": self.standkosten_gesamt,
            "standkosten_je_verkauf_eur": self.standkosten_gesamt / len(self.verkaeufe) if self.verkaeufe else 0.0,
            "fixkosten_eur": self.fixkosten_gesamt,
            "service_db_eur": self.service_db_gesamt,
            "zusatz_db_eur": self.zusatz_db_gesamt,
            "serviceanteil_am_db": (self.service_db_gesamt + self.zusatz_db_gesamt) / gesamt_db
                                   if gesamt_db > 0 else 0.0,
            "zinsen_eur": self.zinsen_gesamt,
            "ertragsteuer_eur": self.ertragsteuer_gesamt,
            "ergebnis_eur": ergebnis,
            "umsatz_service_eur": self.umsatz_service,
            "gesamtumsatz_eur": self.umsatz + self.umsatz_service,
            "umsatzrendite": (ergebnis / (self.umsatz + self.umsatz_service)
                              if self.umsatz + self.umsatz_service else 0.0),
            "umsatzrendite_fahrzeuggeschaeft": (ergebnis - self.service_db_gesamt - self.zusatz_db_gesamt)
                                               / self.umsatz if self.umsatz else 0.0,
            "mittlere_standtage": statistics.fmean(standtage) if standtage else 0.0,
            "median_standtage": statistics.median(standtage) if standtage else 0.0,
            "standtage_p90": (sorted(standtage)[int(0.9 * (len(standtage) - 1))] if standtage else 0.0),
            "anteil_ueber_90_markttage": (sum(1 for t in standtage if t > 90) / len(standtage)
                                          if standtage else 0.0),
            "lagerumschlag_je_marktjahr": (len(self.verkaeufe) / max(1, self.plaetze)
                                           / (self.markttage_gesamt / 336.0)) if self.verkaeufe else 0.0,
            "belegung": (sum(v["standtage"] for v in self.verkaeufe)
                         / (self.plaetze * self.markttage_gesamt)
                         if self.verkaeufe else 0.0),
            "plaetze": self.plaetze,
            "eigenkapital_start_eur": (float(self.stufe["eigenkapital_start_eur"])
                                       / self.standorte),
            "standorte": self.standorte,
            "region": self.region,
            "eigenkapital_ende_eur": self.eigenkapital,
            "eigenkapital_faktor": self.eigenkapital
            / max(1.0, float(self.stufe["eigenkapital_start_eur"]) / self.standorte),
            "jahresergebnis_eur": list(self.jahresergebnis),
            # Anlauf gegen Beharrungszustand: der Vergleich des letzten mit dem ERSTEN Jahr
            # misst vor allem, wie lange der Hof zum Fuellen braucht. Fuer die Frage nach
            # unbegrenztem Wachstum zaehlt der Vergleich der beiden LETZTEN Jahre.
            "wachstumsverhaeltnis": (self.jahresergebnis[-1] / self.jahresergebnis[-2]
                                     if len(self.jahresergebnis) > 1
                                     and self.jahresergebnis[-2] > 0 else 0.0),
            "anlaufverhaeltnis": (self.jahresergebnis[-1] / self.jahresergebnis[0]
                                  if len(self.jahresergebnis) > 1
                                  and self.jahresergebnis[0] > 0 else 0.0),
            "tagesgewinn_eur": ergebnis / max(1.0, spieltage),
            "wochengewinn_eur": ergebnis / max(1.0, spieltage / 7.0),
            "verkaeufe_je_spielwoche": len(self.verkaeufe) / max(1.0, spieltage / 7.0),
            "zahlungsunfaehig_am": self.zahlungsunfaehig_am,
            "liquiditaetswarnungen": self.liquiditaetswarnungen,
            "notverkaeufe": self.notverkaeufe,
            "saettigungsmeldungen": self.markt.saettigungsmeldungen,
            "kapitalkurve": self.kapitalkurve,
        }


# --------------------------------------------------------------------------- Auswertung

def simuliere_strategie(strategie: str, seeds: list[str], jahre: int = 3,
                        stufe: str = "fachhaendler", modell: dict | None = None,
                        kanon: dict | None = None, regionen: list[str] | None = None) -> dict:
    """Eine Strategie ueber mehrere Seeds simulieren und die Ergebnisse zusammenfassen.

    Ab Stufe 5 hat ein Betrieb mehrere Standorte. Jeder Standort wird einzeln gerechnet,
    mit der Nachfrage, den Flaechenkosten und dem Nachfrageschwerpunkt seiner Region; die
    Geldbetraege werden addiert. Das Eigenkapital der Stufe teilt sich auf die Standorte auf.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    daten = next(x for x in modell["fortschritt_referenz"]["stufen"] if x["id"] == stufe)
    orte = regionen or daten.get("regionen") or ["walbek"]
    berichte = [_fasse_standorte(s, strategie, stufe, jahre, orte, modell, kanon)
                for s in seeds]
    def mittel(schluessel: str) -> float:
        werte = [b[schluessel] for b in berichte if isinstance(b[schluessel], (int, float))]
        return statistics.fmean(werte) if werte else 0.0
    zusammen = {
        "strategie": strategie,
        "beschreibung": STRATEGIEN[strategie]["beschreibung"],
        "stufe": stufe,
        "seeds": len(seeds),
        "geschaefte": sum(b["geschaefte"] for b in berichte),
        "standorte": berichte[0].get("standorte", 1) if berichte else 1,
        "regionen": orte,
    }
    for schluessel in ("umsatz_eur", "handelsspanne_prozent", "rohertrag_prozent",
                       "rohertrag_je_fahrzeug_eur", "deckungsbeitrag_prozent",
                       "standkosten_je_verkauf_eur", "umsatzrendite",
                       "umsatzrendite_fahrzeuggeschaeft", "serviceanteil_am_db",
                       "mittlere_standtage", "median_standtage", "standtage_p90",
                       "anteil_ueber_90_markttage", "lagerumschlag_je_marktjahr", "belegung",
                       "eigenkapital_ende_eur", "eigenkapital_faktor", "wachstumsverhaeltnis",
                       "tagesgewinn_eur", "wochengewinn_eur", "verkaeufe_je_spielwoche",
                       "anlaufverhaeltnis",
                       "abgaben_grosshandel", "liquiditaetswarnungen"):
        zusammen[schluessel] = mittel(schluessel)
    zusammen["pleiten"] = sum(1 for b in berichte if b["zahlungsunfaehig_am"] is not None)
    zusammen["jahresergebnis_eur"] = [statistics.fmean(x) for x in zip(*[b["jahresergebnis_eur"]
                                                                        for b in berichte])] \
        if berichte and berichte[0]["jahresergebnis_eur"] else []
    zusammen["_berichte"] = berichte
    return zusammen


def _fasse_standorte(seed: str, strategie: str, stufe: str, jahre: int, orte: list[str],
                     modell: dict, kanon: dict) -> dict:
    """Mehrere Standorte eines Betriebs zu einem Bericht addieren.

    Geldbetraege werden addiert, Verhaeltniszahlen aus den Summen neu gebildet und
    Standzeiten nach der Zahl der Geschaefte gewichtet.
    """
    teile = [Betrieb(f"{seed}|{ort}", strategie, stufe, jahre, ort, modell, kanon,
                     standorte=len(orte)).laufe() for ort in orte]
    if len(teile) == 1:
        return teile[0]
    gesamt = dict(teile[0])
    for schluessel in ("geschaefte", "verkaeufe_regulaer", "abgaben_grosshandel", "umsatz_eur",
                       "einkaufsvolumen_eur", "handelsspanne_eur", "rohertrag_eur",
                       "deckungsbeitrag_eur", "standkosten_eur", "fixkosten_eur",
                       "service_db_eur", "zusatz_db_eur", "zinsen_eur", "ertragsteuer_eur",
                       "ergebnis_eur", "eigenkapital_start_eur", "eigenkapital_ende_eur",
                       "liquiditaetswarnungen", "saettigungsmeldungen",
                       "umsatz_service_eur", "gesamtumsatz_eur"):
        gesamt[schluessel] = sum(t[schluessel] for t in teile)
    gewichte = [t["geschaefte"] for t in teile]
    gewicht_summe = sum(gewichte) or 1
    for schluessel in ("mittlere_standtage", "median_standtage", "standtage_p90",
                       "anteil_ueber_90_markttage", "lagerumschlag_je_marktjahr", "belegung",
                       "rohertrag_je_fahrzeug_eur", "standkosten_je_verkauf_eur"):
        gesamt[schluessel] = sum(t[schluessel] * g for t, g in zip(teile, gewichte)) / gewicht_summe
    u = gesamt["umsatz_eur"] or 1.0
    gesamt["handelsspanne_prozent"] = gesamt["handelsspanne_eur"] / u
    gesamt["rohertrag_prozent"] = gesamt["rohertrag_eur"] / u
    gesamt["deckungsbeitrag_prozent"] = gesamt["deckungsbeitrag_eur"] / u
    gesamt["umsatzrendite"] = gesamt["ergebnis_eur"] / (gesamt["gesamtumsatz_eur"] or 1.0)
    gesamt["umsatzrendite_fahrzeuggeschaeft"] = (gesamt["ergebnis_eur"] - gesamt["service_db_eur"]
                                                 - gesamt["zusatz_db_eur"]) / u
    db = gesamt["deckungsbeitrag_eur"] + gesamt["service_db_eur"] + gesamt["zusatz_db_eur"]
    gesamt["serviceanteil_am_db"] = ((gesamt["service_db_eur"] + gesamt["zusatz_db_eur"]) / db
                                     if db > 0 else 0.0)
    gesamt["eigenkapital_faktor"] = (gesamt["eigenkapital_ende_eur"]
                                     / max(1.0, gesamt["eigenkapital_start_eur"]))
    gesamt["jahresergebnis_eur"] = [sum(x) for x in zip(*[t["jahresergebnis_eur"] for t in teile])]
    je = gesamt["jahresergebnis_eur"]
    gesamt["wachstumsverhaeltnis"] = je[-1] / je[-2] if len(je) > 1 and je[-2] > 0 else 0.0
    gesamt["anlaufverhaeltnis"] = je[-1] / je[0] if len(je) > 1 and je[0] > 0 else 0.0
    spieltage = jahre * modell["zeit"]["spieltage_je_jahr"]
    gesamt["tagesgewinn_eur"] = gesamt["ergebnis_eur"] / max(1.0, spieltage)
    gesamt["wochengewinn_eur"] = gesamt["ergebnis_eur"] / max(1.0, spieltage / 7.0)
    gesamt["verkaeufe_je_spielwoche"] = gesamt["geschaefte"] / max(1.0, spieltage / 7.0)
    gesamt["zahlungsunfaehig_am"] = next((t["zahlungsunfaehig_am"] for t in teile
                                          if t["zahlungsunfaehig_am"] is not None), None)
    gesamt["standorte"] = len(teile)
    gesamt["region"] = "+".join(orte)
    return gesamt


def simuliere_stufen(seeds: list[str], jahre: int = 3, strategie: str = "lehrbuch",
                     modell: dict | None = None, kanon: dict | None = None) -> list[dict]:
    """Alle sieben Fortschrittsstufen mit der Lehrbuchstrategie durchrechnen."""
    modell = modell or lade_modell()
    ergebnisse = []
    for stufe in modell["fortschritt_referenz"]["stufen"]:
        z = simuliere_strategie(strategie, seeds, jahre, stufe["id"], modell, kanon)
        z["stufe_nummer"] = stufe["stufe"]
        z["stellplaetze"] = stufe["stellplaetze"]
        z["eigenkapital_start_eur"] = stufe["eigenkapital_start_eur"]
        ergebnisse.append(z)
    return ergebnisse


# --------------------------------------------------------------------------- Beispiele

REFERENZINSERAT = dict(fotos=12, kanaele=["hof", "onlineboerse"], historie_offengelegt=True,
                       beschreibung_vollstaendig=True)


def beispiel_fahrzeuge(kanon: dict | None = None) -> list[tuple[str, Fahrzeug, Tag, dict]]:
    """Die durchgerechneten Beispiele des Kapitels K1.

    Alle Beispielfahrzeuge tragen das Referenzinserat (Hof plus Onlineboerse, 12 Fotos,
    Historie offengelegt, Beschreibung vollstaendig). Ohne diese Angabe messen die Beispiele
    die Inseratsqualitaet mit: ein Fahrzeug ohne Fotos, nur auf dem Hof und ohne Offenlegung
    muss rund 18 Prozent unter dem Inseratsniveau ausgezeichnet werden, um ueberhaupt die
    Zielstandzeit zu erreichen.
    """
    t_okt = tag_aus_spieltag(1)                     # Oktober, Jahr 1
    t_mai = tag_aus_spieltag(1 + 7 * 28)            # Mai, Jahr 1
    t_nov = tag_aus_spieltag(1 + 1 * 28)            # November, Jahr 1
    beispiele: list[tuple[str, Fahrzeug, Tag, dict]] = []

    beispiele.append((
        "B1 Lehrbuchfall: Kompaktklasse, 8 Jahre, Zustand gut",
        Fahrzeug(**REFERENZINSERAT, segment="kompaktklasse", marke="vorlander", antrieb="benzin", alter_jahre=8.0,
                 km=112000, region="walbek", ausstattung=["basis", "komfort"], scheckheft=True,
                 hu_gueltig=True, hu_markttage_seit=40),
        t_okt, {"aufbereitung": "standard", "reparieren": True}))

    f2 = Fahrzeug(**REFERENZINSERAT, segment="kleinwagen", marke="kaldra", antrieb="benzin", alter_jahre=13.0,
                  km=168000, region="walbek", hu_gueltig=False,
                  zustand=dict(STANDARDZUSTAND) | {"lack": 4, "innenraum": 4, "bremsen": 3})
    beispiele.append(("B2 Billigfahrzeug: Kleinwagen, 13 Jahre, Lack und Innenraum schlecht",
                      f2, t_okt, {"aufbereitung": "basis", "reparieren": True}))

    f3 = Fahrzeug(**REFERENZINSERAT, segment="kompaktklasse", marke="vorlander", antrieb="benzin", alter_jahre=9.0,
                  km=126000, region="walbek", zustand=dict(STANDARDZUSTAND) | {"motor": 4})
    beispiele.append(("B3 Reparatur-Flip: derselbe Wagen mit Motorschaden",
                      f3, t_okt, {"aufbereitung": "standard", "reparieren": True}))

    f4 = Fahrzeug(**REFERENZINSERAT, segment="cabrio_roadster", marke="mirell", antrieb="benzin", alter_jahre=11.0,
                  km=118000, region="seegrund", ausstattung=["basis", "komfort", "optik"])
    beispiele.append(("B4 Saisonkauf: Cabrio im November gekauft",
                      f4, t_nov, {"aufbereitung": "standard", "reparieren": True}))
    beispiele.append(("B5 Saisonverkauf: dasselbe Cabrio im Mai",
                      copy.deepcopy(f4), t_mai, {"aufbereitung": "standard", "reparieren": True}))

    f6 = Fahrzeug(**REFERENZINSERAT, segment="kompaktklasse", marke="nuvolt", antrieb="elektro", alter_jahre=3.0,
                  km=42000, region="grauthal_mitte", batteriezustand="belegt_gut",
                  ausstattung=["basis", "komfort", "infotainment"], hu_markttage_seit=30)
    beispiele.append(("B6 Elektro, Batterie belegt: Nuvolt Kompakt, 3 Jahre",
                      f6, t_okt, {"aufbereitung": "standard", "reparieren": True}))
    f7 = copy.deepcopy(f6)
    f7.batteriezustand = "unbelegt"
    beispiele.append(("B7 Derselbe Wagen ohne Batteriebeleg",
                      f7, t_okt, {"aufbereitung": "standard", "reparieren": True}))

    f8 = Fahrzeug(**REFERENZINSERAT, segment="obere_mittelklasse", marke="valtor", antrieb="diesel", alter_jahre=6.0,
                  km=168000, region="grauthal_mitte", ausstattung=["basis", "komfort", "sicherheit"],
                  unfall="mittel", unfall_reparaturkosten_eur=4600.0, historienluecken=1)
    beispiele.append(("B8 Unfallwagen mit Historienluecke: Valtor Diesel in der Umweltzone",
                      f8, t_okt, {"aufbereitung": "standard", "reparieren": True}))

    f9 = Fahrzeug(**REFERENZINSERAT, segment="mittelklasse", marke="nirako", antrieb="vollhybrid", alter_jahre=5.0,
                  km=70000, region="grauthal_mitte", ausstattung=["basis", "komfort", "sicherheit"],
                  scheckheft=True, hu_markttage_seit=20, zustand=dict(STANDARDZUSTAND) | {"reifen": 3})
    beispiele.append(("B9 Qualitaetsfall: Nirako Vollhybrid, 5 Jahre, Scheckheft",
                      f9, t_okt, {"aufbereitung": "premium", "reparieren": True}))

    f10 = Fahrzeug(**REFERENZINSERAT, segment="kompaktklasse", marke="vorlander", antrieb="benzin", alter_jahre=10.0,
                   km=70000, region="walbek", tacho_manipuliert=True, km_echt=170000,
                   historienluecken=1)
    beispiele.append(("B10 Tachofall: Stand auf 70.000 zurueckgedreht, echt 170.000",
                      f10, t_okt, {"aufbereitung": "basis", "reparieren": True}))

    f11 = Fahrzeug(**REFERENZINSERAT, segment="transporter", marke="berghauer", antrieb="diesel", alter_jahre=9.0,
                   km=196000, region="oberdorne", ausstattung=["basis", "zugkraft", "sonderaufbau"])
    beispiele.append(("B11 Nutzfahrzeug: Transporter, 9 Jahre, 196.000 km, Oberdorne",
                      f11, t_okt, {"aufbereitung": "basis", "reparieren": True}))

    f12 = Fahrzeug(**REFERENZINSERAT, segment="kleinstwagen", marke="kaldra", antrieb="benzin", alter_jahre=18.0,
                   km=205000, region="walbek", hu_gueltig=False,
                   zustand=dict(STANDARDZUSTAND) | {"karosserie": 4, "lack": 4, "innenraum": 3})
    beispiele.append(("B12 Bodenwertfall: Kleinstwagen, 18 Jahre, Rost",
                      f12, t_okt, {"aufbereitung": "keine", "reparieren": False}))
    return beispiele


def rechne_beispiel(name: str, fahrzeug: Fahrzeug, tag: Tag, optionen: dict,
                    modell: dict | None = None, kanon: dict | None = None) -> dict:
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    markt = _markt("beispiel", modell, kanon)
    bewertung = marktwert(fahrzeug, tag, markt, "beispiel", modell, kanon)
    grenze = max_einkaufspreis(fahrzeug, tag, None, optionen.get("aufbereitung", "standard"), None,
                               "eigene_werkstatt", optionen.get("reparieren", True), markt,
                               "beispiel", modell, kanon)
    nach = grenze["fahrzeug_nach_arbeit"]
    vorschlag = inseratspreis_vorschlag(nach, tag, None, markt=markt, seed="beispiel",
                                        modell=modell, kanon=kanon)
    v = grenze["marktwert_nach_arbeit_eur"]
    ek = grenze["max_einkaufspreis_eur"]
    steuer = differenzbesteuerung(max(0.0, ek), v, modell)
    rohertrag = (v - max(0.0, ek) - steuer["umsatzsteuer_eur"] - grenze["reparatur_eur"]
                 - grenze["aufbereitung_eur"] - grenze["nebenkosten_eur"]
                 - grenze["gewaehrleistungsruecklage_eur"])
    return {
        "name": name, "monat": kanon["monate"][tag.monat - 1],
        "marktwert_vorher_eur": bewertung["marktwert_eur"],
        "inseratsniveau_vorher_eur": bewertung["inseratsniveau_eur"],
        "faktoren": bewertung["faktoren"],
        "grundwert_eur": bewertung["grundwert_eur"],
        "maengelabzug_eur": bewertung["maengelabzug_eur"],
        "bodenwert_eur": bewertung["bodenwert_eur"],
        "marktwert_nach_arbeit_eur": v,
        "inseratspreis_eur": vorschlag["inseratspreis_eur"],
        "label": vorschlag["label"],
        "erwartete_standzeit_markttage": vorschlag["erwartete_standzeit_markttage"],
        "reparatur_eur": grenze["reparatur_eur"],
        "aufbereitung_eur": grenze["aufbereitung_eur"],
        "standkosten_eur": grenze["standkosten_eur"],
        "standtage_erwartet": grenze["standtage_erwartet"],
        "gewaehrleistung_eur": grenze["gewaehrleistungsruecklage_eur"],
        "nebenkosten_eur": grenze["nebenkosten_eur"],
        "zielrohertrag_eur": grenze["zielrohertrag_eur"],
        "zielrohertrag_prozent": grenze["zielrohertrag_prozent"],
        "max_einkaufspreis_eur": ek,
        "handelbar": grenze["handelbar"],
        "handelsspanne_eur": grenze["handelsspanne_eur"] or 0.0,
        "handelsspanne_prozent": grenze["handelsspanne_prozent"] or 0.0,
        "umsatzsteuer_eur": steuer["umsatzsteuer_eur"],
        "rohertrag_eur": rohertrag,
        "rohertrag_prozent": rohertrag / v if v else 0.0,
        "deckungsbeitrag_eur": rohertrag - grenze["standkosten_eur"],
    }


def anker_probe(modell: dict | None = None, kanon: dict | None = None) -> list[dict]:
    """Plausibilitaetsprobe: trifft die Formel die belegten Marktanker aus R1?"""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    markt = _markt("anker", modell, kanon)
    tag = tag_aus_spieltag(1)
    # Medianalter des Haendlerbestands ist 3,8 Jahre (R1 Q43). Die Oberklasse steht davon
    # ausgenommen: ihr Angebotsbestand besteht aus jungen Leasingrueckläufern, nicht aus
    # 3,8 Jahre alten Fahrzeugen. Mit 3,8 Jahren waere der belegte Restwertkorridor der
    # Oberklasse (J3 38 bis 48 Prozent, R1 Abschnitt 1.3) mit dem Angebotspreis von
    # 57.656 EUR unvereinbar; mit 2,5 Jahren passen beide zusammen.
    anker = [
        ("Kleinwagen, Segmentmittel", "kleinwagen", 3.8, 12758, "R1 Q9 Angebotspreis Okt 2026"),
        ("Kompaktklasse, Segmentmittel", "kompaktklasse", 3.8, 19312, "R1 Q9"),
        ("Mittelklasse, Segmentmittel", "mittelklasse", 3.8, 24777, "R1 Q9"),
        ("Obere Mittelklasse, Segmentmittel", "obere_mittelklasse", 3.8, 29578, "R1 Q9"),
        ("Oberklasse, Segmentmittel (junger Bestand, 2,5 J.)", "oberklasse", 2.5, 57656, "R1 Q10"),
        ("SUV und Gelaendewagen, Segmentmittel", "suv_gelaendewagen", 3.8, 32198, "R1 Q10"),
        ("Transporter, Modelljahr 2023", "transporter", 3.0, 26700, "R1 Q40 (Stufe C)"),
    ]
    ergebnisse = []
    for name, segment, alter, soll, quelle in anker:
        f = Fahrzeug(segment=segment, marke="vorlander", antrieb="benzin", alter_jahre=alter,
                     km=int(modell["kilometer"]["normlaufleistung_je_jahr"] * alter),
                     region="walbek", ausstattung=["basis"])
        moegliche = [m for m, d in kanon["marken"].items() if segment in d["segmente"]]
        f.marke = moegliche[0] if moegliche else "vorlander"
        # Regions- und Saisonfaktor neutralisieren: der Anker ist ein Bundesmittel
        bewertung = marktwert(f, tag, markt, "anker", modell, kanon)
        neutral = bewertung["inseratsniveau_eur"] / (bewertung["faktoren"]["region"]
                                                     * bewertung["faktoren"]["saison"]
                                                     * bewertung["faktoren"]["marke"])
        ergebnisse.append({"name": name, "segment": segment, "alter": alter,
                           "soll_eur": soll, "ist_eur": neutral,
                           "abweichung_prozent": (neutral - soll) / soll, "quelle": quelle})
    # Alterskurven-Proben
    bev = alterskurve(3.0, "kompaktklasse", "elektro", "nuvolt", modell, kanon)
    ergebnisse.append({"name": "Restwert 3-jaehriger BEV (Kurve, ohne Markenfaktor)",
                       "segment": "kompaktklasse", "alter": 3.0, "soll_eur": 0.49,
                       "ist_eur": alterskurve(3.0, "kompaktklasse", "elektro", None, modell, kanon),
                       "abweichung_prozent": alterskurve(3.0, "kompaktklasse", "elektro", None,
                                                         modell, kanon) / 0.49 - 1,
                       "quelle": "R1 Q25 (DAT: 49 Prozent)"})
    ergebnisse.append({"name": "Restwert nach 1 Jahr, Kompaktklasse",
                       "segment": "kompaktklasse", "alter": 1.0, "soll_eur": 0.76,
                       "ist_eur": alterskurve(1.0, "kompaktklasse", "benzin", None, modell, kanon),
                       "abweichung_prozent": alterskurve(1.0, "kompaktklasse", "benzin", None,
                                                         modell, kanon) / 0.76 - 1,
                       "quelle": "R1 Q3 (24 Prozent Verlust)"})
    ergebnisse.append({"name": "Privater Golf, 15 Jahre, 157.000 km (Inseratsniveau)",
                       "segment": "kompaktklasse", "alter": 15.0, "soll_eur": 8600,
                       "ist_eur": marktwert(Fahrzeug(segment="kompaktklasse", marke="vorlander",
                                                     antrieb="benzin", alter_jahre=15.0, km=157000,
                                                     region="walbek", ausstattung=["basis"]),
                                            tag, markt, "anker", modell,
                                            kanon)["inseratsniveau_eur"],
                       "abweichung_prozent": 0.0, "quelle": "R1 Q37"})
    ergebnisse[-1]["abweichung_prozent"] = (ergebnisse[-1]["ist_eur"] - 8600) / 8600
    # Standkosten-Probe. Der belegte Satz von 25 EUR je Standtag gilt fuer das
    # durchschnittliche Haendlerfahrzeug. Dessen Wert wird nicht aus der Preisformel geholt,
    # sondern direkt aus dem belegten Angebotspreis von 27.787 EUR (R1 Q2) abgeleitet
    # (minus Inseratspuffer), damit die Probe nur die Kostenformel prueft.
    wert_durchschnitt = (modell["niveau"]["pruefwert_angebotspreis_haendlerbestand_eur"]
                         / (1.0 + modell["niveau"]["inseratspuffer_markt"]))
    durchschnitt = Fahrzeug(segment="mittelklasse", marke="vorlander", antrieb="benzin",
                            alter_jahre=3.8, km=53000, region="walbek")
    satz = standkosten(1, durchschnitt, tag, markt, "anker", modell, kanon,
                       wert_eur=wert_durchschnitt)
    ergebnisse.append({"name": "Standkosten je Markttag, durchschnittliches Haendlerfahrzeug",
                       "segment": "mittelklasse", "alter": 3.8, "soll_eur": 25,
                       "ist_eur": satz["satz_eur_je_markttag"],
                       "abweichung_prozent": satz["satz_eur_je_markttag"] / 25 - 1,
                       "quelle": "R1 Q13 und Q14 (DAT-Barometer)"})
    ergebnisse.append({"name": "Standkosten je Fahrzeug bei 56 Markttagen",
                       "segment": "mittelklasse", "alter": 3.8, "soll_eur": 1400,
                       "ist_eur": satz["satz_eur_je_markttag"] * 56,
                       "abweichung_prozent": satz["satz_eur_je_markttag"] * 56 / 1400 - 1,
                       "quelle": "R1 Abschnitt 3.3 (56 Tage x 25 EUR)"})
    # Standzeit zum Inseratsniveau, bereinigt um Nachfrage und Preisklasse: genau hier muss
    # p0 = 1/56 herauskommen, denn die belegten 55 bis 56 Tage sind ein Marktmittel und
    # enthalten weder den Nachfrageschwerpunkt einer Region noch den Preisklassenbonus.
    f = Fahrzeug(segment="kompaktklasse", marke="vorlander", antrieb="benzin", alter_jahre=5.0,
                 km=70000, region="walbek", fotos=12, kanaele=["hof", "onlineboerse"],
                 historie_offengelegt=True, beschreibung_vollstaendig=True)
    niveau = marktwert(f, tag, markt, "anker", modell, kanon)["inseratsniveau_eur"]
    p = verkaufswahrscheinlichkeit(f, niveau, tag, markt, "anker", modell, kanon)["p"]
    nf = nachfrage_index("kompaktklasse", "walbek", tag, markt, "anker", modell, kanon)["wert"]
    pk = _preisklassenfaktor(niveau, modell)
    bereinigt = 1.0 / (p / nf / pk)
    ergebnisse.append({"name": "Standzeit zum Inseratsniveau, bereinigt (Markttage)",
                       "segment": "kompaktklasse", "alter": 5.0, "soll_eur": 56,
                       "ist_eur": bereinigt, "abweichung_prozent": bereinigt / 56 - 1,
                       "quelle": "R1 Q11 (55 bis 56 Tage)"})
    ergebnisse.append({"name": "Standzeit desselben Wagens am Standort Walbek (Markttage)",
                       "segment": "kompaktklasse", "alter": 5.0, "soll_eur": 56,
                       "ist_eur": 1.0 / p, "abweichung_prozent": (1.0 / p) / 56 - 1,
                       "quelle": "R1 Q11; Abweichung ist der Nachfrageschwerpunkt Walbek"})

    # Kilometerabschlag im belegten Bereich: 1 bis 2 Prozent je 10.000 km (R1 Q6). Gemessen
    # wird in einem Fenster OHNE Schwelle (beide Staende ueber 100.000, keiner ueber 150.000),
    # weil die Schwellen bei 100.000 und 150.000 km zusaetzliche Spruenge sind (R1 Q7).
    fz_a = Fahrzeug(segment="kompaktklasse", alter_jahre=8.0, km=112000, region="walbek")
    fz_b = Fahrzeug(segment="kompaktklasse", alter_jahre=8.0, km=132000, region="walbek")
    v_a = marktwert(fz_a, tag, markt, "anker", modell, kanon)["marktwert_eur"]
    v_b = marktwert(fz_b, tag, markt, "anker", modell, kanon)["marktwert_eur"]
    rate = (v_a - v_b) / v_a / 2.0
    ergebnisse.append({"name": "Kilometerabschlag je 10.000 km (schwellenfreies Fenster)",
                       "segment": "kompaktklasse", "alter": 8.0, "soll_eur": 0.015,
                       "ist_eur": rate, "abweichung_prozent": rate / 0.015 - 1,
                       "quelle": "R1 Q6 (1 bis 2 Prozent je 10.000 km)"})

    # Mehrerloes einer Tachomanipulation. Belegt ist nur eine Groessenordnung von rund
    # 3.000 EUR (R2 Quelle 96, 97, Stufe C). Geprueft wird der mittlere Rueckdreh (80.000 km)
    # bei einem Fahrzeug der Mittelklasse, weil die Quellen hochpreisige Modelle nennen.
    echt_km = 14000 * 8 + 40000
    rueck = 80000
    v_echt = marktwert(Fahrzeug(segment="mittelklasse", alter_jahre=8.0, km=echt_km,
                                region="walbek"), tag, markt, "anker", modell, kanon)["marktwert_eur"]
    v_falsch = marktwert(Fahrzeug(segment="mittelklasse", alter_jahre=8.0, km=echt_km - rueck,
                                  region="walbek"), tag, markt, "anker", modell,
                         kanon)["marktwert_eur"]
    ergebnisse.append({"name": "Mehrerloes Tachomanipulation (80.000 km zurueck, Mittelklasse)",
                       "segment": "mittelklasse", "alter": 8.0, "soll_eur": 3000,
                       "ist_eur": v_falsch - v_echt,
                       "abweichung_prozent": (v_falsch - v_echt) / 3000 - 1,
                       "quelle": "R2 Quelle 96 und 97 (rund 3.000 EUR, Stufe C)"})
    return ergebnisse


def preisfenster(offsets: tuple[float, ...] = (-0.12, -0.08, -0.04, 0.0, 0.04, 0.08, 0.12),
                 seeds: list[str] | None = None, jahre: int = 2, stufe: str = "fachhaendler",
                 modell: dict | None = None, kanon: dict | None = None) -> list[dict]:
    """Nur den Auszeichnungspreis veraendern, alles andere gleich lassen.

    Das ist die Kalibrierprobe fuer die Elastizitaet k: Unterbieten muss die Standzeit
    deutlich verkuerzen, darf aber nicht geschenkt sein, und Ueberbieten muss wehtun.
    Erwartet wird ein flaches Optimum nahe dem Inseratsniveau.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    seeds = seeds or ["saat-1", "saat-2", "saat-3", "saat-4"]
    ergebnisse = []
    for offset in offsets:
        name = f"_preisfenster_{offset:+.2f}"
        STRATEGIEN[name] = dict(STRATEGIEN["lehrbuch"], preisaufschlag=offset,
                                beschreibung=f"Lehrbuch mit Preisaufschlag {offset:+.0%}")
        try:
            e = simuliere_strategie(name, seeds, jahre, stufe, modell, kanon)
        finally:
            STRATEGIEN.pop(name, None)
        ergebnisse.append({"offset": offset, "standtage": e["mittlere_standtage"],
                           "rohertrag_je_fahrzeug_eur": e["rohertrag_je_fahrzeug_eur"],
                           "umschlag": e["lagerumschlag_je_marktjahr"],
                           "belegung": e["belegung"],
                           "umsatzrendite": e["umsatzrendite"],
                           "wochengewinn_eur": e["wochengewinn_eur"],
                           "geschaefte": e["geschaefte"]})
    return ergebnisse


# --------------------------------------------------------------------------- Pruefungen

def v8_preisbaender(seeds: list[str], jahre: int = 3, stufe: str = "fachhaendler",
                    modell: dict | None = None, kanon: dict | None = None,
                    strategie: str = "lehrbuch") -> list[dict]:
    """Spanne je Preisband gegen die Staffel aus kennzahlen.rohertrag_staffel_nach_preis.

    Spanne = (Verkaufspreis - Einkaufspreis - Reparatur) / Verkaufspreis. Die Instandsetzung
    gehoert zum Einstandspreis; Aufbereitung, Steuer, Standkosten und Gewaehrleistung stehen
    wie in der V8-Musterrechnung unter der Spanne. Abgaben an den Grosshandel zaehlen nicht,
    sie sind kein Verkauf an Kunden.
    """
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    verkaeufe: list[dict] = []
    for s in seeds:
        b = Betrieb(s, strategie, stufe, jahre, "walbek", modell, kanon)
        b.laufe()
        verkaeufe += [v for v in b.verkaeufe if not v["grosshandel"]]
    ergebnis, unten = [], 0.0
    for band in modell["kennzahlen"]["rohertrag_staffel_nach_preis"]:
        oben = band["bis_eur"]
        g = [v for v in verkaeufe if unten <= v["verkauf_eur"] < oben]
        umsatz = sum(v["verkauf_eur"] for v in g)
        spanne = (sum(v["verkauf_eur"] - v["einkauf_eur"] - v["reparatur_eur"] for v in g) / umsatz
                  if umsatz else None)
        ergebnis.append({"von_eur": unten, "bis_eur": oben, "verkaeufe": len(g), "spanne": spanne,
                         "ziel": tuple(band["spanne"]),
                         "deckungsbeitrag_je_fahrzeug_eur": (sum(v["deckungsbeitrag_eur"] for v in g)
                                                            / len(g) if g else None)})
        unten = oben
    return ergebnis


def pruefe_alles(seeds: list[str] | None = None, jahre: int = 3, stufe: str = "fachhaendler",
                 modell: dict | None = None, kanon: dict | None = None,
                 mindest_geschaefte: int = 20000) -> dict:
    """Alle Zielbereiche pruefen. Rueckgabe: Befunde mit Fehlern und Warnungen."""
    modell = modell or lade_modell()
    kanon = kanon or lade_kanon_daten()
    seeds = seeds or ["saat-1", "saat-2", "saat-3", "saat-4"]
    kz = modell["kennzahlen"]
    fehler: list[str] = []
    warnungen: list[str] = []

    ergebnisse = {name: simuliere_strategie(name, seeds, jahre, stufe, modell, kanon)
                  for name in STRATEGIEN}
    geschaefte = sum(e["geschaefte"] for e in ergebnisse.values())
    if geschaefte < mindest_geschaefte:
        fehler.append(f"Zu wenige Fahrzeuggeschaefte simuliert: {geschaefte} < {mindest_geschaefte}")

    for name, e in ergebnisse.items():
        if e["geschaefte"] == 0:
            fehler.append(f"{name}: kein einziges Geschaeft - Strategie unspielbar")
            continue
        if e["umsatzrendite"] > kz["umsatzrendite_betrieb_fehler_ab"]:
            fehler.append(f"{name}: Umsatzrendite {e['umsatzrendite']:.1%} ueber der Fehlergrenze "
                          f"{kz['umsatzrendite_betrieb_fehler_ab']:.0%} - Wirtschaft zu grosszuegig")
        elif e["umsatzrendite"] > kz["umsatzrendite_betrieb_warnung_ab"]:
            warnungen.append(f"{name}: Umsatzrendite {e['umsatzrendite']:.1%} ueber der Warnschwelle")
        if e["rohertrag_je_fahrzeug_eur"] > 3500:
            fehler.append(f"{name}: Rohertrag je Fahrzeug {e['rohertrag_je_fahrzeug_eur']:.0f} EUR "
                          f"ist unrealistisch hoch (US-Referenz 1.409 bis 1.634 USD)")
        # Wachstum vergleicht die beiden LETZTEN Jahre. Bei nur zwei Jahren ist das erste das
        # Anlaufjahr (Hof wird gefuellt); dort misst das Verhaeltnis den Anlauf, nicht das
        # Wachstum. Bei duennen V8-Margen liegt das Anlaufjahr nahe null, und das Verhaeltnis
        # wurde zum Artefakt (saat-1, reparatur_flip: 15.776 -> 174.516 EUR, Faktor 11; mit
        # drei Jahren 0,84). Deshalb erst ab drei Jahren pruefen.
        if jahre >= 3 and e["wachstumsverhaeltnis"] > 2.5:
            fehler.append(f"{name}: Jahresergebnis waechst um Faktor {e['wachstumsverhaeltnis']:.2f} "
                          f"- Hinweis auf unbegrenztes Wachstum")
        if e["mittlere_standtage"] > 0 and not (20 <= e["mittlere_standtage"] <= 110):
            warnungen.append(f"{name}: mittlere Standzeit {e['mittlere_standtage']:.0f} Markttage "
                             f"liegt ausserhalb von 20 bis 110")
        if e["eigenkapital_faktor"] > 30:
            fehler.append(f"{name}: Eigenkapital waechst in {jahre} Spieljahren um Faktor "
                          f"{e['eigenkapital_faktor']:.1f} - zu schnell")

    # Strategievielfalt: jede als spielbar markierte Strategie muss tragfaehig sein.
    for name in kz.get("spielbare_strategien", []):
        e = ergebnisse.get(name)
        if e is not None and e.get("pleiten", 0) > 0:
            fehler.append(f"{name}: {e['pleiten']} Pleite(n) - die Strategie ist als spielbar markiert "
                          f"(kennzahlen.spielbare_strategien) und muss sich tragen")

    lehrbuch = ergebnisse["lehrbuch"]
    unten, oben = kz["standzeit_markttage_ziel"]
    if not (unten - 15 <= lehrbuch["mittlere_standtage"] <= oben + 25):
        warnungen.append(f"lehrbuch: mittlere Standzeit {lehrbuch['mittlere_standtage']:.0f} "
                         f"verfehlt den Zielbereich {unten} bis {oben} Markttage")
    # Inhaber-Vorgabe V8: Umsatzrendite 1,0 bis 1,4 Prozent nach allen Kosten. Knapp daneben
    # ist eine Warnung; mehr als das 1,6-Fache oder weniger als die Haelfte ist ein Fehler,
    # damit die Wirtschaft nicht unbemerkt wieder zu grosszuegig wird (vor der Kalibrierung
    # am 2026-11-28 lag der Lehrbuch-Haendler bei 3,2 Prozent).
    unten, oben = kz["umsatzrendite_betrieb_ziel"]
    r = lehrbuch["umsatzrendite"]
    if not (unten * 0.5 <= r <= oben * 1.6):
        fehler.append(f"lehrbuch: Umsatzrendite {r:.2%} weit ausserhalb von V8 "
                      f"({unten:.1%} bis {oben:.1%})")
    elif not (unten <= r <= oben):
        warnungen.append(f"lehrbuch: Umsatzrendite {r:.2%} knapp ausserhalb von V8 "
                         f"({unten:.1%} bis {oben:.1%})")
    # V8: Spanne je Preisband. Das Referenzband (das 18.000-EUR-Auto der Musterrechnung) ist
    # hart, die uebrigen Baender sind Warnungen, weil dort weniger Fahrzeuge gehandelt werden.
    ref_unten, ref_oben = kz["v8_referenzband_eur"]
    toleranz = kz["v8_referenzband_toleranz"]
    for band in v8_preisbaender(seeds, jahre, stufe, modell, kanon):
        if band["spanne"] is None or band["verkaeufe"] < 30:
            continue
        lo, hi = band["ziel"]
        von = f"{band['von_eur']:,.0f}".replace(",", ".")
        bis = "unbegrenzt" if band["bis_eur"] >= 10 ** 8 else f"{band['bis_eur']:,.0f}".replace(",", ".")
        text = (f"lehrbuch: Spanne {band['spanne']:.1%} im Preisband {von} bis {bis} EUR "
                f"({band['verkaeufe']} Verkaeufe), Staffel {lo:.0%} bis {hi:.0%}")
        if band["von_eur"] == ref_unten and band["bis_eur"] == ref_oben:
            if not (lo - toleranz <= band["spanne"] <= hi + toleranz):
                fehler.append(text + " - V8-Referenzband verfehlt")
            elif not (lo <= band["spanne"] <= hi):
                warnungen.append(text + " - innerhalb der Toleranz, aber am Rand")
        elif not (lo <= band["spanne"] <= hi):
            warnungen.append(text)
    if lehrbuch["rohertrag_prozent"] > kz["rohertrag_prozent_obergrenze_belegt"] * 2.2:
        fehler.append(f"lehrbuch: Rohertrag {lehrbuch['rohertrag_prozent']:.1%} vom Umsatz liegt mehr "
                      f"als doppelt ueber der belegten Obergrenze von 7 Prozent")

    # Anker
    abweichungen = []
    for a in anker_probe(modell, kanon):
        abweichungen.append(abs(a["abweichung_prozent"]))
        if abs(a["abweichung_prozent"]) > 0.25:
            warnungen.append(f"Anker '{a['name']}': Abweichung {a['abweichung_prozent']:+.1%} "
                             f"ueber 25 Prozent")
    if abweichungen and statistics.fmean(abweichungen) > 0.15:
        warnungen.append(f"Mittlere Ankerabweichung {statistics.fmean(abweichungen):.1%} ueber "
                         f"15 Prozent")

    # Determinismus
    a = Betrieb("determinismus", "lehrbuch", stufe, 1, "walbek", modell, kanon).laufe()
    b = Betrieb("determinismus", "lehrbuch", stufe, 1, "walbek", modell, kanon).laufe()
    if abs(a["ergebnis_eur"] - b["ergebnis_eur"]) > 1e-6 or a["geschaefte"] != b["geschaefte"]:
        fehler.append("Determinismus verletzt: gleicher Seed, unterschiedliches Ergebnis")

    return {"geschaefte": geschaefte, "fehler": fehler, "warnungen": warnungen,
            "ergebnisse": ergebnisse}


# --------------------------------------------------------------------------- Referenz schreiben

def schreibe_referenz(seeds: list[str] | None = None, jahre: int = 3, basis: str | None = None) -> dict:
    """fortschritt_referenz und belohnungsdeckel in daten/preismodell.json eintragen."""
    wurzel = _basis(basis)
    pfad = os.path.join(wurzel, MODELL_DATEI)
    with open(pfad, "r", encoding="utf-8") as f:
        modell = json.load(f)
    kanon = lade_kanon_daten(wurzel)
    seeds = seeds or ["saat-1", "saat-2", "saat-3", "saat-4"]
    stufen = simuliere_stufen(seeds, jahre, "lehrbuch", modell, kanon)
    anteil = modell["belohnungsdeckel"]["quest_anteil_am_wochengewinn"]["nebenquest_gross"]
    for eintrag, ergebnis in zip(modell["fortschritt_referenz"]["stufen"], stufen):
        eintrag["tagesgewinn_eur"] = round(ergebnis["tagesgewinn_eur"])
        eintrag["wochengewinn_eur"] = round(ergebnis["wochengewinn_eur"])
        eintrag["verkaeufe_je_spielwoche"] = round(ergebnis["verkaeufe_je_spielwoche"], 1)
        modell["belohnungsdeckel"]["quest_harte_obergrenze_eur_je_stufe"][eintrag["id"]] = \
            max(0, round(ergebnis["wochengewinn_eur"] * anteil / 50.0) * 50)
    with open(pfad, "w", encoding="utf-8", newline="\n") as f:
        json.dump(modell, f, ensure_ascii=False, indent=2)
        f.write("\n")
    _MODELL_CACHE.pop(wurzel, None)
    return {"stufen": stufen, "datei": pfad}


# --------------------------------------------------------------------------- Ausgabe

def _tabelle(kopf: list[str], zeilen: list[list[str]]) -> str:
    breiten = [max(len(kopf[i]), max((len(z[i]) for z in zeilen), default=0)) for i in range(len(kopf))]
    teile = ["| " + " | ".join(k.ljust(breiten[i]) for i, k in enumerate(kopf)) + " |",
             "|" + "|".join("-" * (b + 2) for b in breiten) + "|"]
    for z in zeilen:
        teile.append("| " + " | ".join(z[i].ljust(breiten[i]) for i in range(len(kopf))) + " |")
    return "\n".join(teile)


def _eur(x: float) -> str:
    return f"{x:,.0f}".replace(",", ".")


def zeige_beispiele() -> None:
    modell, kanon = lade_modell(), lade_kanon_daten()
    for name, fahrzeug, tag, optionen in beispiel_fahrzeuge(kanon):
        e = rechne_beispiel(name, fahrzeug, tag, optionen, modell, kanon)
        print(f"\n### {e['name']}  ({e['monat']})")
        print(f"Grundwert (Anker x Niveau x Alter x km): {_eur(e['grundwert_eur'])} EUR")
        f = e["faktoren"]
        print("Faktoren: " + ", ".join(f"{k} {v:.4f}" for k, v in f.items()))
        print(f"Marktwert vor Arbeit: {_eur(e['marktwert_vorher_eur'])} EUR "
              f"(Maengelabzug {_eur(e['maengelabzug_eur'])}, Bodenwert {_eur(e['bodenwert_eur'])})")
        print(f"Marktwert nach Reparatur und Aufbereitung V: {_eur(e['marktwert_nach_arbeit_eur'])} EUR")
        print(f"  - Reparatur {_eur(e['reparatur_eur'])}  - Aufbereitung {_eur(e['aufbereitung_eur'])}"
              f"  - Standkosten {_eur(e['standkosten_eur'])} ({e['standtage_erwartet']:.0f} Markttage)")
        print(f"  - Gewaehrleistung {_eur(e['gewaehrleistung_eur'])}  - Nebenkosten {_eur(e['nebenkosten_eur'])}"
              f"  - Zielrohertrag {_eur(e['zielrohertrag_eur'])} ({e['zielrohertrag_prozent']:.1%})")
        print(f"  x 1,19 (Differenzbesteuerung) -> max. Einkaufspreis "
              f"{_eur(e['max_einkaufspreis_eur'])} EUR"
              + ("" if e["handelbar"] else "  ==> NICHT HANDELBAR: die Kosten uebersteigen "
                                           "den Marktwert, kein Preis rettet dieses Geschaeft"))
        if not e["handelbar"]:
            continue
        print(f"Handelsspanne {_eur(e['handelsspanne_eur'])} EUR ({e['handelsspanne_prozent']:.1%}), "
              f"USt {_eur(e['umsatzsteuer_eur'])}, Rohertrag {_eur(e['rohertrag_eur'])} "
              f"({e['rohertrag_prozent']:.1%}), Deckungsbeitrag {_eur(e['deckungsbeitrag_eur'])}")
        print(f"Inseratspreis {_eur(e['inseratspreis_eur'])} EUR, Label {e['label']}, "
              f"erwartete Standzeit {e['erwartete_standzeit_markttage']:.0f} Markttage")


def zeige_anker() -> None:
    zeilen = []
    for a in anker_probe():
        soll = f"{a['soll_eur']:.2f}" if a["soll_eur"] < 2 else _eur(a["soll_eur"])
        ist = f"{a['ist_eur']:.4f}" if a["soll_eur"] < 2 else _eur(a["ist_eur"])
        zeilen.append([a["name"], soll, ist, f"{a['abweichung_prozent']:+.1%}", a["quelle"]])
    print(_tabelle(["Anker", "belegt", "Modell", "Abweichung", "Quelle"], zeilen))


def zeige_strategien(seeds: list[str], jahre: int, stufe: str) -> dict:
    ergebnisse = {name: simuliere_strategie(name, seeds, jahre, stufe) for name in STRATEGIEN}
    zeilen = []
    for name, e in ergebnisse.items():
        zeilen.append([
            name, str(e["geschaefte"]),
            _eur(e["rohertrag_je_fahrzeug_eur"]), f"{e['rohertrag_prozent']:.1%}",
            f"{e['handelsspanne_prozent']:.1%}", f"{e['mittlere_standtage']:.0f}",
            f"{e['anteil_ueber_90_markttage']:.0%}", f"{e['belegung']:.0%}",
            f"{e['lagerumschlag_je_marktjahr']:.1f}",
            f"{e['umsatzrendite']:.2%}", f"{e['eigenkapital_faktor']:.1f}x",
            f"{e['wachstumsverhaeltnis']:.2f}", str(int(e["abgaben_grosshandel"])),
            str(e["pleiten"]),
        ])
    print(_tabelle(["Strategie", "Geschaefte", "Rohertrag/Fz", "Rohertrag %", "Spanne %",
                    "Standtage", ">90 Tage", "Belegung", "Umschlag", "Rendite", "EK-Faktor",
                    "Wachstum", "Grosshandel", "Pleiten"], zeilen))
    print(f"\nGeschaefte insgesamt: {sum(e['geschaefte'] for e in ergebnisse.values())}")
    return ergebnisse


def zeige_stufen(seeds: list[str], jahre: int) -> list[dict]:
    stufen = simuliere_stufen(seeds, jahre)
    zeilen = []
    for s in stufen:
        zeilen.append([str(s["stufe_nummer"]), s["stufe"], str(s["stellplaetze"]),
                       _eur(s["eigenkapital_start_eur"]), _eur(s["tagesgewinn_eur"]),
                       _eur(s["wochengewinn_eur"]), f"{s['verkaeufe_je_spielwoche']:.1f}",
                       f"{s['umsatzrendite']:.2%}", f"{s['mittlere_standtage']:.0f}",
                       f"{s['serviceanteil_am_db']:.0%}", _eur(s["eigenkapital_ende_eur"])])
    print(_tabelle(["Stufe", "Rang", "Plaetze", "EK Start", "Tagesgewinn", "Wochengewinn",
                    "Verkaeufe/Woche", "Rendite", "Standtage", "Serviceanteil", "EK nach Jahren"],
                   zeilen))
    return stufen


def zeige_preisfenster(seeds: list[str], jahre: int, stufe: str) -> list[dict]:
    reihen = preisfenster(seeds=seeds, jahre=jahre, stufe=stufe)
    zeilen = [[f"{r['offset']:+.0%}", f"{r['standtage']:.0f}", _eur(r["rohertrag_je_fahrzeug_eur"]),
               f"{r['umschlag']:.1f}", f"{r['belegung']:.0%}", f"{r['umsatzrendite']:.2%}",
               _eur(r["wochengewinn_eur"]), str(r["geschaefte"])] for r in reihen]
    print(_tabelle(["Preis zum Niveau", "Standtage", "Rohertrag/Fz", "Umschlag", "Belegung",
                    "Rendite", "Wochengewinn", "Geschaefte"], zeilen))
    return reihen


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Preis- und Wirtschaftssimulation fuer Autohaus (K1)")
    p.add_argument("--seed", action="append", default=None, help="Seed (mehrfach moeglich)")
    p.add_argument("--jahre", type=int, default=3, help="Spieljahre je Lauf (Standard 3)")
    p.add_argument("--stufe", default="fachhaendler", help="Fortschrittsstufe fuer den Strategievergleich")
    p.add_argument("--geschaefte", type=int, default=20000, help="Mindestzahl simulierter Geschaefte")
    p.add_argument("--beispiele", action="store_true", help="Die durchgerechneten Beispiele zeigen")
    p.add_argument("--anker", action="store_true", help="Plausibilitaetsprobe gegen die Marktanker")
    p.add_argument("--strategien", action="store_true", help="Strategievergleich")
    p.add_argument("--stufen", action="store_true", help="Fortschrittsstufen")
    p.add_argument("--preisfenster", action="store_true",
                   help="Abtastung des Auszeichnungspreises (Kalibrierprobe fuer k)")
    p.add_argument("--pruefe", action="store_true", help="Alle Pruefungen, Exit-Code 0 oder 1")
    p.add_argument("--schreibe-referenz", action="store_true",
                   help="fortschritt_referenz und belohnungsdeckel in preismodell.json eintragen")
    p.add_argument("--json", action="store_true", help="Ergebnis als JSON ausgeben")
    a = p.parse_args(argv)
    seeds = a.seed or ["saat-1", "saat-2", "saat-3", "saat-4"]

    nichts_gewaehlt = not any([a.beispiele, a.anker, a.strategien, a.stufen, a.pruefe,
                               a.schreibe_referenz, a.preisfenster])
    if a.beispiele:
        zeige_beispiele()
    if a.anker:
        zeige_anker()
    if a.strategien or nichts_gewaehlt:
        zeige_strategien(seeds, a.jahre, a.stufe)
    if a.stufen:
        zeige_stufen(seeds, a.jahre)
    if a.preisfenster:
        zeige_preisfenster(seeds, a.jahre, a.stufe)
    if a.schreibe_referenz:
        ergebnis = schreibe_referenz(seeds, a.jahre)
        print(f"fortschritt_referenz und belohnungsdeckel geschrieben: {ergebnis['datei']}")
    if a.pruefe:
        befund = pruefe_alles(seeds, a.jahre, a.stufe, mindest_geschaefte=a.geschaefte)
        if a.json:
            print(json.dumps({k: v for k, v in befund.items() if k != "ergebnisse"},
                             ensure_ascii=False, indent=2))
        print(f"\nSimulierte Fahrzeuggeschaefte: {befund['geschaefte']}")
        for w in befund["warnungen"]:
            print(f"WARNUNG: {w}")
        for f in befund["fehler"]:
            print(f"FEHLER:  {f}")
        if befund["fehler"]:
            print(f"\nNICHT IN ORDNUNG: {len(befund['fehler'])} Fehler, "
                  f"{len(befund['warnungen'])} Warnungen")
            return 1
        print(f"\nIN ORDNUNG: keine Fehler, {len(befund['warnungen'])} Warnungen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
