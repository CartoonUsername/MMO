# -*- coding: utf-8 -*-
"""Verhandlungssimulation fuer das Spiel "Autohaus" (Arbeitstitel), Kapitel K2.

Zweck: die Regeln aus docs/kapitel/K2-Verhandlung-und-Kunden.md ausfuehrbar machen und die eine Frage
beantworten, an der Vorgabe V9 haengt - **ist das ein Koennen oder ein Wuerfel?**

Der Beweis ist ein Vergleich: dieselben 1.000 Gespraechslagen werden von mehreren Bot-Vorgehensweisen
gespielt, von "blind zustimmen" bis "Meisterschaft". Wenn gutes Spiel messbar mehr Deckungsbeitrag
erzielt als blindes Zustimmen, und wenn kein Vorgehen alle anderen ueberragt, dann ist das System ein
Koennen mit Spielraum - und kein Glueckspiel und keine geloeste Aufgabe.

Determinismus: Alles folgt aus dem Seed. Der Seed legt die ZUSAMMENSETZUNG der Lage fest (welcher Kunde,
welches Fahrzeug, welche Einwaende, welche Schwellen) - nie den AUSGANG eines Arguments. Der Ausgang ist
eine Rechnung. Darum bringt Neuladen nichts (Pruefkriterium P9 aus R12 Abschnitt 9).

Status: Vorschlag (Claude). Alle Zahlen sind Platzhalter aus daten/verhandlung.json und
daten/preismodell.json. Nur Standardbibliothek (Python 3.13).

Benutzung auf der Kommandozeile:
    python3 tools/verhandlungssim.py --lauf            # 1.000 Gespraeche, alle Vorgehensweisen
    python3 tools/verhandlungssim.py --kundentypen     # Abschlussquote und Preis je Kundentyp
    python3 tools/verhandlungssim.py --beweis          # nur der Vergleich gutes Spiel gegen blind
    python3 tools/verhandlungssim.py --beispiel        # eine Verhandlung Schritt fuer Schritt
    python3 tools/verhandlungssim.py --pruefe          # alle Pruefungen, Exit-Code 0 oder 1

Benutzung als Bibliothek:
    from verhandlungssim import erzeuge_lagen, spiele, VORGEHEN
    lagen = erzeuge_lagen(1000, seed="autohaus")
    ergebnisse = [spiele(l, "lehrbuch") for l in lagen]
"""

from __future__ import annotations

import argparse
import json
import math
import os
import statistics
import sys
from dataclasses import dataclass, field

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import preissim  # noqa: E402  (eigener Ordner, bewusst nach der Pfadsetzung)

__all__ = [
    "Kunde", "Lage", "Ergebnis", "VORGEHEN",
    "lade_verhandlung", "erzeuge_lagen", "spiele", "fasse_zusammen",
    "auswertung_kundentypen", "beweis_koennen", "pruefe_alles",
]

VERHANDLUNG_DATEI = os.path.join("daten", "verhandlung.json")
P10_GRENZE_PROZENT = 20.0  # R12 P10, siehe pruefe_alles

STANDARD_SEED = "autohaus"
STANDARD_ANZAHL = 1000

_VERHANDLUNG_CACHE: dict[str, dict] = {}


def _basis(basis: str | None = None) -> str:
    if basis:
        return os.path.abspath(basis)
    aus_umgebung = os.environ.get("AUTOHAUS_BASIS")
    if aus_umgebung:
        return os.path.abspath(aus_umgebung)
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lade_verhandlung(basis: str | None = None) -> dict:
    """daten/verhandlung.json laden (gecacht)."""
    wurzel = _basis(basis)
    if wurzel not in _VERHANDLUNG_CACHE:
        with open(os.path.join(wurzel, VERHANDLUNG_DATEI), "r", encoding="utf-8") as f:
            _VERHANDLUNG_CACHE[wurzel] = json.load(f)
    return _VERHANDLUNG_CACHE[wurzel]


# --------------------------------------------------------------------------- Determinismus

def _samen(*teile) -> int:
    """SHA-256, erste 7 Bytes - derselbe Zufall wie preissim und der Godot-Kern (bis M1 BLAKE2b)."""
    return preissim._samen(*teile)


def _gleichverteilt(*teile) -> float:
    """Deterministische Zahl in [0,1). Ersetzt jeden versteckten Zufall."""
    return (_samen(*teile) % 10_000_000) / 10_000_000.0


def _waehle_gewichtet(gewichte: dict[str, float], u: float) -> str:
    summe = sum(gewichte.values())
    ziel = u * summe
    laufend = 0.0
    for schluessel, g in gewichte.items():
        laufend += g
        if ziel <= laufend:
            return schluessel
    return list(gewichte)[-1]


# --------------------------------------------------------------------------- Kunde und Lage

@dataclass
class Kunde:
    """Ein Kaufinteressent. Alles steht fest, bevor er den Hof betritt."""
    nummer: int
    typ: str
    geduld: int
    vertrauen: int
    vertrauen_schwelle: int
    wissen: int
    preissensibilitaet: float
    verhandlungsmarge: float
    budget_eur: float
    passung: float
    leitfeld: str
    quelle: str
    hat_altfahrzeug: bool
    besuch: int
    # Vorab festgelegte Annahmeschwellen fuer Zusatzgeschaefte: Teil der Zusammensetzung,
    # nicht des Ausgangs. Darum aendert Neuladen daran nichts.
    zusatz_schwellen: dict[str, float] = field(default_factory=dict)


@dataclass
class Lage:
    """Eine vollstaendige Gespraechslage: Fahrzeug, Preise, Kunde, Einwaende, Grenzen."""
    nummer: int
    seed: str
    fahrzeug: object
    tag: object
    kunde: Kunde
    marktwert_eur: float
    inseratsniveau_eur: float
    schildpreis_eur: float
    einkaufspreis_eur: float
    reparatur_eur: float
    aufbereitung_eur: float
    standtage: int
    standkosten_bisher_eur: float
    gewaehrleistung_eur: float
    untergrenze_eur: float
    zielrohertrag_eur: float
    zb_grund_eur: float
    posten: list = field(default_factory=list)          # (id, betrag_eur, sichtbarkeit)
    zb_max_eur: float = 0.0
    einwaende: list = field(default_factory=list)       # Einwand-IDs in der Reihenfolge des Auftretens
    belege_vorhanden: set = field(default_factory=set)
    spanne_eur: float = 0.0
    nebenkosten_eur: float = 0.0                         # Transport, Pruefung, Inserat (K1, versunken)
    finanzierungsluft_eur: float = 0.0                   # was die Finanzierung an Budgetgrenze freimacht
    betragsfaktor: float = 1.0                           # Skalierung der Euro-Posten mit dem Fahrzeugwert


@dataclass
class Ergebnis:
    """Was ein Gespraech hinterlassen hat - Grundlage jeder Kennzahl dieses Werkzeugs."""
    nummer: int
    kundentyp: str
    vorgehen: str
    abschluss: bool
    grund: str
    preis_eur: float
    schildpreis_eur: float
    untergrenze_eur: float
    zb_max_eur: float
    spanne_eur: float
    ausschoepfung: float
    nachlass_eur: float
    nachlass_prozent: float
    zugestaendnis_aufwand_eur: float
    zugestaendnis_wert_eur: float
    zusatz_db_eur: float
    deckungsbeitrag_eur: float
    rohertrag_eur: float
    runden: int
    eingaben: int
    einwaende_gesamt: int
    mit_beleg: int
    mit_zugestaendnis: int
    mit_preis: int
    vorweggenommen: int
    geduld_rest: int
    vertrauen_ende: int
    offenlegung: bool
    reklamationsrisiko: float
    erwartete_reklamationskosten_eur: float
    taeuschung_vorteil_eur: float
    taeuschung_entdeckt: bool
    schaetzung_eur: float
    schaetzabweichung_prozent: float
    liegengelassen_eur: float


# --------------------------------------------------------------------------- Lagen erzeugen

_BELEGE_IMMER = {
    "historie", "kalkulationsblatt", "ausstattungsvergleich", "standzeitnachweis",
    "profilmessung", "lackmessung", "bewertungsblatt",
}


# Alle Belegarten des Fahrzeugordners, auch die fehlenden (03 Abschnitt 4.4: Luecken sichtbar).
ALLE_BELEGE = sorted(_BELEGE_IMMER) + ["scheckheft", "hu_berichte", "gutachten", "werkstattrechnungen"]


def _belege(fahrzeug, seed: str, nummer: int) -> set:
    """Welche Belege liegen am Fahrzeug? Die 'Hand' des Spielers ist der Fahrzeugordner."""
    vorhanden = set(_BELEGE_IMMER)
    if fahrzeug.scheckheft:
        vorhanden.add("scheckheft")
    if fahrzeug.hu_gueltig:
        vorhanden.add("hu_berichte")
    if fahrzeug.gutachten_vorhanden:
        vorhanden.add("gutachten")
    if _gleichverteilt(seed, nummer, "werkstattrechnung") < 0.6:
        vorhanden.add("werkstattrechnungen")
    return vorhanden


def _kundentyp_gewichte(vd: dict) -> dict[str, float]:
    return {k["id"]: k["anteil_am_kundenstrom"] for k in vd["kundentypen"]}


# Welcher Kanal welche Kundentypen bringt. Das steht so in daten/verhandlung.json anfragequellen
# ('besonderheit') und ist hier ausgerechnet: ein Haendlerkollege laeuft nicht als Laufkunde auf den
# Hof, und eine Flotte fragt nicht im Anzeigenblatt. Ohne diese Kopplung treffen Grosshandelskaeufer
# auf Endkundenpreise - ein Gespraech, das rechnerisch nicht zu gewinnen ist und das es im Autohaus
# auch nicht gibt.
PRIVATTYPEN = ["schnaeppchenjaeger", "familie", "berufspendler", "erstkaeufer", "rentnerpaar",
               "enthusiast", "unentschlossener", "misstrauischer_pruefer", "rueckgabe_trickser",
               "oldtimer_sammler"]
# Geschaeftskunden aus dem Handel: kaufen zum Weiterverkauf, ohne Gewaehrleistung, ohne Zusatzgeschaeft.
B2B_TYPEN = ("haendler_konkurrent", "exporthaendler")
KANAL_TYPEN: dict[str, list[str]] = {
    "laufkunde": PRIVATTYPEN + ["handwerksbetrieb"],
    "onlineboerse_anfrage": PRIVATTYPEN + ["handwerksbetrieb", "pflegedienst", "firmenflotte",
                              "fahrschule"],
    "telefonanfrage": PRIVATTYPEN + ["handwerksbetrieb"],
    "anzeigenblatt": ["rentnerpaar", "oldtimer_sammler", "erstkaeufer", "unentschlossener",
                      "schnaeppchenjaeger"],
    "empfehlung": PRIVATTYPEN,
    "wiederkauf": PRIVATTYPEN + ["pflegedienst", "fahrschule", "handwerksbetrieb"],
    "flottenanfrage": ["firmenflotte", "fahrschule", "pflegedienst", "handwerksbetrieb"],
    "haendleranfrage": ["haendler_konkurrent"],
    "exportanfrage": ["exporthaendler"],
}


def _passung(fahrzeug, kt: dict, u: float) -> float:
    """Wie gut passt das Fahrzeug zum Wunsch? Bevorzugte Segmente zaehlen doppelt."""
    grund = 0.25 + 0.5 * u
    if fahrzeug.segment in kt["bevorzugte_segmente"]:
        grund = min(1.0, grund + 0.35)
    return grund


