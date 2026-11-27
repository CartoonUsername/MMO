#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefskript fuer die Oberflaechentexte des Spiels "Autohaus" (Arbeitstitel).

Prueft eine Lokalisierungsdatei im Format autohaus_ui_texte_v1 (Standard:
daten/ui_texte_beispiel.json) gegen die Regeln aus Kapitel K3 Bedienkonzept
(docs/kapitel/03-Bedienkonzept.md, Abschnitt "Lokalisierung von Anfang an")
und aus dem Kanon (docs/kapitel/00-Kanon.md, Abschnitt 13).

Geprueft wird:
  P1  Aufbau der Datei: Pflichtfelder, Sprachliste, Formatblock je Sprache.
  P2  Doppelte Schluessel in der Rohdatei (JSON wuerde sie still schlucken).
  P3  Vollstaendigkeit: jeder Schluessel hat jede Sprache.
  P4  Schluesselkonvention: genau <bereich>.<id>.<feld>, nur a-z 0-9 _,
      Bereich und Feld aus der erklaerten Liste, keine Umlaute im Schluessel.
  P5  Platzhalter: in allen Sprachen und allen Pluralformen dieselbe Menge,
      benannt statt nummeriert, Klammern paarweise.
  P6  Pluralformen: Zaehlplatzhalter erklaert, alle Pflichtformen vorhanden,
      der Zaehlplatzhalter steht in jeder Form.
  P7  Keine Satzfragmente: kein Rand-Leerzeichen, kein Bindewort am Anfang
      oder Ende, kein Wert, der nur aus einem Platzhalter besteht,
      keine Fragment-Schluesselnamen (teil1, praefix, satzanfang ...).
  P8  Keine Waehrungs-, Tausender- oder Dezimalzeichen im Text: Betraege und
      Zahlen kommen ueber Platzhalter und den Formatblock.

Warnungen (kein Fehler, Exit bleibt 0):
  W1  Deutsch und Englisch sind gleich, ohne "gleich_ok": true.
  W2  Text ueber 200 Zeichen.
  W3  Schluessel ohne 'bildschirm' und ohne 'kommentar' - dem Uebersetzer fehlt
      der Zusammenhang.
  W4  Text endet auf ein Verhaeltniswort (im Englischen oft richtig, im
      Deutschen meist ein Fragment).

Aufruf:
    python3 tools/validate_ui_texte.py                     # prueft die Beispieldatei
    python3 tools/validate_ui_texte.py --datei pfad.json   # andere Datei (mehrfach moeglich)
    python3 tools/validate_ui_texte.py --basis /pfad       # anderer Projektordner
    python3 tools/validate_ui_texte.py --kurz              # nur die Ergebniszeile
    python3 tools/validate_ui_texte.py --keine-warnungen   # Warnungen nicht ausgeben

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden, 2 = Datei nicht lesbar.
Nur Standardbibliothek (Python 3.13). Status: Vorschlag (Claude).
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

__all__ = [
    "UiTexteFehler", "lade_ui_texte", "pruefe_ui_texte", "platzhalter",
    "STANDARD_DATEI", "FORMAT_NAME", "PLURAL_PFLICHT", "PLURAL_ERLAUBT",
    "BINDEWOERTER", "FRAGMENT_NAMENSTEILE", "VERBOTENE_ZEICHEN",
]

STANDARD_DATEI = os.path.join("daten", "ui_texte_beispiel.json")
FORMAT_NAME = "autohaus_ui_texte_v1"

# Pflichtfelder der Datei und des Formatblocks je Sprache.
PFLICHTFELDER = ("format", "stand", "sprachen", "bereiche", "felder", "formate", "schluessel")
FORMAT_PFLICHTFELDER = (
    "dezimaltrennzeichen", "tausendertrennzeichen", "waehrungsformat",
    "prozentformat", "datumsformat", "pluralformen",
)

# CLDR-Pluralformen. Deutsch und Englisch brauchen beide one und other.
PLURAL_ERLAUBT = ("zero", "one", "two", "few", "many", "other")
PLURAL_PFLICHT = ("one", "other")