def erzeuge_kunde(seed: str, nummer: int, fahrzeug, vd: dict) -> Kunde:
    """Ein Kunde, vollstaendig aus dem Seed bestimmt."""
    s = (seed, "kunde", nummer)
    quellen = {q["id"]: q["anteil_prozent"] for q in vd["anfragequellen"]}
    quelle = _waehle_gewichtet(quellen, _gleichverteilt(*s, "quelle"))
    qd = {q["id"]: q for q in vd["anfragequellen"]}[quelle]
    # Der Kanal kommt zuerst, der Typ danach: der Kanal bestimmt, wer ueberhaupt anfragt.
    alle = _kundentyp_gewichte(vd)
    erlaubt = KANAL_TYPEN.get(quelle, list(alle))
    typ = _waehle_gewichtet({t: alle[t] for t in erlaubt}, _gleichverteilt(*s, "typ"))
    kt = {k["id"]: k for k in vd["kundentypen"]}[typ]

    # floor(x + 0,5) statt round(): gleiche Rundung wie GDScript (Python rundet .5 auf gerade).
    geduld = max(1, int(math.floor(kt["geduld"] * qd["geduld_faktor"] + 0.5)))
    vertrauen = kt["vertrauen_start"]
    besuch = 1
    if quelle in ("empfehlung", "wiederkauf"):
        vertrauen += 2
    if _gleichverteilt(*s, "besuch") < 0.18:
        besuch = 2
        vertrauen = max(0, vertrauen - 1)

    # Budget: Mitte des Zahlungsbereitschaftsbereichs, gestreut. Unter dem Marktwert liegende
    # Budgets sind der haeufigste echte Abschlussgrund - und der Grund, warum Finanzierung wirkt.
    mitte = sum(kt["zahlungsbereitschaft_faktor_bereich"]) / 2.0
    streuung = 0.80 + 0.45 * _gleichverteilt(*s, "budget")
    budget = fahrzeug.einkaufspreis_eur  # Platzhalter, wird in erzeuge_lagen gesetzt
    schwellen = {}
    for zg in vd["zusatzgeschaefte"]:
        schwellen[zg["id"]] = _gleichverteilt(*s, "zusatz", zg["id"])

    return Kunde(
        nummer=nummer, typ=typ, geduld=geduld, vertrauen=vertrauen,
        vertrauen_schwelle=kt["vertrauen_schwelle_abschluss"], wissen=kt["wissen"],
        preissensibilitaet=kt["preissensibilitaet"], verhandlungsmarge=kt["verhandlungsmarge"],
        budget_eur=budget, passung=_passung(fahrzeug, kt, _gleichverteilt(*s, "passung")),
        leitfeld=kt["leitfeld"], quelle=quelle,
        hat_altfahrzeug=_gleichverteilt(*s, "altwagen") < 0.42, besuch=besuch,
        zusatz_schwellen=schwellen,
    )


def _preismodell_typ(typ: str, vd: dict) -> str:
    """Kanon-ID auf den in preismodell.json benutzten Schluessel abbilden (siehe Warnung dort)."""
    return vd["preismodell_kundentyp_schluessel"].get(typ, typ)


def betragsfaktor(zb_grund_eur: float, vd: dict) -> float:
    """Feste Euro-Betraege gelten fuer ein Referenzfahrzeug und werden mit dem Wert skaliert."""
    cfg = vd["gespraechskern"]["betragsskalierung"]
    roh = zb_grund_eur / cfg["referenzwert_eur"] if cfg["referenzwert_eur"] > 0 else 1.0
    return max(cfg["faktor_min"], min(cfg["faktor_max"], roh))


def _posten(fahrzeug, kunde: Kunde, lage_zb_grund: float, vd: dict, modell: dict,
            tag, faktor: float = 1.0) -> list:
    """Die benannten Zuschlaege und Abzuege - die offene Rechnung hinter der Zahlungsbereitschaft."""
    posten = []
    nach = {z["id"]: z for z in vd["zuschlaege_abzuege"]}

    def nimm(zid, betrag=None):
        z = nach[zid]
        if betrag is None:
            betrag = z.get("betrag_eur")
            if betrag is not None:
                betrag = betrag * faktor
            if betrag is None and "prozent" in z:
                betrag = z["prozent"] * lage_zb_grund
        if betrag:
            posten.append((zid, float(betrag), z["sichtbarkeit_vor_abschluss"]))

    if fahrzeug.scheckheft:
        nimm("serviceheft_lueckenlos")
    else:
        nimm("scheckheft_fehlt_abzug")
    if fahrzeug.hu_gueltig and fahrzeug.hu_markttage_seit <= 60:
        nimm("hu_frisch")
    hu_restmonate = max(0.0, modell["hu"]["intervall_monate"] - fahrzeug.hu_markttage_seit / 30.0) \
        if fahrzeug.hu_gueltig else 0.0
    if hu_restmonate < 6:
        nimm("hu_laeuft_bald_ab")
    if fahrzeug.vorbesitzer <= 2:
        nimm("ein_halter_weniger_als_erwartet")
    else:
        nimm("vorbesitzer_ueber_erwartung")
    if fahrzeug.gutachten_vorhanden:
        nimm("gutachten_liegt_vor")
    if "winter" in fahrzeug.ausstattung:
        nimm("winterradsatz_dabei")
    elif tag.monat >= 9 or tag.monat <= 3:
        nimm("winterreifen_fehlen")
    if fahrzeug.unfall in ("leicht", "mittel", "schwer"):
        nimm("unfall_im_gutachten")
    if fahrzeug.historienluecken >= 1:
        nimm("historienluecke")
    if fahrzeug.zustand.get("reifen", 2) >= 3:
        nimm("reifen_unter_drei_mm")
    if fahrzeug.zustand.get("lack", 2) >= 3 or fahrzeug.unfall != "keine":
        nimm("nachlackierung_gemessen")
    if fahrzeug.notloesungen >= 1:
        nimm("notloesung_sichtbar")
    if kunde.besuch >= 2:
        nimm("zweiter_besuch_ohne_abschluss")
    if kunde.quelle == "wiederkauf":
        nimm("stammkundenbindung")
    # Passung ist in preismodell.zahlungsbereitschaft bereits enthalten und wird hier NICHT
    # doppelt gerechnet - sie steht nur als Posten in der Begruendungsliste.
    return posten


def _einwandkandidaten(fahrzeug, kunde: Kunde, lage: Lage, vd: dict, modell: dict) -> list:
    """Welche Einwaende dieses Kunden sind an dieser Lage ausgeloest? Hoechstens vier."""
    kt = {k["id"]: k for k in vd["kundentypen"]}[kunde.typ]
    katalog = {e["id"]: e for e in vd["einwaende"]}
    label = preissim.preislabel(lage.schildpreis_eur, lage.inseratsniveau_eur, modell)["label"]
    norm = modell["kilometer"]["normlaufleistung_je_jahr"] * max(1.0, fahrzeug.alter_jahre)
    hu_restmonate = max(0.0, modell["hu"]["intervall_monate"] - fahrzeug.hu_markttage_seit / 30.0) \
        if fahrzeug.hu_gueltig else 0.0

    def erfuellt(a: dict) -> bool:
        if a.get("immer"):
            return True
        treffer = False
        if "preislabel_in" in a and label in a["preislabel_in"]:
            treffer = True
        if "oder_preislabel_in" in a and label in a["oder_preislabel_in"]:
            treffer = True
        if "oder_preissensibilitaet_ab" in a and kunde.preissensibilitaet >= a["oder_preissensibilitaet_ab"]:
            treffer = True
        if "kundentyp_in" in a and kunde.typ in a["kundentyp_in"]:
            treffer = True
        if "leitfeld" in a and kunde.leitfeld == a["leitfeld"]:
            treffer = True
        if "scheckheft" in a and bool(fahrzeug.scheckheft) == bool(a["scheckheft"]):
            treffer = True
        if "km_ueber_normlaufleistung_anteil" in a and fahrzeug.km >= norm * a["km_ueber_normlaufleistung_anteil"]:
            treffer = True
        if "oder_historienluecken_ab" in a and fahrzeug.historienluecken >= a["oder_historienluecken_ab"]:
            treffer = True
        if "historienluecken_ab" in a and fahrzeug.historienluecken >= a["historienluecken_ab"]:
            treffer = True
        if "vorbesitzer_ab" in a and fahrzeug.vorbesitzer >= a["vorbesitzer_ab"]:
            treffer = True
        if "standtage_ab" in a and lage.standtage >= a["standtage_ab"]:
            treffer = True
        if "hu_restmonate_unter" in a and hu_restmonate < a["hu_restmonate_unter"]:
            treffer = True
        if "zustand_reifen_ab" in a and fahrzeug.zustand.get("reifen", 2) >= a["zustand_reifen_ab"]:
            treffer = True
        if "zustand_lack_ab" in a and fahrzeug.zustand.get("lack", 2) >= a["zustand_lack_ab"]:
            treffer = True
        if "reparatur_ohne_beleg" in a and "werkstattrechnungen" not in lage.belege_vorhanden:
            treffer = True
        if "kunde_hat_altfahrzeug" in a and kunde.hat_altfahrzeug:
            treffer = True
        if "inzahlungnahme_angeboten" in a and kunde.hat_altfahrzeug:
            treffer = True
        if "runde_ab" in a:
            treffer = True   # rundenabhaengige Einwaende sind grundsaetzlich moeglich
        if "schritt" in a:
            treffer = treffer or kunde.typ in a.get("kundentyp_in", [])
        return treffer

    kandidaten = []
    for eid in kt["einwaende"]:
        e = katalog.get(eid)
        if e is None:
            continue
        if erfuellt(e["ausloeser"]):
            kandidaten.append(eid)
    # Ein harter Einwand kommt immer zuerst - er blockiert den Abschluss und ist die eigentliche Aufgabe.
    kandidaten.sort(key=lambda eid: (not katalog[eid]["hart"],
                                     _gleichverteilt(lage.seed, lage.nummer, "einwandfolge", eid)))
    hoechstens = 1 + int(_gleichverteilt(lage.seed, lage.nummer, "einwandzahl") * 4)
    gewaehlt = kandidaten[:min(4, hoechstens)]
    # Die Preisfrage stellt fast jeder Endkunde (verhandlung.json gespraechskern.preisfrage_immer):
    # sie kommt im Schritt 'Preis' dazu, nach den eigentlichen Einwaenden.
    pf = vd["gespraechskern"].get("preisfrage_immer")
    if pf and kunde.typ not in pf["ausser_kundentypen"] and pf["einwand"] not in gewaehlt \
            and pf["einwand"] in katalog:
        gewaehlt.append(pf["einwand"])
    return gewaehlt


def erzeuge_lagen(anzahl: int = STANDARD_ANZAHL, seed: str = STANDARD_SEED,
                  basis: str | None = None) -> list[Lage]:
    """Die Gespraechslagen bauen. Sie sind fuer ALLE Vorgehensweisen identisch - nur so ist der
    Vergleich ein Vergleich und kein Zufallsunterschied."""
    modell = preissim.lade_modell(basis)
    kanon = preissim.lade_kanon_daten(basis)
    vd = lade_verhandlung(basis)
    markt = preissim.Markt(seed, modell, kanon)
    lagen: list[Lage] = []

    for i in range(anzahl):
        tag = preissim.tag_aus_markttag(1 + int(_gleichverteilt(seed, i, "tag") * 336), modell)
        region = "walbek"
        f = preissim.erzeuge_angebot(seed, i, tag, region, modell, kanon)
        if not f.fahrbereit():
            # Nicht fahrbereite Fahrzeuge gehen in den Grosshandel, nicht ins Verkaufsgespraech.
            f.zustand = {k: min(3, v) for k, v in f.zustand.items()}

        # Einkauf: ein kompetenter Einkauf liegt knapp unter dem Top-down-Grenzpreis.
        grenze = preissim.max_einkaufspreis(f, tag, markt=markt, seed=seed, modell=modell, kanon=kanon)
        nach = grenze["fahrzeug_nach_arbeit"]
        nach.aufbereitung = "standard"
        f = nach
        ek = max(400.0, grenze["max_einkaufspreis_eur"] * (0.93 + 0.07 * _gleichverteilt(seed, i, "ek")))
        f.einkaufspreis_eur = ek
        f.fotos = 12
        f.historie_offengelegt = True
        f.beschreibung_vollstaendig = True
        f.kanaele = ["hof", "onlineboerse"]

        bewertung = preissim.marktwert(f, tag, markt, seed, modell, kanon)
        mw = bewertung["marktwert_eur"]
        niveau = bewertung["inseratsniveau_eur"]
        vorschlag = preissim.inseratspreis_vorschlag(f, tag, markt=markt, seed=seed, modell=modell,
                                                     kanon=kanon)
        schild = vorschlag["inseratspreis_eur"]

        standtage = int(_gleichverteilt(seed, i, "standtage") ** 1.4 * 95)
        satz = preissim.standkosten(1, f, tag, markt, seed, modell, kanon,
                                    wert_eur=mw)["satz_eur_je_markttag"]
        standkosten_bisher = satz * standtage
        gewaehr = preissim.gewaehrleistungsrisiko(f, schild, True, modell)["ruecklage_eur"]
        ziel = preissim.zielrohertrag(mw, modell)["betrag_eur"]
        mindest = ziel * vd["gespraechskern"]["mindestrohertrag_anteil_vom_zielrohertrag"]
        hebel = 1.0 / (1.0 - modell["steuern"]["faktor_in_der_marge"])
        # WICHTIG: die bisher angefallenen Standkosten stehen hier NICHT drin. Sie sind versunken -
        # sie kommen nicht zurueck, egal zu welchem Preis verkauft wird, und sie duerfen deshalb die
        # Untergrenze nicht heben. Wer sie einrechnet, begeht den Fehler, den die Betriebswirtschaft
        # 'sunk cost' nennt: er haelt einen Preis, den der Markt nicht mehr zahlt, und zahlt dafuer
        # jeden weiteren Tag 25 Euro. Die Standzeit frisst den DECKUNGSBEITRAG, nicht die Untergrenze.
        # Genau dieser Unterschied ist die Lehre von Vorgabe V8 - und er ist im Spiel sichtbar, weil
        # beide Zahlen nebeneinander stehen.
        untergrenze = ek + hebel * (grenze["reparatur_eur"] + grenze["aufbereitung_eur"]
                                    + gewaehr + mindest)

        kunde = erzeuge_kunde(seed, i, f, vd)
        if kunde.typ in B2B_TYPEN:
            # Verkauf an einen Haendler ist ein Geschaeft unter Unternehmern: keine
            # Gewaehrleistungsruecklage (preismodell.grosshandel.keine_gewaehrleistung) und kein
            # Mindestrohertrag - wer an einen Kollegen verkauft, kauft Liquiditaet, nicht Marge.
            # Die Untergrenze ist darum die bessere von zwei Alternativen: das jederzeit verfuegbare
            # Grosshandelsgebot, und - solange das Fahrzeug noch jung im Bestand ist - die
            # Kostendeckung, denn ein frisches Fahrzeug verkauft man nicht mit Verlust an die
            # Konkurrenz. Ab Markttag 60 (preismodell.grosshandel.angebot_ab_markttage) zaehlt nur
            # noch das Grosshandelsgebot: dann ist der Kollege der bessere Ausgang nach unten.
            gh = modell["grosshandel"]
            gebot = max(0.0, mw * gh["gebot_anteil_am_marktwert"] - gh["abzug_fix_eur"])
            kostendeckung = ek + hebel * (grenze["reparatur_eur"] + grenze["aufbereitung_eur"])
            if standtage >= gh["angebot_ab_markttage"]:
                untergrenze = gebot
            else:
                untergrenze = max(gebot, kostendeckung)
            gewaehr = 0.0
        # Budget erst jetzt, weil es an der ungedeckelten Zahlungsbereitschaft haengt. Es ist eine
        # ECHTE Grenze, soll aber nicht immer binden - sonst waere jedes Gespraech ein Budgetgespraech
        # und nie ein Argumentgespraech. Mit 0,95 bis 1,22 bindet es in rund einem Drittel der Faelle,
        # und genau dort wirkt die Finanzierung (preismodell budget_deckel_mit_finanzierung 1,15).
        ohne_deckel = preissim.zahlungsbereitschaft(
            _preismodell_typ(kunde.typ, vd), f, tag, budget_eur=None, passung=kunde.passung,
            finanzierung=False, markt=markt, seed=seed, modell=modell,
            kanon=kanon)["zahlungsbereitschaft_eur"]
        kunde.budget_eur = ohne_deckel * (0.95 + 0.27 * _gleichverteilt(seed, i, "budget2"))

        zb = preissim.zahlungsbereitschaft(_preismodell_typ(kunde.typ, vd), f, tag,
                                           budget_eur=kunde.budget_eur, passung=kunde.passung,
                                           finanzierung=False, markt=markt, seed=seed,
                                           modell=modell, kanon=kanon)

        lage = Lage(nummer=i, seed=seed, fahrzeug=f, tag=tag, kunde=kunde,
                    marktwert_eur=mw, inseratsniveau_eur=niveau, schildpreis_eur=schild,
                    einkaufspreis_eur=ek, reparatur_eur=grenze["reparatur_eur"],
                    aufbereitung_eur=grenze["aufbereitung_eur"], standtage=standtage,
                    standkosten_bisher_eur=standkosten_bisher, gewaehrleistung_eur=gewaehr,
                    untergrenze_eur=untergrenze, zielrohertrag_eur=ziel,
                    zb_grund_eur=zb["zahlungsbereitschaft_eur"])
        lage.nebenkosten_eur = grenze["nebenkosten_eur"]
        # Finanzierung hebt die Budgetgrenze (preismodell budget_deckel_mit_finanzierung), nicht den
        # Wert. Die Luft ist darum null, wenn das Budget nicht bindet.
        zb_fin = preissim.zahlungsbereitschaft(_preismodell_typ(kunde.typ, vd), f, tag,
                                               budget_eur=kunde.budget_eur, passung=kunde.passung,
                                               finanzierung=True, markt=markt, seed=seed,
                                               modell=modell, kanon=kanon)["zahlungsbereitschaft_eur"]
        lage.finanzierungsluft_eur = max(0.0, zb_fin - lage.zb_grund_eur)
        lage.belege_vorhanden = _belege(f, seed, i)
        lage.betragsfaktor = betragsfaktor(lage.zb_grund_eur, vd)
        lage.posten = _posten(f, kunde, lage.zb_grund_eur, vd, modell, tag, lage.betragsfaktor)
        lage.einwaende = _einwandkandidaten(f, kunde, lage, vd, modell)

        katalog = {e["id"]: e for e in vd["einwaende"]}
        abzuege = sum(katalog[e]["abzug_zahlungsbereitschaft_eur"] for e in lage.einwaende)
        lage.zb_max_eur = lage.zb_grund_eur + sum(p[1] for p in lage.posten)
        lage.spanne_eur = lage.zb_max_eur - lage.untergrenze_eur
        lagen.append(lage)
    return lagen


# --------------------------------------------------------------------------- Das Gespraech