# Schluesselteile: deutsch, klein, ohne Umlaute, hoechstens 32 Zeichen je Teil.
TEIL_MUSTER = re.compile(r"^[a-z][a-z0-9_]{0,31}$")
PLATZHALTER_MUSTER = re.compile(r"\{([^{}]*)\}")
PLATZHALTER_NAME_MUSTER = re.compile(r"^[a-z][a-z0-9_]{0,31}$")

# Bindewoerter, die am Anfang oder Ende eines Textes auf ein zusammengesetztes
# Satzstueck hindeuten. Bewusst knapp gehalten: nur echte Verbinder, damit die
# Pruefung keine gueltigen Beschriftungen beanstandet.
BINDEWOERTER = (
    "und", "oder", "aber", "sowie", "denn", "bzw", "plus", "zzgl",
    "and", "or", "but", "nor", "plus",
)
# Verhaeltniswoerter am Textende sind nur ein Verdacht, kein Fehler: im Englischen
# enden gueltige Beschriftungen auf ein Verhaeltniswort ("What you are looking for").
# Darum Warnung, nicht Fehler.
VERHAELTNISWOERTER_ENDE = (
    "mit", "ohne", "von", "vom", "zu", "zum", "zur", "fuer", "für", "bis", "je", "pro", "bei",
    "with", "without", "of", "to", "for", "by", "from", "per",
)
SATZZEICHEN_ENDE = (",", ";", "+", "&", "/", "-", "–", "—")

# Namensteile, die ein zusammengesetztes Satzstueck ankuendigen.
FRAGMENT_NAMENSTEILE = (
    "teil1", "teil2", "teil3", "fragment", "praefix", "suffix",
    "satzanfang", "satzende", "haelfte", "stueck1", "stueck2",
)

# Zeichen, die im Text nichts zu suchen haben: Waehrungssymbole gehoeren in
# formate.waehrungsformat, nicht in die Uebersetzung.
VERBOTENE_ZEICHEN = ("€", "$", "£", "¥", "₽", "₹")

WARNGRENZE_LAENGE = 200


class UiTexteFehler(Exception):
    """Die Datei konnte nicht gelesen oder nicht als Format erkannt werden."""


def _ohne_doppelte(paare):
    """object_pairs_hook: bricht ab, sobald ein Schluessel zweimal vorkommt."""
    gesehen = {}
    for schluessel, wert in paare:
        if schluessel in gesehen:
            raise UiTexteFehler(f"Doppelter Schluessel in der Datei: {schluessel!r}")
        gesehen[schluessel] = wert
    return gesehen


def lade_ui_texte(pfad: str) -> dict:
    """Laedt eine Textdatei und meldet doppelte Schluessel als harten Fehler (P2)."""
    try:
        with open(pfad, "r", encoding="utf-8") as f:
            daten = json.load(f, object_pairs_hook=_ohne_doppelte)
    except FileNotFoundError:
        raise UiTexteFehler(f"Datei nicht gefunden: {pfad}")
    except json.JSONDecodeError as e:
        raise UiTexteFehler(f"Kein gueltiges JSON in {pfad}: {e}")
    if not isinstance(daten, dict):
        raise UiTexteFehler(f"{pfad}: die oberste Ebene muss ein Objekt sein.")
    return daten


def platzhalter(text: str) -> set[str]:
    """Namen aller Platzhalter in einem Text, zum Beispiel {'anzahl', 'ziel'}."""
    return {treffer.strip() for treffer in PLATZHALTER_MUSTER.findall(text)}


def _klammern_ok(text: str) -> bool:
    """Prueft, dass geschweifte Klammern paarweise und nicht verschachtelt sind."""
    offen = 0
    for zeichen in text:
        if zeichen == "{":
            offen += 1
            if offen > 1:
                return False
        elif zeichen == "}":
            offen -= 1
            if offen < 0:
                return False
    return offen == 0