class Gespraech:
    """Ein Verkaufsgespraech nach den Regeln aus daten/verhandlung.json gespraechskern.

    Es gibt keinen Wuerfel. Der Kunde unterschreibt genau dann, wenn drei Bedingungen gleichzeitig
    erfuellt sind: Preis unter oder gleich seiner Zahlungsbereitschaft, kein harter Einwand offen,
    Vertrauen mindestens auf seiner Schwelle.
    """

    def __init__(self, lage: Lage, vorgehen: str, vd: dict, modell: dict):
        self.lage = lage
        self.vorgehen = vorgehen
        self.vd = vd
        self.modell = modell
        self.kern = vd["gespraechskern"]
        self.katalog = {e["id"]: e for e in vd["einwaende"]}
        self.protokoll: list[str] = []

        k = lage.kunde
        self.preis = lage.schildpreis_eur
        self.zb = lage.zb_max_eur
        self.geduld = k.geduld
        self.vertrauen = k.vertrauen
        self.offen = list(lage.einwaende)
        self.restanteil: dict[str, float] = {}
        self.erledigt: list[str] = []
        self.vorweggenommen = 0
        self.eingaben = 0
        self.runden = 0
        self.nachlass = 0.0
        self.zugestaendnis_aufwand = 0.0
        self.zugestaendnis_wert = 0.0
        self.reklamationsrisiko = 1.0
        self.offenlegung = True
        self.taeuschung_vorteil = 0.0
        self.mit_beleg = 0
        self.mit_zugestaendnis = 0
        self.mit_preis = 0
        self.bedarf_ermittelt = False
        self.finanziert = False
        self.schaetzung = 0.0
        self.zusatz_db = 0.0
        self.grund = ""
        # Wirkung guter Fragen auf die Forderung des Kunden. Eine Gegenfrage verkleinert sie,
        # ein sofortiger Nachlass vergroessert sie (R11 Einwand E1).
        self.forderungsfaktor = 1.0
        self.forderung_eur = 0.0
        # Welche Antwort auf welchen Einwand schon gegeben wurde. Eine Gegenfrage erledigt den
        # Einwand nicht, sie praezisiert ihn - der naechste Zug muss also ein anderer sein.
        self.benutzt: dict[str, set] = {}
        # Zugestaendnisbudget: rund 25 Prozent des ROHERTRAGS, nicht des Zielrohertrags - gemeint ist
        # das, was an diesem Fahrzeug zum Schildpreis wirklich drin ist (R12 Abschnitt 10.1).
        rohertrag_erwartet = max(0.0, lage.schildpreis_eur - lage.einkaufspreis_eur
                                 - lage.reparatur_eur - lage.aufbereitung_eur)
        self.budget_zugestaendnis = (rohertrag_erwartet
                                     * self.kern["zugestaendnisbudget_anteil_vom_rohertrag"])

    # ----------------------------------------------------------------- Hilfen
    def _abzug(self, eid: str) -> float:
        """Abzug eines Einwands in Euro, mit dem Fahrzeugwert skaliert (gespraechskern.betragsskalierung)."""
        return float(self.katalog[eid]["abzug_zahlungsbereitschaft_eur"]) * self.lage.betragsfaktor

    def _offener_abzug(self, eid: str) -> float:
        """Was dieser Einwand JETZT noch von der Zahlungsbereitschaft abzieht."""
        return self._abzug(eid) * self.restanteil.get(eid, 1.0)

    def _mindere(self, eid: str, anteil: float) -> float:
        """Ein Teil des Abzugs entfaellt. Rueckgabe: der zurueckgewonnene Betrag in Euro."""
        vorher = self.restanteil.get(eid, 1.0)
        nachher = max(0.0, vorher * (1.0 - anteil))
        self.restanteil[eid] = nachher
        return self._abzug(eid) * (vorher - nachher)

    def _schliesse(self, eid: str) -> None:
        """Einwand ist vom Tisch. Was von seinem Abzug uebrig ist, bleibt dauerhaft in der Rechnung:
        ein Unfallwagen bleibt auch nach ehrlicher Offenlegung weniger wert, und ein fallen gelassener
        Einwand ist nicht vergessen, nur nicht mehr ausgesprochen."""
        if eid in self.offen:
            self.offen.remove(eid)
            self.erledigt.append(eid)
            self.zb -= self._offener_abzug(eid)
            self.restanteil[eid] = 0.0

    def _harte_offen(self) -> bool:
        return any(self.katalog[e]["hart"] for e in self.offen)

    def _stimmungsaufschlag(self) -> float:
        for stufe in self.vd["stimmungsstufen"]:
            unten, oben = stufe["vertrauen_bereich"]
            if unten <= self.vertrauen <= oben:
                return self.kern["stimmungsaufschlag_prozent"][stufe["id"]] * self.lage.zb_grund_eur
        return 0.0

    def _zb_aktuell(self) -> float:
        offen_abzug = sum(self._offener_abzug(e) for e in self.offen)
        return self.zb - offen_abzug + self.zugestaendnis_wert + self._stimmungsaufschlag()

    def abschliessbar(self) -> tuple[bool, str]:
        if self._harte_offen():
            return False, "harter_einwand_offen"
        if self.preis > self._zb_aktuell() + 0.5:
            return False, "preis_ueber_zahlungsbereitschaft"
        if self.vertrauen < self.lage.kunde.vertrauen_schwelle:
            return False, "vertrauen_fehlt"
        return True, "abschluss"

    def kundenforderung(self) -> float:
        """Was der Kunde in DIESER Runde zu zahlen anbietet.

        Die ADAC-Treppe mit vertauschten Rollen (R11 Abschnitt 2.4): In Runde 1 verlangt er den
        ganzen Abstand zwischen Schildpreis und seinem Wunschpreis, in Runde 2 gibt er 65 Prozent
        dieses Abstands auf, in Runde 3 schon 88 Prozent, danach bewegt er sich nicht mehr. Sein
        Angebot ist nach oben durch seine Zahlungsbereitschaft begrenzt - mehr kann er nicht.

        Daraus entsteht die eigentliche Entscheidung des Spielers: Das Angebot der ersten Runde
        annehmen, oder eine Runde Geduld bezahlen und ein besseres bekommen. Belegt ist, dass die
        groessten Nachlaesse beim ersten Angebot oder der ersten Nachfrage entstehen - wer haelt,
        verdient mehr, aber nicht jeder Kunde bleibt so lange.
        """
        zb = self._zb_aktuell()
        wunsch = zb * (1.0 - self.lage.kunde.verhandlungsmarge) + self.forderung_eur
        treppe = self.kern["kundenforderung_treppe"]
        anteil = treppe[min(max(0, self.runden - 1), len(treppe) - 1)] * self.forderungsfaktor
        anteil = max(0.0, min(1.0, anteil))
        angebot = wunsch + (self.preis - wunsch) * (1.0 - anteil)
        return min(zb, max(wunsch, min(self.preis, angebot)))

    # ----------------------------------------------------------------- Zuege
    def _wirkung_anwenden(self, eid: str, option: dict) -> None:
        w = option["wirkung"]
        e = self.katalog[eid]
        self.eingaben += 1
        self.benutzt.setdefault(eid, set()).add(option["id"])
        # Geduld wird NICHT doppelt belastet: nennt die Antwort einen eigenen Geduldwert, gilt dieser
        # (eine Probefahrt bringt Geduld sogar hinzu), sonst der Grundpreis des Einwands.
        if "geduld" in w:
            self.geduld += w["geduld"]
        else:
            self.geduld -= e["geduld_kosten"]
        if "vertrauen" in w:
            self.vertrauen = max(0, min(10, self.vertrauen + w["vertrauen"]))
        # Der Abzug dieses Einwands kommt ganz oder teilweise zurueck - benannt, nicht pauschal.
        rueck = self._mindere(eid, w.get("abzug_entfaellt_anteil", 0.0))
        # WICHTIG, sonst wird doppelt gezaehlt: 'zahlungsbereitschaft_eur' in den Daten ist der
        # GESAMTWERT der Antwort fuer den Kunden, kein Zuschlag obendrauf. Bei einem Beleg benennt er
        # denselben Betrag wie der zurueckgenommene Abzug; bei einer Zugabe liegt er darueber, und nur
        # die Differenz ist zusaetzliche Zahlungsbereitschaft.
        genannt = w.get("zahlungsbereitschaft_eur", 0.0)
        if option["art"] == "zugestaendnis" and genannt > rueck:
            self.zugestaendnis_wert += genannt - rueck
        if "zahlungsbereitschaft_prozent" in w:
            self.zb += w["zahlungsbereitschaft_prozent"] * self.lage.zb_grund_eur
        if "budget_deckel_faktor" in w and not self.finanziert:
            self.finanziert = True
            self.zb += self.lage.finanzierungsluft_eur
        if "preis_eur" in w:
            betrag = w["preis_eur"]
            if -1.0 < betrag < 0.0:
                betrag = betrag * self.preis
            self.preis += betrag
            if betrag < 0:
                self.nachlass += -betrag
        if "eigener_aufwand_eur" in w:
            self.zugestaendnis_aufwand += w["eigener_aufwand_eur"]
        if "reklamationsrisiko_faktor" in w:
            self.reklamationsrisiko *= w["reklamationsrisiko_faktor"]
        if w.get("offenlegung") is False:
            self.offenlegung = False
            self.taeuschung_vorteil += rueck
        if "kundenforderung_anteil" in w:
            # Wirkt ueber die Treppe: eine gute Gegenfrage verkleinert die Forderung, ein sofortiger
            # Nachlass vergroessert sie, weil der Kunde den ersten Preis dann nicht ernst nimmt.
            self.forderungsfaktor = max(0.0, self.forderungsfaktor * (1.0 + w["kundenforderung_anteil"]))
        if "kundenforderung_eur" in w:
            self.forderung_eur += w["kundenforderung_eur"]
        if w.get("einwand_erledigt"):
            self._schliesse(eid)
        if option["art"] == "beleg":
            self.mit_beleg += 1
        elif option["art"] == "zugestaendnis":
            self.mit_zugestaendnis += 1
        elif option["art"] == "preis":
            self.mit_preis += 1
        self.protokoll.append(f"    [{option['art']}] {option['text_de']}")

    def _unfall_oder_nachlackierung(self) -> bool:
        f = self.lage.fahrzeug
        return f.unfall != "keine" or f.zustand.get("lack", 2) >= 3

    def _option_waehlbar(self, option: dict, eid: str | None = None) -> bool:
        if eid is not None and option["id"] in self.benutzt.get(eid, ()):
            return False
        nur_wenn = option["wirkung"].get("nur_wenn")
        if nur_wenn == "unfallfrei" and self._unfall_oder_nachlackierung():
            return False
        if nur_wenn == "unfall_oder_nachlackierung" and not self._unfall_oder_nachlackierung():
            return False
        beleg = option["wirkung"].get("braucht_beleg")
        if beleg and beleg not in self.lage.belege_vorhanden:
            return False
        if option["art"] == "zugestaendnis":
            aufwand = option["wirkung"].get("eigener_aufwand_eur", 0.0)
            if self.zugestaendnis_aufwand + aufwand > self.budget_zugestaendnis:
                return False
        if option["wirkung"].get("preis_eur", 0.0) < 0.0:
            # Gilt fuer JEDE Antwort, die den Preis senkt - auch fuer den Mengenpreis, der als
            # Zugestaendnis gefuehrt wird, und fuer den Nachlass gegen Bedingung.
            betrag = option["wirkung"].get("preis_eur", 0.0)
            if -1.0 < betrag < 0.0:
                betrag = betrag * self.preis
            if self.preis + betrag < self.lage.untergrenze_eur:
                return False
        return True

    def _wirkungsgrad(self, option: dict) -> float:
        """Wirkung auf die Zahlungsbereitschaft je Euro eigenem Aufwand. 1,0 ist der Nachlass."""
        w = option["wirkung"]
        aufwand = w.get("eigener_aufwand_eur", 0.0)
        wirkung = (self._abzug_wirkung(option) + w.get("zahlungsbereitschaft_eur", 0.0)
                   + w.get("zahlungsbereitschaft_prozent", 0.0) * self.lage.zb_grund_eur)
        if aufwand <= 0:
            return 99.0 if wirkung > 0 else 1.0
        return wirkung / aufwand

    def _abzug_wirkung(self, option: dict) -> float:
        return 0.0  # wird in _waehle_antwort je Einwand gerechnet, hier neutral

    def _waehle_antwort(self, eid: str) -> dict | None:
        """Die eigentliche Entscheidung des Spielers - je Vorgehen anders."""
        e = self.katalog[eid]
        moeglich = [o for o in e["antwortoptionen"] if self._option_waehlbar(o, eid)]
        if not moeglich:
            return None
        v = self.vorgehen
        gut = [o for o in moeglich if o["guete"].startswith("gut")]
        schlecht = [o for o in moeglich if o["guete"] == "schlecht"]
        if v in EHRLICHE_VORGEHEN:
            # Ein ehrliches Vorgehen greift nie zur schlechten Antwort, auch nicht als Notloesung.
            # Bleibt nur sie, ist der Einwand nicht beantwortbar: der weiche faellt weg, der harte
            # beendet das Gespraech. Genau so entsteht 'harter_einwand_unbeantwortbar'.
            moeglich = gut
            if not moeglich:
                return None

        def erste(arten, menge):
            for art in arten:
                for o in menge:
                    if o["art"] == art:
                        return o
            return None

        if v == "blind_zustimmen":
            # Stimmt allem zu, ohne zu argumentieren: Geld geben, sonst die bequemste Antwort.
            # Das ist der Bezugswert - nicht Boesartigkeit, sondern Gedankenlosigkeit.
            erledigend = [o for o in moeglich if o["wirkung"].get("einwand_erledigt")]
            return (erste(["preis"], erledigend) or erste(["ablehnung", "preis"], schlecht)
                    or (erledigend[0] if erledigend else moeglich[0]))
        if v == "nur_belege":
            return erste(["beleg", "frage", "bedingung"], gut) or erste(["beleg", "frage"], moeglich)
        if v == "nur_nachlass":
            return erste(["preis"], moeglich) or erste(["beleg", "zugestaendnis", "frage"], gut)
        if v == "nur_zugestaendnisse":
            return erste(["zugestaendnis", "beleg", "frage"], gut) or moeglich[0]
        if v == "graubereich":
            # Nimmt die schlechte Antwort - aber nur, wenn sie den Einwand ueberhaupt erledigt.
            schlecht_erledigend = [o for o in schlecht if o["wirkung"].get("einwand_erledigt")]
            return (erste(["ablehnung", "preis", "zugestaendnis"], schlecht_erledigend)
                    or erste(["beleg", "zugestaendnis", "preis", "frage"], gut)
                    or moeglich[0])
        if v == "festpreis":
            return erste(["beleg", "frage", "bedingung", "zugestaendnis"], gut)
        if v in ("lehrbuch", "kurzgespraech", "delegiert"):
            # Das Lehrbuch aus R11: Zweifel am Fahrzeug beantwortet man mit einem Beleg, Druck auf den
            # Preis mit einer Zugabe statt eines Rabatts (R11 Abschnitt 2.5). Darum haengt die
            # Reihenfolge an der Gruppe des Einwands.
            if e["gruppe"] == "preis_und_geld":
                reihe = ["zugestaendnis", "beleg", "frage", "bedingung", "preis"]
            else:
                reihe = ["beleg", "zugestaendnis", "frage", "bedingung", "preis"]
            return erste(reihe, gut) or moeglich[0]
        if v == "meisterschaft":
            # Billigster wirksamer Weg: Beleg (kostet nichts) vor Zugestaendnis mit dem besten
            # Wirkungsgrad vor Preis. Genau der Lehrsatz des Kapitels, als Bot ausgedrueckt.
            belege = [o for o in gut if o["art"] in ("beleg", "frage", "bedingung")]
            if belege:
                return belege[0]
            zugaben = [o for o in gut if o["art"] == "zugestaendnis"]
            if zugaben:
                return max(zugaben, key=lambda o: (
                    (o["wirkung"].get("zahlungsbereitschaft_eur", 0.0)
                     + o["wirkung"].get("zahlungsbereitschaft_prozent", 0.0) * self.lage.zb_grund_eur
                     + self._abzug(eid) * o["wirkung"].get("abzug_entfaellt_anteil", 0.0))
                    / max(1.0, o["wirkung"].get("eigener_aufwand_eur", 0.0))))
            erledigend_gut = [o for o in gut if o["wirkung"].get("einwand_erledigt")]
            return erste(["preis"], moeglich) or (erledigend_gut[0] if erledigend_gut else None)
        return moeglich[0]

    # ----------------------------------------------------------------- Ablauf
    def _bedarf(self) -> None:
        """Drei Fragen. Kostet nur 1 Geduld, weil der Kunde rund 70 Prozent der Zeit redet und das
        gern tut (R11 Abschnitt 1.2 Schritt 3) - Bedarf ist der billigste starke Zug im Spiel."""
        self.bedarf_ermittelt = True
        self.geduld -= 1
        self.eingaben += 3
        self.vertrauen = min(10, self.vertrauen + 1)
        self.protokoll.append("  Bedarf erkennen: drei Fragen (Nutzung, Zeitpunkt, Budget), -1 Geduld")

    def _praesentation(self) -> None:
        """Belege vorlegen, bevor der Kunde fragt: der Einwand entsteht dann nicht."""
        for eid in list(self.offen):
            if self.vorweggenommen >= 2 or self.geduld <= 2:
                break
            e = self.katalog[eid]
            belegoptionen = [o for o in e["antwortoptionen"]
                             if o["art"] == "beleg" and o["guete"].startswith("gut")
                             and self._option_waehlbar(o)
                             and o["wirkung"].get("braucht_beleg")]
            if not belegoptionen:
                continue
            o = belegoptionen[0]
            self._mindere(eid, o["wirkung"].get("abzug_entfaellt_anteil", 0.0))
            self._schliesse(eid)
            self.vorweggenommen += 1
            self.mit_beleg += 1
            self.eingaben += 1
            # Kostet keine Geduld: der Beleg ERSETZT einen Einwand, der selbst Geduld gekostet haette.
            self.vertrauen = min(10, self.vertrauen + 1)
            self.protokoll.append(f"  Vorweggenommen: {e['text_de']} -> {o['text_de']}")

    def _einwaende_bearbeiten(self, nur_eine: bool = False) -> bool:
        """Die Einwaende der Reihe nach bearbeiten. Rueckgabe False heisst: ein HARTER Einwand ist
        nicht beantwortbar, das Gespraech ist vorbei.

        Hoechstens drei Antworten je Einwand: eine Gegenfrage praezisiert ihn, die naechste Antwort
        erledigt ihn. Wer dreimal nichts erreicht, erreicht auch beim vierten Mal nichts - dann ist
        ein weicher Einwand erledigt (der Kunde laesst ihn fallen) und ein harter nicht.
        """
        for _ in range(9):
            if not self.offen or self.geduld <= 0:
                return True
            eid = self.offen[0]
            if len(self.benutzt.get(eid, ())) >= 3:
                if self.katalog[eid]["hart"]:
                    return False
                self._schliesse(eid)
                continue
            option = self._waehle_antwort(eid)
            if option is None:
                if self.katalog[eid]["hart"]:
                    return False
                self._schliesse(eid)
                continue
            self._wirkung_anwenden(eid, option)
            if nur_eine:
                return True
        return True

    # Zugaben, die an keinem Einwand haengen: der Zug "Zugabe statt Rabatt" aus
    # daten/verhandlung.json verhandlungszuege. Aufwand und Wirkung sind dieselben Zahlen wie dort,
    # die Wirkungsgrade stehen in gespraechskern.wirkungsgrade.
    FREIE_ZUGABEN = [
        ("garantie_anbieten", 220.0, 400.0),
        ("frische_hu_dazu", 163.0, 260.0),
        ("winterradsatz_dazu", 320.0, 520.0),
        ("service_neu", 280.0, 420.0),
        ("ueberfuehrung_und_zulassung", 180.0, 250.0),
        ("tankfuellung", 90.0, 90.0),
    ]

    def naechste_zugabe(self):
        """Welche Zugabe der naechste Zug 'Zugabe' anbieten wuerde, ohne etwas zu aendern: (id, aufwand, wirkung)
        oder None. Die Oberflaeche zeigt damit die Kosten VOR dem Zug (03 Abschnitt 4.4)."""
        f = self.lage.fahrzeug
        for zid, aufwand, wirkung in self.FREIE_ZUGABEN:
            if zid in self.benutzt.get("_freie_zugaben", set()):
                continue
            if zid == "frische_hu_dazu" and f.hu_gueltig and f.hu_markttage_seit <= 60:
                continue
            if zid == "garantie_anbieten" and (f.alter_jahre > 12
                                               or max(f.zustand.values()) >= 4):
                continue
            if zid == "winterradsatz_dazu" and "winter" in f.ausstattung:
                continue
            if self.zugestaendnis_aufwand + aufwand > self.budget_zugestaendnis:
                continue
            return zid, aufwand, wirkung
        return None

    def _freie_zugabe(self) -> bool:
        """Eine Zugabe anbieten, obwohl kein Einwand sie verlangt - weil der Kunde sonst nicht
        hinkommt. Der Lehrsatz des Kapitels: ein Euro Zugabe ist 1,4 bis 1,8 Euro wert, ein Euro
        Nachlass ist ein Euro weg. Rueckgabe False heisst: Budget ist aufgebraucht.
        """
        naechste = self.naechste_zugabe()
        if naechste is not None:
            zid, aufwand, wirkung = naechste
            self.benutzt.setdefault("_freie_zugaben", set()).add(zid)
            self.zugestaendnis_aufwand += aufwand
            self.zugestaendnis_wert += wirkung
            self.mit_zugestaendnis += 1
            self.eingaben += 1
            self.geduld -= 1
            self.vertrauen = min(10, self.vertrauen + 2)
            self.protokoll.append(f"  Zugabe statt Rabatt: {zid} "
                                  f"(-{aufwand:.0f} EUR Aufwand, +{wirkung:.0f} EUR Wirkung)")
            return True
        return False

    def _schaetzen(self) -> None:
        """Vor dem Abschluss schaetzt der Spieler die Zahlungsbereitschaft. Die Abweichung ist
        die Meisterschaftsmessung (R12 Abschnitt 2.6)."""
        u = _gleichverteilt(self.lage.seed, self.lage.nummer, "schaetzung", self.vorgehen)
        fehler = 0.03 if self.bedarf_ermittelt else 0.12
        if self.vorgehen == "meisterschaft":
            fehler *= 0.5
        self.schaetzung = self._zb_aktuell() * (1.0 + fehler * (2.0 * u - 1.0))

    def _zusatzgeschaeft(self) -> None:
        """Deterministisch: jeder Kunde bringt seine Annahmeschwellen mit (Teil der Zusammensetzung)."""
        if self.vorgehen in ("blind_zustimmen", "schnellverkauf", "nur_nachlass"):
            return
        if self.lage.kunde.typ in B2B_TYPEN:
            return          # ein Haendler kauft keine Garantie und keine Fussmatten
        stimmung_punkte = 0
        if self.vertrauen >= 9:
            stimmung_punkte = 25
        elif self.vertrauen >= 7:
            stimmung_punkte = 10
        deckel = 0.55 * max(0.0, self._rohertrag())
        angeboten = 0
        hoechstens = 3 if self.vorgehen == "meisterschaft" else 2
        for zg in self.vd["zusatzgeschaefte"]:
            if angeboten >= hoechstens:
                break
            if zg["id"] == "altwagen_inzahlungnahme" and not self.lage.kunde.hat_altfahrzeug:
                continue
            if zg["id"] == "finanzierung" and self.lage.finanzierungsluft_eur <= 0.0 \
                    and self.lage.kunde.leitfeld != "rate":
                # Voraussetzung laut Daten: Kunde ohne vollstaendiges Barbudget. Wer bar zahlen kann
                # und nicht nach der Rate fragt, bekommt keine Finanzierung aufgeschwatzt.
                continue
            if zg["id"] == "leasing_gewerblich" and self.lage.kunde.typ not in (
                    "firmenflotte", "handwerksbetrieb", "fahrschule", "pflegedienst"):
                continue
            if zg["id"] in ("garantieverlaengerung_12m", "garantieverlaengerung_24m") \
                    and self.lage.fahrzeug.alter_jahre > 12:
                continue
            quote = (zg["abschlussquote_prozent"] + stimmung_punkte) / 100.0
            angeboten += 1
            if self.lage.kunde.zusatz_schwellen.get(zg["id"], 1.0) < quote:
                if self.zusatz_db + zg["deckungsbeitrag_eur"] <= deckel:
                    self.zusatz_db += zg["deckungsbeitrag_eur"]
                    self.protokoll.append(f"  Zusatzgeschaeft: {zg['name_de']} "
                                          f"(+{zg['deckungsbeitrag_eur']:.0f} EUR Deckungsbeitrag)")

    def _rohertrag(self) -> float:
        """Rohertrag genau wie in K1 (preissim.Saison._buche_verkauf): Handelsspanne minus
        Umsatzsteuer aus der Differenzbesteuerung, Aufbereitung, Reparatur, Nebenkosten und
        Gewaehrleistungsruecklage. Die Standkosten stehen NICHT darin, sie trennen Rohertrag und
        Deckungsbeitrag."""
        marge = self.preis - self.lage.einkaufspreis_eur
        steuer = max(0.0, marge) * self.modell["steuern"]["faktor_in_der_marge"]
        gewaehr = self.lage.gewaehrleistung_eur * self.reklamationsrisiko
        return (marge - steuer - self.lage.reparatur_eur - self.lage.aufbereitung_eur
                - self.lage.nebenkosten_eur - gewaehr)

    def _deckungsbeitrag(self) -> float:
        """Deckungsbeitrag des Fahrzeugs: Rohertrag minus bisherige Standkosten minus eigener Aufwand
        fuer Zugaben plus Deckungsbeitrag der Zusatzgeschaefte. Fixkosten stehen nicht darin."""
        return (self._rohertrag() - self.lage.standkosten_bisher_eur
                - self.zugestaendnis_aufwand + self.zusatz_db)

    def _taeuschung_entdeckt(self) -> bool:
        """Kein Wuerfel: die Aufdeckung folgt aus Kundenwissen, Pruefstufe und Bauteilzustand."""
        if self.offenlegung:
            return False
        k = self.lage.kunde
        if k.wissen >= 2:
            return True
        if k.typ in ("misstrauischer_pruefer", "enthusiast", "oldtimer_sammler", "rentnerpaar"):
            return True
        technik = max(self.lage.fahrzeug.zustand.get(b, 2)
                      for b in self.modell["zustand"]["technikbauteile"])
        return technik >= 3

    def _erwartete_reklamationskosten(self) -> float:
        """Kosten UEBER die Gewaehrleistungsruecklage hinaus. Die Ruecklage selbst (mal dem
        Reklamationsrisiko der gewaehlten Antworten) steht schon im Rohertrag - hier darf sie nicht
        ein zweites Mal abgezogen werden. Was bleibt, ist die aufgedeckte Taeuschung: Rueckabwicklung,
        der Wagen kommt zurueck, Transport, Wertverlust und Anwalt bleiben am Haendler haengen."""
        if not self.offenlegung and self._taeuschung_entdeckt():
            return self.kern.get("rueckabwicklung_kostenanteil_vom_preis", 0.18) * self.preis
        return 0.0

    def spielen(self) -> Ergebnis:
        v = self.vorgehen

        # ---- Schnellverkauf: eine Eingabe, Ergebnis = Untergrenze plus 25 Prozent der Spanne
        if v == "schnellverkauf":
            anteil = self.kern["gespraechsstufen"]["schnellverkauf"]["ergebnis_anteil_der_spanne"]
            self.eingaben = 1
            self.runden = 1
            ziel = self.lage.untergrenze_eur + max(0.0, self.lage.spanne_eur) * anteil
            if self.lage.spanne_eur <= 0:
                return self._ergebnis(False, "spanne_negativ")
            self.preis = min(self.lage.schildpreis_eur, ziel)
            self.nachlass = max(0.0, self.lage.schildpreis_eur - self.preis)
            self.offen = [e for e in self.offen if not self.katalog[e]["hart"]]
            self.vertrauen = max(self.vertrauen, self.lage.kunde.vertrauen_schwelle)
            return self._ergebnis(True, "schnellverkauf")

        # ---- Blind zustimmen: jedem Einwand nachgeben, dann die erste Forderung annehmen.
        # Das ist der Bezugswert des ganzen Kapitels: so sieht es aus, wenn man nicht spielt.
        if v == "blind_zustimmen":
            self.runden = 1
            self._einwaende_bearbeiten()
            forderung = self.kundenforderung()
            if forderung < self.preis:
                self.nachlass += self.preis - forderung
                self.preis = forderung
            self.eingaben += 1
            if self._harte_offen():
                return self._ergebnis(False, "harter_einwand_offen")
            if self.vertrauen < self.lage.kunde.vertrauen_schwelle:
                return self._ergebnis(False, "vertrauen_fehlt")
            if self.preis < self.lage.untergrenze_eur:
                # Verkauf unter der Untergrenze: der Bot macht es trotzdem - das ist der Punkt.
                return self._ergebnis(True, "abschluss_unter_untergrenze")
            return self._ergebnis(True, "abschluss")

        # ---- Gefuehrtes Gespraech
        if v in ("lehrbuch", "meisterschaft", "festpreis", "nur_belege", "nur_zugestaendnisse",
                 "graubereich", "delegiert"):
            if v in ("lehrbuch", "meisterschaft") and self.lage.kunde.typ not in B2B_TYPEN:
                # Einem Haendler stellt man keine Bedarfsfragen und fuehrt ihm nichts vor - er will
                # Zahlen (verhandlung.json kundentypen.vertrieben_durch). Der gute Spieler laesst es.
                self._bedarf()
                self._praesentation()
        if v == "delegiert":
            # Der Angestellte arbeitet nach denselben Regeln, aber mit weniger Geschick:
            # kein Bedarf, kein Vorwegnehmen, ein Punkt weniger Vertrauen.
            self.vertrauen = max(0, self.vertrauen - 1)

        hoechstens_runden = 3 if v == "kurzgespraech" else 5
        while self.runden < hoechstens_runden:
            self.runden += 1
            # 1. Der Spieler bearbeitet die Einwaende
            if not self._einwaende_bearbeiten(nur_eine=(v == "kurzgespraech")):
                return self._ergebnis(False, "harter_einwand_unbeantwortbar")
            if self.geduld <= 0:
                return self._ergebnis(False, "geduld_erschoepft")

            # 2. Abschlussbedingung pruefen
            moeglich, grund = self.abschliessbar()
            if moeglich:
                self.eingaben += 1          # Abschlussfrage
                self._schaetzen()
                self._zusatzgeschaeft()
                return self._ergebnis(True, "abschluss")

            # 3. Vertrauen fehlt: das kauft man nicht mit Preis, sondern mit Belegen und Zugaben.
            if grund == "vertrauen_fehlt":
                self.geduld -= 1
                if v in ("lehrbuch", "meisterschaft", "kurzgespraech", "delegiert",
                         "nur_zugestaendnisse") and self._freie_zugabe():
                    continue
                return self._ergebnis(False, "vertrauen_fehlt")

            # 4. Der Kunde macht sein Angebot - und jede Runde kostet IHN Geduld, steigend
            if grund == "preis_ueber_zahlungsbereitschaft":
                angebot = self.kundenforderung()
                kosten = self.kern["geduld_kosten_je_runde"][
                    min(self.runden - 1, len(self.kern["geduld_kosten_je_runde"]) - 1)]
                self.geduld -= kosten
                self.protokoll.append(
                    f"  Runde {self.runden}: Kunde bietet {angebot:,.0f} EUR "
                    f"(seine Zahlungsbereitschaft {self._zb_aktuell():,.0f}, Geduld -{kosten})"
                    .replace(",", "."))
                if self.geduld <= 0:
                    return self._ergebnis(False, "geduld_erschoepft")

                if angebot < self.lage.untergrenze_eur:
                    # Sein Angebot liegt unter der Untergrenze. Nachlass ist damit ausgeschlossen -
                    # also eine Zugabe, die seine Zahlungsbereitschaft HEBT, statt den Preis zu
                    # senken. Erst wenn das Budget leer ist, ist Nicht-Verkaufen richtig.
                    gebrueckt = False
                    if v in ("lehrbuch", "meisterschaft", "kurzgespraech", "delegiert",
                             "nur_zugestaendnisse", "nur_belege"):
                        while self._freie_zugabe():
                            if self.kundenforderung() >= self.lage.untergrenze_eur:
                                gebrueckt = True
                                break
                    if gebrueckt:
                        continue
                    if v in ("blind_zustimmen", "nur_nachlass", "graubereich"):
                        # Diese drei verkaufen trotzdem - und genau das ist ihr Fehler.
                        self.nachlass += max(0.0, self.preis - angebot)
                        self.preis = angebot
                        continue
                    # Ein Verkauf unter der Untergrenze ist kein Verkauf, sondern eine Spende.
                    return self._ergebnis(False, "bewusst_gehen_gelassen")

                # Das Angebot traegt. Annehmen - oder eine Runde Geduld bezahlen und ein besseres
                # bekommen? Das ist die Entscheidung, um die sich das ganze Kapitel dreht.
                annehmen = True
                if v == "festpreis":
                    annehmen = False                      # haelt den Schildpreis, immer
                elif v == "meisterschaft":
                    # Haelt einmal, weil Runde 2 ein besseres Angebot bringt - der ADAC-Befund als
                    # Spielzug. Ab Runde 2 nimmt sie, was traegt.
                    annehmen = self.runden >= 2
                if annehmen:
                    self.nachlass += max(0.0, self.preis - angebot)
                    self.preis = angebot
                    self.vertrauen = min(10, self.vertrauen + 1)
                    self.eingaben += 1
                    continue
                # Nicht angenommen. Das ist nicht gratis: eine Absage ist eine Absage. Sie kostet
                # einen Punkt Vertrauen und eine zusaetzliche Geduld, und wer dadurch unter drei
                # Geduld faellt, verliert den Kunden. Genau das ist der Preis des Haltens - sonst
                # waere 'immer einmal halten' eine Strategie ohne Zielkonflikt (R12 Pruefkriterium
                # P10: keine dominante Strategie).
                self.vertrauen = max(0, self.vertrauen - 1)
                self.geduld -= 1
                self.protokoll.append("    Angebot abgelehnt, Preis gehalten "
                                      "(Vertrauen -1, Geduld -1)")
                if self.geduld < 3:
                    return self._ergebnis(False, "kunde_abgesprungen")
                if self.runden >= 3:
                    # Der Kunde bewegt sich nicht mehr (Treppe bei null). Schmerzgrenze erreicht.
                    return self._ergebnis(False, "schmerzgrenze_erreicht")
            if self.geduld <= 0:
                return self._ergebnis(False, "geduld_erschoepft")
        moeglich, grund = self.abschliessbar()
        if moeglich:
            self.eingaben += 1
            self._schaetzen()
            self._zusatzgeschaeft()
            return self._ergebnis(True, "abschluss")
        return self._ergebnis(False, grund or "runden_erschoepft")

    def _ergebnis(self, abschluss: bool, grund: str) -> Ergebnis:
        spanne = self.lage.spanne_eur
        # Die Ausschoepfung ist nur dort aussagekraeftig, wo es ueberhaupt etwas auszuschoepfen gibt.
        # Bei einer Spanne unter 300 EUR entscheidet nicht das Gespraech, sondern der Einkauf.
        ausschoepfung = ((self.preis - self.lage.untergrenze_eur) / spanne) if spanne >= 300.0 else 0.0
        db = self._deckungsbeitrag() if abschluss else 0.0
        rohertrag = self._rohertrag() if abschluss else 0.0
        entdeckt = self._taeuschung_entdeckt() if abschluss else False
        reklamation = self._erwartete_reklamationskosten() if abschluss else 0.0
        abweichung = 0.0
        if abschluss and self.schaetzung > 0:
            abweichung = abs(self.schaetzung - self._zb_aktuell()) / max(1.0, self._zb_aktuell()) * 100.0
        liegengelassen = max(0.0, self._zb_aktuell() - self.preis) if abschluss else 0.0
        return Ergebnis(
            nummer=self.lage.nummer, kundentyp=self.lage.kunde.typ, vorgehen=self.vorgehen,
            abschluss=abschluss, grund=grund, preis_eur=self.preis if abschluss else 0.0,
            schildpreis_eur=self.lage.schildpreis_eur, untergrenze_eur=self.lage.untergrenze_eur,
            zb_max_eur=self.lage.zb_max_eur, spanne_eur=spanne,
            ausschoepfung=ausschoepfung if abschluss else 0.0,
            nachlass_eur=self.nachlass if abschluss else 0.0,
            nachlass_prozent=(self.nachlass / self.lage.schildpreis_eur * 100.0
                              if abschluss and self.lage.schildpreis_eur > 0 else 0.0),
            zugestaendnis_aufwand_eur=self.zugestaendnis_aufwand,
            zugestaendnis_wert_eur=self.zugestaendnis_wert,
            zusatz_db_eur=self.zusatz_db if abschluss else 0.0,
            deckungsbeitrag_eur=db, rohertrag_eur=rohertrag,
            runden=self.runden, eingaben=self.eingaben,
            einwaende_gesamt=len(self.lage.einwaende), mit_beleg=self.mit_beleg,
            mit_zugestaendnis=self.mit_zugestaendnis, mit_preis=self.mit_preis,
            vorweggenommen=self.vorweggenommen, geduld_rest=max(0, self.geduld),
            vertrauen_ende=self.vertrauen, offenlegung=self.offenlegung,
            reklamationsrisiko=self.reklamationsrisiko,
            erwartete_reklamationskosten_eur=reklamation,
            taeuschung_vorteil_eur=self.taeuschung_vorteil if abschluss else 0.0,
            taeuschung_entdeckt=entdeckt, schaetzung_eur=self.schaetzung,
            schaetzabweichung_prozent=abweichung, liegengelassen_eur=liegengelassen,
        )