def _erstes_wort(text: str) -> str:
    wort = text.strip().split(" ", 1)[0] if text.strip() else ""
    return wort.strip(".,;:!?()[]\"'").lower()


def _letztes_wort(text: str) -> str:
    teile = text.strip().split(" ")
    wort = teile[-1] if teile else ""
    return wort.strip(".,;:!?()[]\"'").lower()


def _pruefe_text(bezeichnung: str, text, fehler: list[str], warnungen: list[str],
                 formate_zeichen: tuple[str, ...]) -> None:
    """P7 und P8 fuer einen einzelnen Text."""
    if not isinstance(text, str):
        fehler.append(f"{bezeichnung}: Text muss eine Zeichenkette sein, ist {type(text).__name__}.")
        return
    if text == "":
        fehler.append(f"{bezeichnung}: Text ist leer.")
        return
    if text != text.strip():
        fehler.append(f"{bezeichnung}: Text hat ein Leerzeichen am Rand - "
                      f"das ist ein zusammengesetztes Satzstueck. Wert: {text!r}")
    if not _klammern_ok(text):
        fehler.append(f"{bezeichnung}: geschweifte Klammern sind nicht paarweise. Wert: {text!r}")
    # Ein Wert, der nur aus Platzhaltern und Satzzeichen besteht, ist ein Baustein.
    ohne_platzhalter = PLATZHALTER_MUSTER.sub("", text).strip(" .,;:!?-")
    if ohne_platzhalter == "" and "{" in text:
        fehler.append(f"{bezeichnung}: Text besteht nur aus Platzhaltern - "
                      f"so werden Saetze zusammengesetzt. Wert: {text!r}")
    erstes = _erstes_wort(text)
    if erstes in BINDEWOERTER:
        fehler.append(f"{bezeichnung}: Text beginnt mit dem Bindewort {erstes!r} - "
                      f"Satzfragment. Wert: {text!r}")
    letztes = _letztes_wort(text)
    if letztes in BINDEWOERTER:
        fehler.append(f"{bezeichnung}: Text endet mit dem Bindewort {letztes!r} - "
                      f"Satzfragment. Wert: {text!r}")
    elif letztes in VERHAELTNISWOERTER_ENDE:
        warnungen.append(f"{bezeichnung}: Text endet mit {letztes!r}. Im Englischen kann das "
                         f"richtig sein, im Deutschen ist es meist ein Satzfragment. Wert: {text!r}")
    if text.rstrip().endswith(SATZZEICHEN_ENDE):
        fehler.append(f"{bezeichnung}: Text endet mit einem Verbindungszeichen - "
                      f"Satzfragment. Wert: {text!r}")
    for zeichen in VERBOTENE_ZEICHEN:
        if zeichen in text:
            fehler.append(f"{bezeichnung}: Waehrungszeichen {zeichen!r} im Text. "
                          f"Betraege kommen ueber einen Platzhalter und formate.waehrungsformat.")
    for zeichen in formate_zeichen:
        if zeichen and zeichen in text:
            fehler.append(f"{bezeichnung}: Zahlformatzeichen {zeichen!r} im Text. "
                          f"Zahlen kommen ueber einen Platzhalter und den Formatblock.")
    if len(text) > WARNGRENZE_LAENGE:
        warnungen.append(f"{bezeichnung}: Text ist {len(text)} Zeichen lang "
                         f"(Richtwert {WARNGRENZE_LAENGE}).")