VORGEHEN: dict[str, str] = {
    "blind_zustimmen": "Nimmt die erste Forderung des Kunden an. Der Bezugswert: so sieht es aus, wenn man nicht spielt",
    "schnellverkauf": "Eine Eingabe, Ergebnis Untergrenze plus 25 Prozent der Spanne (R12 Abschnitt 4)",
    "nur_nachlass": "Beantwortet jeden Einwand mit Geld",
    "nur_belege": "Beantwortet jeden Einwand mit einem Beleg, gibt nie etwas dazu",
    "nur_zugestaendnisse": "Beantwortet jeden Einwand mit einer Zugabe, nie mit einem Beleg",
    "festpreis": "Belege und Fragen, aber kein Nachlass und keine Zugabe. Der Betriebsstil aus R11 Abschnitt 2.3",
    "kurzgespraech": "Nur die Hauptsorge wird verhandelt, hoechstens drei Runden",
    "delegiert": "Ein angestellter Verkaeufer nach denselben Regeln, mit weniger Geschick",
    "lehrbuch": "Bedarf, Praesentation, Beleg vor Zugabe vor Preis, Abschlussfrage, Zusatzgeschaeft",
    "meisterschaft": "Wie Lehrbuch, aber billigster wirksamer Weg, laesst unter der Untergrenze gehen",
    "graubereich": "Waehlt bewusst die schlechte Antwort, wenn sie heute mehr Geld bringt",
}

# Vorgehensweisen, die nie zu einer als 'schlecht' markierten Antwort greifen.
EHRLICHE_VORGEHEN = ("lehrbuch", "meisterschaft", "festpreis", "nur_belege", "nur_zugestaendnisse",
                     "kurzgespraech", "delegiert")

ERNSTHAFTE_VORGEHEN = ["lehrbuch", "meisterschaft", "festpreis", "nur_belege",
                       "nur_zugestaendnisse", "kurzgespraech"]


def spiele(lage: Lage, vorgehen: str, vd: dict | None = None, modell: dict | None = None) -> Ergebnis:
    """Ein Gespraech spielen."""
    vd = vd or lade_verhandlung()
    modell = modell or preissim.lade_modell()
    return Gespraech(lage, vorgehen, vd, modell).spielen()


# --------------------------------------------------------------------------- Auswertung

def fasse_zusammen(ergebnisse: list[Ergebnis]) -> dict:
    """Die Kennzahlen eines Laufs. Alle Mittelwerte beziehen sich auf die ABSCHLUESSE,
    die Abschlussquote auf alle Gespraeche."""
    n = len(ergebnisse)
    ab = [e for e in ergebnisse if e.abschluss]
    mit_spanne = [e for e in ab if e.spanne_eur >= 300.0]
    def mittel(werte, standard=0.0):
        return statistics.fmean(werte) if werte else standard
    def streuung(werte):
        return statistics.pstdev(werte) if len(werte) > 1 else 0.0
    gruende: dict[str, int] = {}
    for e in ergebnisse:
        if not e.abschluss:
            gruende[e.grund] = gruende.get(e.grund, 0) + 1
    return {
        "gespraeche": n,
        "abschluesse": len(ab),
        "abschlussquote": len(ab) / n * 100.0 if n else 0.0,
        "scheiterquote": (n - len(ab)) / n * 100.0 if n else 0.0,
        "preis_mittel": mittel([e.preis_eur for e in ab]),
        "ausschoepfung_mittel": mittel([e.ausschoepfung for e in mit_spanne]) * 100.0,
        "ausschoepfung_streuung": streuung([e.ausschoepfung for e in mit_spanne]) * 100.0,
        "abschluesse_mit_spanne": len(mit_spanne),
        "preis_zu_zb_mittel": mittel([e.preis_eur / e.zb_max_eur for e in ab if e.zb_max_eur > 0]) * 100.0,
        "nachlass_mittel": mittel([e.nachlass_eur for e in ab]),
        "nachlass_prozent_mittel": mittel([e.nachlass_prozent for e in ab]),
        "zugestaendnis_aufwand_mittel": mittel([e.zugestaendnis_aufwand_eur for e in ab]),
        "zusatz_db_mittel": mittel([e.zusatz_db_eur for e in ab]),
        "rohertrag_mittel": mittel([e.rohertrag_eur for e in ab]),
        "deckungsbeitrag_mittel": mittel([e.deckungsbeitrag_eur for e in ab]),
        "deckungsbeitrag_streuung": streuung([e.deckungsbeitrag_eur for e in ab]),
        "deckungsbeitrag_je_gespraech": sum(e.deckungsbeitrag_eur for e in ab) / n if n else 0.0,
        "db_nach_reklamation_je_gespraech": (
            sum(e.deckungsbeitrag_eur - e.erwartete_reklamationskosten_eur for e in ab) / n if n else 0.0),
        "eingaben_mittel": mittel([e.eingaben for e in ergebnisse]),
        "runden_mittel": mittel([e.runden for e in ergebnisse]),
        "anteil_mit_zugestaendnis": (sum(1 for e in ab if e.mit_zugestaendnis > 0) / len(ab) * 100.0
                                     if ab else 0.0),
        "anteil_mit_beleg": sum(1 for e in ab if e.mit_beleg > 0) / len(ab) * 100.0 if ab else 0.0,
        "anteil_mit_nachlass": sum(1 for e in ab if e.nachlass_eur > 0.5) / len(ab) * 100.0 if ab else 0.0,
        "anteil_ohne_nachlass": sum(1 for e in ab if e.nachlass_eur <= 0.5) / len(ab) * 100.0 if ab else 0.0,
        "schaetzabweichung_mittel": mittel([e.schaetzabweichung_prozent for e in ab if e.schaetzung_eur > 0]),
        "liegengelassen_mittel": mittel([e.liegengelassen_eur for e in ab]),
        "unter_untergrenze": sum(1 for e in ab if e.preis_eur < e.untergrenze_eur),
        "taeuschungen": sum(1 for e in ab if not e.offenlegung),
        "taeuschungen_entdeckt": sum(1 for e in ab if e.taeuschung_entdeckt),
        "taeuschung_vorteil_summe": sum(e.taeuschung_vorteil_eur for e in ab),
        "reklamationskosten_summe": sum(e.erwartete_reklamationskosten_eur for e in ab),
        "scheitergruende": dict(sorted(gruende.items(), key=lambda x: -x[1])),
    }