def _pruefe_schluesselname(schluessel: str, bereiche: set[str], felder: set[str],
                           fehler: list[str]) -> None:
    """P4: genau <bereich>.<id>.<feld>, Teile aus der erklaerten Liste."""
    teile = schluessel.split(".")
    if len(teile) != 3:
        fehler.append(f"Schluessel {schluessel!r}: muss aus genau drei Teilen bestehen "
                      f"(<bereich>.<id>.<feld>), hat {len(teile)}.")
        return
    bereich, kennung, feld = teile
    for name, teil in (("Bereich", bereich), ("Kennung", kennung), ("Feld", feld)):
        if not TEIL_MUSTER.match(teil):
            fehler.append(f"Schluessel {schluessel!r}: {name} {teil!r} verstoesst gegen die "
                          f"Konvention (klein, a-z 0-9 _, Beginn mit Buchstabe, hoechstens 32 Zeichen).")
    if bereich not in bereiche:
        fehler.append(f"Schluessel {schluessel!r}: Bereich {bereich!r} steht nicht in 'bereiche'.")
    if feld not in felder:
        fehler.append(f"Schluessel {schluessel!r}: Feld {feld!r} steht nicht in 'felder'.")
    if len(schluessel) > 96:
        fehler.append(f"Schluessel {schluessel!r}: laenger als 96 Zeichen.")
    for teilname in FRAGMENT_NAMENSTEILE:
        if teilname in schluessel:
            fehler.append(f"Schluessel {schluessel!r}: enthaelt {teilname!r}. Solche Namen kuendigen "
                          f"zusammengesetzte Saetze an - jeder Schluessel traegt einen ganzen Satz.")


def _formate_zeichen(formate: dict, sprache: str) -> tuple[str, ...]:
    """Trennzeichen der Sprache, die im Text nicht vorkommen duerfen.

    Nur Zeichen, die keine normale Satzzeichenrolle haben (Punkt und Komma
    bleiben erlaubt, sonst waere kein Satz mehr moeglich).
    """
    block = formate.get(sprache)
    if not isinstance(block, dict):
        return ()
    zeichen = []
    for feld in ("dezimaltrennzeichen", "tausendertrennzeichen"):
        wert = block.get(feld)
        if isinstance(wert, str) and wert not in (".", ",", "", " "):
            zeichen.append(wert)
    return tuple(zeichen)


def pruefe_ui_texte(daten: dict, quelle: str = "ui_texte") -> tuple[list[str], list[str]]:
    """Prueft eine geladene Textdatei. Rueckgabe: (Fehler, Warnungen)."""
    fehler: list[str] = []
    warnungen: list[str] = []

    # --- P1 Aufbau ---------------------------------------------------------
    for feld in PFLICHTFELDER:
        if feld not in daten:
            fehler.append(f"{quelle}: Pflichtfeld {feld!r} fehlt.")
    if daten.get("format") not in (None, FORMAT_NAME):
        fehler.append(f"{quelle}: Format ist {daten.get('format')!r}, erwartet {FORMAT_NAME!r}.")

    sprachen = daten.get("sprachen")
    if not isinstance(sprachen, list) or not sprachen:
        fehler.append(f"{quelle}: 'sprachen' muss eine nicht leere Liste sein.")
        sprachen = []
    for pflicht in ("de", "en"):
        if pflicht not in sprachen:
            fehler.append(f"{quelle}: Sprache {pflicht!r} fehlt in 'sprachen'. "
                          f"Deutsch und Englisch sind beide Pflicht (Kanon Abschnitt 13).")

    bereiche_liste = daten.get("bereiche")
    bereiche = set(bereiche_liste) if isinstance(bereiche_liste, list) else set()
    felder_liste = daten.get("felder")
    felder = set(felder_liste) if isinstance(felder_liste, list) else set()
    if not bereiche:
        fehler.append(f"{quelle}: 'bereiche' muss eine nicht leere Liste sein.")
    if not felder:
        fehler.append(f"{quelle}: 'felder' muss eine nicht leere Liste sein.")

    formate = daten.get("formate")
    if not isinstance(formate, dict):
        fehler.append(f"{quelle}: 'formate' muss ein Objekt sein.")
        formate = {}
    for sprache in sprachen:
        block = formate.get(sprache)
        if not isinstance(block, dict):
            fehler.append(f"{quelle}: formate.{sprache} fehlt oder ist kein Objekt.")
            continue
        for feld in FORMAT_PFLICHTFELDER:
            if feld not in block:
                fehler.append(f"{quelle}: formate.{sprache}.{feld} fehlt.")
        waehrung = block.get("waehrungsformat")
        if isinstance(waehrung, str) and "{betrag}" not in waehrung:
            fehler.append(f"{quelle}: formate.{sprache}.waehrungsformat braucht den "
                          f"Platzhalter {{betrag}}, hat {waehrung!r}.")
        pluralformen = block.get("pluralformen")
        if not isinstance(pluralformen, list) or not pluralformen:
            fehler.append(f"{quelle}: formate.{sprache}.pluralformen muss eine nicht leere Liste sein.")
        else:
            for form in pluralformen:
                if form not in PLURAL_ERLAUBT:
                    fehler.append(f"{quelle}: formate.{sprache}.pluralformen enthaelt "
                                  f"unbekannte Form {form!r}. Erlaubt: {', '.join(PLURAL_ERLAUBT)}.")
            for form in PLURAL_PFLICHT:
                if form not in pluralformen:
                    fehler.append(f"{quelle}: formate.{sprache}.pluralformen fehlt die "
                                  f"Pflichtform {form!r}.")

    bildschirme_liste = daten.get("bildschirme")
    bildschirme = set(bildschirme_liste) if isinstance(bildschirme_liste, list) else None

    schluessel_block = daten.get("schluessel")
    if not isinstance(schluessel_block, dict):
        fehler.append(f"{quelle}: 'schluessel' muss ein Objekt sein.")
        return fehler, warnungen
    if not schluessel_block:
        fehler.append(f"{quelle}: 'schluessel' ist leer.")

    zeichen_je_sprache = {s: _formate_zeichen(formate, s) for s in sprachen}

    # --- P3 bis P8 je Schluessel ------------------------------------------
    for schluessel in sorted(schluessel_block):
        eintrag = schluessel_block[schluessel]
        _pruefe_schluesselname(schluessel, bereiche, felder, fehler)

        if not isinstance(eintrag, dict):
            fehler.append(f"Schluessel {schluessel!r}: Eintrag muss ein Objekt sein, "
                          f"ist {type(eintrag).__name__}.")
            continue

        if bildschirme is not None and "bildschirm" in eintrag:
            if eintrag["bildschirm"] not in bildschirme:
                fehler.append(f"Schluessel {schluessel!r}: Bildschirm "
                              f"{eintrag['bildschirm']!r} steht nicht in 'bildschirme'.")

        zaehlt = eintrag.get("zaehlt")
        if zaehlt is not None and not isinstance(zaehlt, str):
            fehler.append(f"Schluessel {schluessel!r}: 'zaehlt' muss ein Platzhaltername sein.")
            zaehlt = None
        if isinstance(zaehlt, str) and not PLATZHALTER_NAME_MUSTER.match(zaehlt):
            fehler.append(f"Schluessel {schluessel!r}: 'zaehlt' = {zaehlt!r} ist kein gueltiger "
                          f"Platzhaltername (klein, a-z 0-9 _).")

        # P3 Vollstaendigkeit
        fehlende = [s for s in sprachen if s not in eintrag]
        if fehlende:
            fehler.append(f"Schluessel {schluessel!r}: Sprache(n) fehlen: {', '.join(fehlende)}.")

        texte_je_sprache: dict[str, dict[str, str]] = {}
        for sprache in sprachen:
            if sprache not in eintrag:
                continue
            wert = eintrag[sprache]
            if isinstance(wert, str):
                if zaehlt is not None:
                    fehler.append(f"Schluessel {schluessel!r}: 'zaehlt' ist gesetzt, aber "
                                  f"{sprache} liefert nur einen Text statt Pluralformen.")
                texte_je_sprache[sprache] = {"_einzeln": wert}
            elif isinstance(wert, dict):
                if zaehlt is None:
                    fehler.append(f"Schluessel {schluessel!r}: {sprache} hat Pluralformen, aber "
                                  f"'zaehlt' nennt keinen Zaehlplatzhalter.")
                erlaubte = formate.get(sprache, {}).get("pluralformen") or list(PLURAL_PFLICHT)
                unbekannt = [f for f in wert if f not in PLURAL_ERLAUBT]
                for form in unbekannt:
                    fehler.append(f"Schluessel {schluessel!r}: {sprache} nennt unbekannte "
                                  f"Pluralform {form!r}.")
                for form in erlaubte:
                    if form not in wert:
                        fehler.append(f"Schluessel {schluessel!r}: {sprache} fehlt die "
                                      f"Pluralform {form!r}.")
                texte_je_sprache[sprache] = {f: t for f, t in wert.items()}
            else:
                fehler.append(f"Schluessel {schluessel!r}: {sprache} muss Text oder ein Objekt "
                              f"mit Pluralformen sein, ist {type(wert).__name__}.")

        # P7, P8 und Platzhaltersammlung
        mengen: dict[str, set[str]] = {}
        for sprache, formen in texte_je_sprache.items():
            vereint: set[str] = set()
            for form, text in sorted(formen.items()):
                bezeichnung = (f"Schluessel {schluessel!r} [{sprache}]" if form == "_einzeln"
                               else f"Schluessel {schluessel!r} [{sprache}/{form}]")
                _pruefe_text(bezeichnung, text, fehler, warnungen,
                             zeichen_je_sprache.get(sprache, ()))
                if not isinstance(text, str):
                    continue
                namen = platzhalter(text)
                for name in sorted(namen):
                    if not PLATZHALTER_NAME_MUSTER.match(name):
                        if name.isdigit():
                            fehler.append(f"{bezeichnung}: Platzhalter {{{name}}} ist nummeriert. "
                                          f"Platzhalter muessen benannt sein, weil die Wortstellung "
                                          f"im Englischen abweicht (Kanon Abschnitt 13).")
                        else:
                            fehler.append(f"{bezeichnung}: Platzhalter {{{name}}} ist kein gueltiger "
                                          f"Name (klein, a-z 0-9 _, Beginn mit Buchstabe).")
                # P6: der Zaehlplatzhalter muss in jeder Pluralform stehen.
                if zaehlt is not None and form != "_einzeln" and zaehlt not in namen:
                    fehler.append(f"{bezeichnung}: der Zaehlplatzhalter {{{zaehlt}}} fehlt in "
                                  f"dieser Pluralform.")
                vereint |= namen
            mengen[sprache] = vereint
            # P5: innerhalb einer Sprache muessen alle Pluralformen dieselbe Menge tragen.
            if len(formen) > 1:
                je_form = {f: platzhalter(t) for f, t in formen.items() if isinstance(t, str)}
                grund = next(iter(je_form.values()), set())
                for form, namen in je_form.items():
                    if namen != grund:
                        fehlend = sorted(grund - namen)
                        zuviel = sorted(namen - grund)
                        fehler.append(
                            f"Schluessel {schluessel!r} [{sprache}/{form}]: Platzhalter weichen von "
                            f"den anderen Pluralformen ab (fehlt: {fehlend or '-'}, "
                            f"zusaetzlich: {zuviel or '-'})."
                        )
                        break

        # P5: zwischen den Sprachen muessen die Mengen gleich sein.
        if len(mengen) > 1:
            sprachen_vorhanden = sorted(mengen)
            erste = sprachen_vorhanden[0]
            for andere in sprachen_vorhanden[1:]:
                if mengen[erste] != mengen[andere]:
                    nur_erste = sorted(mengen[erste] - mengen[andere])
                    nur_andere = sorted(mengen[andere] - mengen[erste])
                    fehler.append(
                        f"Schluessel {schluessel!r}: Platzhalter stimmen zwischen {erste} und "
                        f"{andere} nicht ueberein (nur in {erste}: {nur_erste or '-'}, "
                        f"nur in {andere}: {nur_andere or '-'})."
                    )

        # P6: 'zaehlt' muss ein wirklich verwendeter Platzhalter sein.
        if isinstance(zaehlt, str) and mengen:
            irgendwo = set().union(*mengen.values())
            if zaehlt not in irgendwo:
                fehler.append(f"Schluessel {schluessel!r}: 'zaehlt' nennt {zaehlt!r}, "
                              f"aber kein Text enthaelt diesen Platzhalter.")

        # W1: Deutsch und Englisch gleich.
        if "de" in texte_je_sprache and "en" in texte_je_sprache and not eintrag.get("gleich_ok"):
            if texte_je_sprache["de"] == texte_je_sprache["en"]:
                warnungen.append(f"Schluessel {schluessel!r}: Deutsch und Englisch sind gleich. "
                                 f"Wenn das richtig ist, setze \"gleich_ok\": true.")

        # W3: ohne Bildschirm und ohne Kommentar fehlt dem Uebersetzer der Zusammenhang.
        if not eintrag.get("bildschirm") and not eintrag.get("kommentar"):
            warnungen.append(f"Schluessel {schluessel!r}: weder 'bildschirm' noch 'kommentar'. "
                             f"Ohne Zusammenhang uebersetzt niemand verlaesslich.")

    return fehler, warnungen