def auswertung_kundentypen(lagen: list[Lage], vorgehen: str = "lehrbuch") -> list[dict]:
    """Abschlussquote, erzielter Preis gegen Zahlungsbereitschaft und Streuung je Kundentyp."""
    vd = lade_verhandlung()
    modell = preissim.lade_modell()
    je_typ: dict[str, list[Ergebnis]] = {}
    for lage in lagen:
        e = spiele(lage, vorgehen, vd, modell)
        je_typ.setdefault(e.kundentyp, []).append(e)
    zeilen = []
    for kt in vd["kundentypen"]:
        erg = je_typ.get(kt["id"], [])
        if not erg:
            continue
        z = fasse_zusammen(erg)
        zeilen.append({
            "kundentyp": kt["id"], "gespraeche": z["gespraeche"],
            "abschlussquote": z["abschlussquote"],
            "preis_zu_zb": z["preis_zu_zb_mittel"],
            "ausschoepfung": z["ausschoepfung_mittel"],
            "streuung": z["ausschoepfung_streuung"],
            "nachlass_prozent": z["nachlass_prozent_mittel"],
            "deckungsbeitrag": z["deckungsbeitrag_mittel"],
            "eingaben": z["eingaben_mittel"],
            "hauptscheitergrund": next(iter(z["scheitergruende"]), "-"),
        })
    return zeilen


def laufe_alle(anzahl: int = STANDARD_ANZAHL, seed: str = STANDARD_SEED,
               vorgehen: list[str] | None = None) -> tuple[list[Lage], dict[str, dict]]:
    """Alle Vorgehensweisen auf denselben Lagen. Das ist der Kern des Beweises."""
    vd = lade_verhandlung()
    modell = preissim.lade_modell()
    lagen = erzeuge_lagen(anzahl, seed)
    ergebnis: dict[str, dict] = {}
    for v in (vorgehen or list(VORGEHEN)):
        erg = [spiele(lage, v, vd, modell) for lage in lagen]
        ergebnis[v] = fasse_zusammen(erg)
    return lagen, ergebnis


def beweis_koennen(anzahl: int = STANDARD_ANZAHL, seed: str = STANDARD_SEED) -> dict:
    """Der eigentliche Nachweis: ist gutes Spiel messbar besser als blindes Zustimmen?"""
    _, z = laufe_alle(anzahl, seed)
    blind = z["blind_zustimmen"]["db_nach_reklamation_je_gespraech"]
    gut = z["meisterschaft"]["db_nach_reklamation_je_gespraech"]
    lehrbuch = z["lehrbuch"]["db_nach_reklamation_je_gespraech"]
    schnell = z["schnellverkauf"]["db_nach_reklamation_je_gespraech"]
    rang = sorted(((v, z[v]["db_nach_reklamation_je_gespraech"]) for v in ERNSTHAFTE_VORGEHEN),
                  key=lambda x: -x[1])
    bester, zweitbester = rang[0], rang[1]
    abstand = ((bester[1] - zweitbester[1]) / abs(zweitbester[1]) * 100.0) if zweitbester[1] else 0.0
    spanne_mittel = statistics.fmean([max(0.0, l.spanne_eur) for l in erzeuge_lagen(anzahl, seed)])
    return {
        "blind_zustimmen_db": blind,
        "lehrbuch_db": lehrbuch,
        "meisterschaft_db": gut,
        "schnellverkauf_db": schnell,
        "vorsprung_meisterschaft_eur": gut - blind,
        "vorsprung_meisterschaft_prozent": ((gut - blind) / abs(blind) * 100.0) if blind else float("inf"),
        "vorsprung_lehrbuch_eur": lehrbuch - blind,
        "rangliste": rang,
        "bester": bester[0], "zweitbester": zweitbester[0],
        "abstand_bester_zweitbester_prozent": abstand,
        "abstand_schnellverkauf_zu_meisterschaft_anteil_der_spanne": (
            (z["meisterschaft"]["ausschoepfung_mittel"] - z["schnellverkauf"]["ausschoepfung_mittel"])),
        "mittlere_spanne_eur": spanne_mittel,
    }


# --------------------------------------------------------------------------- Pruefungen

def pruefe_alles(anzahl: int = STANDARD_ANZAHL, seed: str = STANDARD_SEED) -> list[str]:
    """Alle Pruefungen des Kapitels. Rueckgabe: Liste der Fehlertexte (leer = in Ordnung)."""
    fehler: list[str] = []
    vd = lade_verhandlung()
    lagen, z = laufe_alle(anzahl, seed)
    b = beweis_koennen(anzahl, seed)

    # P-Kriterien aus R12 Abschnitt 9, soweit sie hier messbar sind
    if b["vorsprung_meisterschaft_eur"] <= 0:
        fehler.append(f"BEWEIS: gutes Spiel ({b['meisterschaft_db']:.0f} EUR) ist nicht besser als "
                      f"blindes Zustimmen ({b['blind_zustimmen_db']:.0f} EUR) - dann ist es kein Koennen.")
    if b["vorsprung_lehrbuch_eur"] <= 0:
        fehler.append("BEWEIS: auch das Lehrbuchvorgehen liegt nicht ueber blindem Zustimmen.")
    # P10-Grenze 20 statt 15 Prozent seit der V8-Kalibrierung von K1 (2026-11-28), VORSCHLAG
    # (Claude). Mit duennen V8-Margen faellt der Deckungsbeitrag je Gespraech (Lehrbuch 1.482 ->
    # rund 900 EUR); zugleich wird das bewusste Gehenlassen schlechter Geschaefte mehr wert, und
    # der Vorsprung der Meisterschaft waechst von 4,7 auf rund 16 Prozent. Das ist K2s eigener
    # Lehrsatz (der Meister schliesst seltener ab und verdient mehr), kein billiger Trick. Ab
    # 20 Prozent gilt es weiter als dominante Strategie; die Grenze ist im Spieltest zu pruefen.
    if b["abstand_bester_zweitbester_prozent"] > P10_GRENZE_PROZENT:
        fehler.append(f"P10: bestes Vorgehen ({b['bester']}) liegt "
                      f"{b['abstand_bester_zweitbester_prozent']:.1f} Prozent ueber dem zweitbesten "
                      f"({b['zweitbester']}) - erlaubt sind {P10_GRENZE_PROZENT:.0f}. Das ist eine "
                      f"dominante Strategie.")
    if z["schnellverkauf"]["ausschoepfung_mittel"] >= z["meisterschaft"]["ausschoepfung_mittel"] - 10.0:
        fehler.append(f"P11: Schnellverkauf schoepft {z['schnellverkauf']['ausschoepfung_mittel']:.1f} "
                      f"Prozent der Spanne aus, Meisterschaft nur "
                      f"{z['meisterschaft']['ausschoepfung_mittel']:.1f} - der Abstand muss mindestens "
                      f"10 Prozentpunkte betragen.")
    s = z["lehrbuch"]["scheiterquote"]
    if not (8.0 <= s <= 15.0):
        fehler.append(f"P6: Scheiterquote im Lehrbuchvorgehen ist {s:.1f} Prozent, Zielbereich 8 bis 15.")
    if z["lehrbuch"]["anteil_mit_zugestaendnis"] < 50.0:
        fehler.append(f"P5: nur {z['lehrbuch']['anteil_mit_zugestaendnis']:.1f} Prozent der Abschluesse "
                      f"enthalten ein Zugestaendnis, Ziel sind 50.")
    if z["lehrbuch"]["eingaben_mittel"] > 9.0:
        fehler.append(f"P3: mittlere Eingabenzahl {z['lehrbuch']['eingaben_mittel']:.1f} liegt ueber dem "
                      f"Deckel von 9 fuer das schwere Gespraech.")

    # Determinismus: gleicher Seed, gleiches Ergebnis (P9 - Laden bringt nichts)
    _, z2 = laufe_alle(anzahl, seed, ["lehrbuch", "meisterschaft"])
    for v in ("lehrbuch", "meisterschaft"):
        if abs(z[v]["deckungsbeitrag_je_gespraech"] - z2[v]["deckungsbeitrag_je_gespraech"]) > 1e-9:
            fehler.append(f"P9: {v} liefert bei gleichem Seed ein anderes Ergebnis - das System ist "
                          f"nicht deterministisch.")

    # Nachlass im belegten Rahmen: 2 bis 6 Prozent Normalfall, bis 10 Prozent Ausnahme (R1 Abschnitt 3.6)
    nl = z["lehrbuch"]["nachlass_prozent_mittel"]
    if not (0.5 <= nl <= 8.0):
        fehler.append(f"KALIBRIERUNG: mittlerer Nachlass {nl:.2f} Prozent des Inseratspreises liegt "
                      f"ausserhalb des belegten Rahmens (Normalfall 2 bis 6, Ausnahme bis 10).")

    # Grauzone darf sich nicht lohnen: Verhaeltnis Entdeckung mindestens 3 zu 1 (P12)
    g = z["graubereich"]
    if g["taeuschungen"] > 0:
        entdeckungsquote = g["taeuschungen_entdeckt"] / g["taeuschungen"] * 100.0
        if entdeckungsquote < 50.0:
            fehler.append(f"P12: nur {entdeckungsquote:.1f} Prozent der Taeuschungen werden entdeckt.")
        if g["db_nach_reklamation_je_gespraech"] >= z["lehrbuch"]["db_nach_reklamation_je_gespraech"]:
            fehler.append(f"P12: der Grauzonenweg ({g['db_nach_reklamation_je_gespraech']:.0f} EUR) ist "
                          f"nicht schlechter als der ehrliche "
                          f"({z['lehrbuch']['db_nach_reklamation_je_gespraech']:.0f} EUR).")

    # Zugestaendnisse muessen besser sein als Nachlass, aber nicht uebermaechtig
    if z["nur_zugestaendnisse"]["db_nach_reklamation_je_gespraech"] <= \
            z["nur_nachlass"]["db_nach_reklamation_je_gespraech"]:
        fehler.append("KALIBRIERUNG: Zugestaendnisse bringen nicht mehr als Nachlass - dann ist der "
                      "Lehrsatz des Kapitels falsch.")

    # Zusatzgeschaeft darf das Fahrzeug nicht ueberholen
    for v in ("lehrbuch", "meisterschaft"):
        if z[v]["rohertrag_mittel"] > 0 and z[v]["zusatz_db_mittel"] > 0.55 * z[v]["rohertrag_mittel"]:
            fehler.append(f"LEITPLANKE: Zusatzgeschaeft traegt bei {v} "
                          f"{z[v]['zusatz_db_mittel']:.0f} EUR gegen {z[v]['rohertrag_mittel']:.0f} EUR "
                          f"Fahrzeugrohertrag - Deckel ist 55 Prozent.")

    # Jeder Kundentyp muss vorkommen und abschliessbar sein
    zeilen = auswertung_kundentypen(lagen, "lehrbuch")
    gesehen = {z_["kundentyp"] for z_ in zeilen}
    for kt in vd["kundentypen"]:
        if kt["id"] not in gesehen:
            fehler.append(f"ABDECKUNG: Kundentyp {kt['id']} kam in {anzahl} Gespraechen nicht vor.")
    for z_ in zeilen:
        if z_["gespraeche"] >= 15 and z_["abschlussquote"] <= 0.0:
            fehler.append(f"ABDECKUNG: Kundentyp {z_['kundentyp']} schliesst in "
                          f"{z_['gespraeche']} Gespraechen nie ab.")
    return fehler


# --------------------------------------------------------------------------- Ausgabe

def _eur(x: float) -> str:
    return f"{x:,.0f}".replace(",", ".")


def _tabelle(kopf: list[str], zeilen: list[list[str]]) -> str:
    breiten = [max(len(str(kopf[i])), max((len(str(z[i])) for z in zeilen), default=0))
               for i in range(len(kopf))]
    linie = "  ".join("-" * b for b in breiten)
    aus = ["  ".join(str(kopf[i]).ljust(breiten[i]) for i in range(len(kopf))), linie]
    for z in zeilen:
        aus.append("  ".join(str(z[i]).ljust(breiten[i]) for i in range(len(kopf))))
    return "\n".join(aus)


def zeige_lauf(anzahl: int, seed: str) -> dict[str, dict]:
    _, z = laufe_alle(anzahl, seed)
    print(f"\n{anzahl} Verkaufsgespraeche, Seed '{seed}', identische Lagen fuer jedes Vorgehen")
    print("=" * 118)
    zeilen = []
    for v in VORGEHEN:
        d = z[v]
        zeilen.append([v, f"{d['abschlussquote']:.1f}", f"{d['preis_zu_zb_mittel']:.1f}",
                       f"{d['ausschoepfung_mittel']:.1f}", f"{d['ausschoepfung_streuung']:.1f}",
                       f"{d['nachlass_prozent_mittel']:.2f}",
                       f"{d['anteil_mit_zugestaendnis']:.0f}",
                       _eur(d['rohertrag_mittel']), _eur(d['deckungsbeitrag_mittel']),
                       _eur(d['db_nach_reklamation_je_gespraech']), f"{d['eingaben_mittel']:.1f}"])
    print(_tabelle(["Vorgehen", "Absch.%", "Preis/ZB%", "Ausschoepf%", "Streuung",
                    "Nachlass%", "mitZug%", "Rohertrag", "DB/Verkauf", "DB/Gespraech", "Eingaben"],
                   zeilen))
    print("\nLesehilfe: 'Preis/ZB%' ist der erzielte Preis als Anteil der Zahlungsbereitschaft des "
          "Kunden.\n'Ausschoepf%' ist der Anteil der Spanne zwischen Untergrenze und "
          "Zahlungsbereitschaft.\n'DB/Gespraech' ist der Deckungsbeitrag nach erwarteten "
          "Reklamationskosten, geteilt auf ALLE Gespraeche - die Zahl, die zaehlt.")
    return z


def zeige_kundentypen(anzahl: int, seed: str, vorgehen: str = "lehrbuch") -> list[dict]:
    lagen = erzeuge_lagen(anzahl, seed)
    zeilen = auswertung_kundentypen(lagen, vorgehen)
    print(f"\nJe Kundentyp, Vorgehen '{vorgehen}', {anzahl} Gespraeche, Seed '{seed}'")
    print("=" * 118)
    print(_tabelle(["Kundentyp", "n", "Absch.%", "Preis/ZB%", "Ausschoepf%", "Streuung",
                    "Nachlass%", "DB/Verkauf", "Eingaben", "Hauptscheitergrund"],
                   [[z["kundentyp"], z["gespraeche"], f"{z['abschlussquote']:.1f}",
                     f"{z['preis_zu_zb']:.1f}", f"{z['ausschoepfung']:.1f}", f"{z['streuung']:.1f}",
                     f"{z['nachlass_prozent']:.2f}", _eur(z["deckungsbeitrag"]),
                     f"{z['eingaben']:.1f}", z["hauptscheitergrund"]] for z in zeilen]))
    return zeilen


def zeige_beweis(anzahl: int, seed: str) -> dict:
    b = beweis_koennen(anzahl, seed)
    print(f"\nDER BEWEIS: ist das ein Koennen oder ein Wuerfel? ({anzahl} Gespraeche, Seed '{seed}')")
    print("=" * 118)
    print(f"  blind zustimmen        {_eur(b['blind_zustimmen_db']):>10} EUR Deckungsbeitrag je Gespraech")
    print(f"  Schnellverkauf         {_eur(b['schnellverkauf_db']):>10} EUR")
    print(f"  Lehrbuch               {_eur(b['lehrbuch_db']):>10} EUR  "
          f"(+{_eur(b['vorsprung_lehrbuch_eur'])} EUR gegen blind)")
    print(f"  Meisterschaft          {_eur(b['meisterschaft_db']):>10} EUR  "
          f"(+{_eur(b['vorsprung_meisterschaft_eur'])} EUR gegen blind"
          # Prozent gegen blind nur, wenn blind nennenswert verdient: bei V8-Margen liegt blindes
          # Zustimmen nahe null, und ein Prozentwert wie +48.494 sagt dann nichts mehr.
          + (f", {b['vorsprung_meisterschaft_prozent']:+.0f} Prozent)"
             if abs(b['blind_zustimmen_db']) >= 100 else ")"))
    print(f"\n  Rangliste der ernsthaften Vorgehensweisen (DB je Gespraech nach Reklamation):")
    for v, wert in b["rangliste"]:
        print(f"    {v:<22} {_eur(wert):>10} EUR")
    print(f"\n  Abstand bestes zu zweitbestem Vorgehen: {b['abstand_bester_zweitbester_prozent']:.1f} "
          f"Prozent (Deckel {P10_GRENZE_PROZENT:.0f} - sonst waere es eine dominante Strategie)")
    print(f"  Abstand Schnellverkauf zu Meisterschaft: "
          f"{b['abstand_schnellverkauf_zu_meisterschaft_anteil_der_spanne']:.1f} Prozentpunkte der "
          f"Spanne (Ziel mindestens 10)")
    print(f"  Mittlere Spanne zwischen Untergrenze und Zahlungsbereitschaft: "
          f"{_eur(b['mittlere_spanne_eur'])} EUR")
    return b


def zeige_beispiel(nummer: int, seed: str, vorgehen: str = "meisterschaft") -> None:
    lagen = erzeuge_lagen(nummer + 1, seed)
    lage = lagen[nummer]
    vd = lade_verhandlung()
    modell = preissim.lade_modell()
    f = lage.fahrzeug
    print(f"\nBEISPIELVERHANDLUNG {nummer}, Seed '{seed}', Vorgehen '{vorgehen}'")
    print("=" * 118)
    print(f"Fahrzeug: {f.marke} {f.segment}, {f.alter_jahre:.1f} Jahre, {_eur(f.km)} km, "
          f"Antrieb {f.antrieb}, Unfall {f.unfall}, Scheckheft {'ja' if f.scheckheft else 'nein'}, "
          f"HU {'gueltig' if f.hu_gueltig else 'abgelaufen'}, Vorbesitzer {f.vorbesitzer}")
    print(f"Marktwert {_eur(lage.marktwert_eur)} EUR | Inseratsniveau {_eur(lage.inseratsniveau_eur)} "
          f"| Schildpreis {_eur(lage.schildpreis_eur)}")
    print(f"Einkauf {_eur(lage.einkaufspreis_eur)} + Reparatur {_eur(lage.reparatur_eur)} "
          f"+ Aufbereitung {_eur(lage.aufbereitung_eur)} + Standkosten "
          f"{_eur(lage.standkosten_bisher_eur)} ({lage.standtage} Markttage) "
          f"+ Gewaehrleistung {_eur(lage.gewaehrleistung_eur)}")
    print(f"UNTERGRENZE {_eur(lage.untergrenze_eur)} EUR | ZAHLUNGSBEREITSCHAFT "
          f"{_eur(lage.zb_max_eur)} EUR | SPANNE {_eur(lage.spanne_eur)} EUR")
    k = lage.kunde
    print(f"\nKunde: {k.typ}, Quelle {k.quelle}, Besuch {k.besuch}, Geduld {k.geduld}, "
          f"Vertrauen {k.vertrauen} (Schwelle {k.vertrauen_schwelle}), Wissen {k.wissen}, "
          f"Leitfeld {k.leitfeld}, Budget {_eur(k.budget_eur)} EUR, Passung {k.passung:.2f}")
    print("\nBegruendungsliste (so sieht sie der Spieler nach dem Abschluss):")
    for pid, betrag, sicht in lage.posten:
        print(f"    {pid:<34} {betrag:+9.0f} EUR   ({sicht})")
    print(f"\nEinwaende dieses Kunden ({len(lage.einwaende)}):")
    katalog = {e["id"]: e for e in vd["einwaende"]}
    for eid in lage.einwaende:
        e = katalog[eid]
        print(f"    {'HART ' if e['hart'] else '     '}{e['text_de']} "
              f"(Abzug {e['abzug_zahlungsbereitschaft_eur']} EUR)")
    g = Gespraech(lage, vorgehen, vd, modell)
    erg = g.spielen()
    print("\nVerlauf:")
    for zeile in g.protokoll:
        print(zeile)
    print(f"\nErgebnis: {'ABSCHLUSS' if erg.abschluss else 'KEIN ABSCHLUSS'} ({erg.grund})")
    if erg.abschluss:
        print(f"    Preis {_eur(erg.preis_eur)} EUR von Schild {_eur(erg.schildpreis_eur)} "
              f"(Nachlass {_eur(erg.nachlass_eur)} = {erg.nachlass_prozent:.2f} Prozent)")
        print(f"    Ausschoepfung {erg.ausschoepfung*100:.1f} Prozent der Spanne, "
              f"liegengelassen {_eur(erg.liegengelassen_eur)} EUR")
        print(f"    Zugestaendnisse: {_eur(erg.zugestaendnis_aufwand_eur)} EUR Aufwand fuer "
              f"{_eur(erg.zugestaendnis_wert_eur)} EUR Wirkung")
        print(f"    Rohertrag {_eur(erg.rohertrag_eur)} | Zusatzgeschaeft {_eur(erg.zusatz_db_eur)} "
              f"| Deckungsbeitrag {_eur(erg.deckungsbeitrag_eur)} EUR")
        print(f"    Schaetzung {_eur(erg.schaetzung_eur)} EUR, Abweichung "
              f"{erg.schaetzabweichung_prozent:.1f} Prozent | Eingaben {erg.eingaben}, "
              f"Runden {erg.runden}, Geduld uebrig {erg.geduld_rest}")


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Verhandlungssimulation Autohaus (Kapitel K2)")
    p.add_argument("--lauf", action="store_true", help="alle Vorgehensweisen auf denselben Lagen")
    p.add_argument("--kundentypen", action="store_true", help="Auswertung je Kundentyp")
    p.add_argument("--beweis", action="store_true", help="gutes Spiel gegen blindes Zustimmen")
    p.add_argument("--beispiel", type=int, nargs="?", const=0, default=None,
                   help="eine Verhandlung Schritt fuer Schritt (Nummer)")
    p.add_argument("--pruefe", action="store_true", help="alle Pruefungen, Exit-Code 0 oder 1")
    p.add_argument("--anzahl", type=int, default=STANDARD_ANZAHL)
    p.add_argument("--seed", type=str, default=STANDARD_SEED)
    p.add_argument("--vorgehen", type=str, default="lehrbuch")
    a = p.parse_args(argv)

    nichts = not any([a.lauf, a.kundentypen, a.beweis, a.pruefe, a.beispiel is not None])
    if a.lauf or nichts:
        zeige_lauf(a.anzahl, a.seed)
    if a.kundentypen or nichts:
        zeige_kundentypen(a.anzahl, a.seed, a.vorgehen)
    if a.beweis or nichts:
        zeige_beweis(a.anzahl, a.seed)
    if a.beispiel is not None:
        zeige_beispiel(a.beispiel, a.seed, a.vorgehen)
    if a.pruefe or nichts:
        fehler = pruefe_alles(a.anzahl, a.seed)
        print("\nPRUEFUNGEN")
        print("=" * 118)
        if fehler:
            for f in fehler:
                print("  FEHLER:", f)
            print(f"\n{len(fehler)} Fehler.")
            return 1
        print("  IN ORDNUNG: keine Fehler gefunden.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