def _zusammenfassung(daten: dict) -> str:
    schluessel = daten.get("schluessel") or {}
    sprachen = daten.get("sprachen") or []
    plural = sum(1 for e in schluessel.values() if isinstance(e, dict) and "zaehlt" in e)
    mit_platzhalter = 0
    for eintrag in schluessel.values():
        if not isinstance(eintrag, dict):
            continue
        texte = []
        for sprache in sprachen:
            wert = eintrag.get(sprache)
            if isinstance(wert, str):
                texte.append(wert)
            elif isinstance(wert, dict):
                texte.extend(t for t in wert.values() if isinstance(t, str))
        if any("{" in t for t in texte):
            mit_platzhalter += 1
    bereiche = sorted({s.split(".")[0] for s in schluessel if isinstance(s, str) and "." in s})
    return (f"{len(schluessel)} Schluessel, {len(sprachen)} Sprachen ({', '.join(sprachen)}), "
            f"{plural} mit Pluralformen, {mit_platzhalter} mit Platzhaltern, "
            f"{len(bereiche)} Bereiche")


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="Oberflaechentexte pruefen")
    p.add_argument("--basis", default=None,
                   help="Projektordner Autohaus/ (Standard: Ordner ueber tools/)")
    p.add_argument("--datei", action="append", default=[],
                   help="zu pruefende JSON-Datei (mehrfach moeglich; Standard: daten/ui_texte_beispiel.json)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeile ausgeben")
    p.add_argument("--keine-warnungen", action="store_true", dest="keine_warnungen",
                   help="Warnungen nicht ausgeben")
    args = p.parse_args(argv)

    basis = args.basis or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    dateien = args.datei or [os.path.join(basis, STANDARD_DATEI)]

    fehler_gesamt = 0
    warnungen_gesamt = 0
    for pfad in dateien:
        if not os.path.isabs(pfad):
            kandidat = os.path.join(basis, pfad)
            pfad = kandidat if os.path.exists(kandidat) else pfad
        try:
            daten = lade_ui_texte(pfad)
        except UiTexteFehler as e:
            print(f"FEHLER: {e}", file=sys.stderr)
            return 2
        fehler, warnungen = pruefe_ui_texte(daten, quelle=os.path.basename(pfad))
        fehler_gesamt += len(fehler)
        warnungen_gesamt += len(warnungen)

        if not args.kurz:
            print(f"Datei: {pfad}")
            print(f"  {_zusammenfassung(daten)}")
            if warnungen and not args.keine_warnungen:
                print(f"  {len(warnungen)} Warnung(en):")
                for w in warnungen:
                    print(f"    - {w}")
            if fehler:
                print(f"  {len(fehler)} Fehler:")
                for f in fehler:
                    print(f"    - {f}")

    if fehler_gesamt:
        print(f"FEHLER: {fehler_gesamt} Fehler in {len(dateien)} Datei(en).")
        return 1
    print(f"IN ORDNUNG: keine Fehler in {len(dateien)} Datei(en), {warnungen_gesamt} Warnung(en).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
