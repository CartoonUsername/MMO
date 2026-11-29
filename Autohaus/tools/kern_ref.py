#!/usr/bin/env python3
"""Python-Referenz des Kern-Grundgeruests (M1, ap_kern_basis).

Spiegel von godot/kern/zeit/kalender.gd, zufall/strom.gd und ereignisse/*.gd. Beide Seiten
muessen fuer dieselben Eingaben exakt dasselbe liefern; tools/erzeuge_golden.py schreibt die
Vergleichswerte nach godot/tests/golden/kern_basis.json, godot/tests/test_kern_basis.gd prueft.

Festlegungen (Kapitel 04, Abschnitte 6 bis 8; wo der Kanon nur Worte hat, VORSCHLAG Claude):

Zufall (04, 8.2): u = (erste 7 Bytes von SHA-256("seed|strom|anlass|tag|zaehler") als
  vorzeichenlose Ganzzahl, gross-endian) mod 10.000.000 / 10.000.000. Sieben statt acht Bytes,
  weil GDScript nur vorzeichenbehaftete 64-Bit-Ganzzahlen kennt. SHA-256 statt BLAKE2b, weil
  Godot BLAKE2b nicht anbietet (04, 8.3).

Kalender (Kanon welt.kalender, wie preissim.tag_aus_spieltag): Spieltag 1 = Montag,
  1. Oktober, Jahr 1; 7 Tage je Woche, 28 je Monat, 336 je Jahr; Markttag = (Spieltag - 1) * 7.

Protokoll: Ereignisse sind {nr, tag, markttag, id, parameter}; Parameter nur Ganzzahlen,
  Wahrheitswerte, Texte und null. Parameter vom Kanon-Typ betrag_eur stehen als ganze Euro im
  Protokoll, Typ prozent in Hundertsteln (12,5 % = 1250); Geld im Spielstand bleibt in Cent.
  Pruefsumme = SHA-256 ueber die kanonische Schreibweise (Schluessel sortiert, keine
  Leerzeichen) aller Ereignisse.

Rundung: teile_gerundet(a, b) = ganzzahlig, halb weg von null. Python round() rundet auf die
  gerade Zahl, GDScript round() weg von null - beide sind deshalb im Kern verboten.

Statistik (Kanon statistiken, Feld 'art'):
  zaehler     Anzahl der Ereignisse aus aus_ereignissen (mit filter, falls gesetzt)
  summe       Summe des Parameters 'bezug'
  maximum     groesster Wert von 'bezug' (null, wenn es keinen gibt)
  verhaeltnis mit 'bezug': Mittelwert von 'bezug' (gleiche Einheit); ohne 'bezug' und zwei
              Ereignissen: Anzahl erstes / Anzahl zweites in Hundertstel-Prozent
  serie       zwei Ereignisse: laengste Kette des ersten, unterbrochen vom zweiten.
              Ein Ereignis: braucht eine Zaehlbedingung, die der Kanon noch nicht als Daten
              fuehrt -> Wert None, Liste in nicht_berechenbar(). OFFENER PUNKT fuer K3/K8.
  Statistiken mit Einheit 'prozent' stehen in Hundertsteln; Grenzen im trigger_schema sind ganze
  Prozent und werden dafuer mit 100 multipliziert.

Bedingungen (Kanon trigger_schema): ereignis, statistik, und, oder, nicht wie beschrieben;
  folge: es gibt Ereignisnummern i1 < i2 < ..., so dass Bedingung k auf den Ereignissen
         (i_{k-1}, i_k] erfuellt ist;
  zeitfenster: es gibt ein volles Fenster aus 'tage' Spieltagen (bzw. 'markttage'), das am
         heutigen Tag oder frueher endet, in dem die Bedingung auf genau den Ereignissen des
         Fensters erfuellt ist. Volle Fenster beginnen fruehestens an Tag 1.
"""
from __future__ import annotations

import hashlib
import json

# --------------------------------------------------------------------------- Rundung

def teile_gerundet(a: int, b: int) -> int:
    """a / b ganzzahlig, halb weg von null, fuer b > 0. Gleich in Python und GDScript."""
    if b <= 0:
        raise ValueError("Nenner muss positiv sein")
    betrag = (2 * abs(a) + b) // (2 * b)
    return -betrag if a < 0 else betrag


# --------------------------------------------------------------------------- Zufall

def zufall(seed: str, strom: str, anlass: str, tag: int, zaehler: int = 0) -> float:
    text = f"{seed}|{strom}|{anlass}|{int(tag)}|{int(zaehler)}"
    roh = hashlib.sha256(text.encode("utf-8")).digest()[:7]
    return (int.from_bytes(roh, "big") % 10_000_000) / 10_000_000.0


# --------------------------------------------------------------------------- Kalender

def datum(spieltag: int, kanon: dict, faktor: int = 7) -> dict:
    kal = kanon["welt"]["kalender"]
    n = max(1, int(spieltag))
    je_monat, je_jahr = kal["tage_pro_monat"], kal["tage_pro_jahr"]
    monat_index = ((n - 1) // je_monat + kal["monate"].index("oktober")) % kal["monate_pro_jahr"]
    return {
        "spieltag": n,
        "markttag": (n - 1) * faktor,
        "jahr": (n - 1) // je_jahr + 1,
        "monat": monat_index + 1,
        "monatsname": kal["monate"][monat_index],
        "tag_im_monat": (n - 1) % je_monat + 1,
        "woche_im_monat": ((n - 1) % je_monat) // kal["tage_pro_woche"] + 1,
        "wochentag": kal["wochentage"][(n - 1) % kal["tage_pro_woche"]],
        "jahreszeit": next(z for z, ms in kal["jahreszeiten"].items() if kal["monate"][monat_index] in ms),
    }


def spieltag_aus_markttag(markttag: int, faktor: int = 7) -> int:
    return int(markttag) // faktor + 1


# --------------------------------------------------------------------------- kanonische Schreibweise

def kanonisch(wert) -> str:
    """Eindeutige Textform fuer Pruefsummen. Fliesskommazahlen sind verboten (Geld in Cent)."""
    if isinstance(wert, bool):
        return "true" if wert else "false"
    if wert is None:
        return "null"
    if isinstance(wert, int):
        return str(wert)
    if isinstance(wert, float):
        raise TypeError(f"Fliesskommazahl im Protokoll: {wert!r} - Geld in Cent als Ganzzahl fuehren")
    if isinstance(wert, str):
        return json.dumps(wert, ensure_ascii=False)
    if isinstance(wert, (list, tuple)):
        return "[" + ",".join(kanonisch(w) for w in wert) + "]"
    if isinstance(wert, dict):
        return "{" + ",".join(json.dumps(str(k), ensure_ascii=False) + ":" + kanonisch(wert[k])
                              for k in sorted(wert)) + "}"
    raise TypeError(f"Nicht erlaubter Typ im Protokoll: {type(wert).__name__}")


# --------------------------------------------------------------------------- Protokoll

class Protokoll:
    def __init__(self, kanon: dict):
        self.ereignisse: list[dict] = []
        self._kanon = {e["id"]: e for e in kanon["ereignisse"]}

    def schreibe(self, tag: int, markttag: int, ereignis_id: str, parameter: dict | None = None) -> dict:
        if ereignis_id not in self._kanon:
            raise KeyError(f"Ereignis {ereignis_id!r} steht nicht im Kanon")
        parameter = dict(parameter or {})
        erlaubt = self._kanon[ereignis_id].get("parameter", {})
        for name in parameter:
            if name not in erlaubt:
                raise KeyError(f"Parameter {name!r} gibt es bei {ereignis_id!r} nicht")
        kanonisch(parameter)  # prueft die Typen
        e = {"nr": len(self.ereignisse) + 1, "tag": int(tag), "markttag": int(markttag),
             "id": ereignis_id, "parameter": parameter}
        self.ereignisse.append(e)
        return e

    def pruefsumme(self) -> str:
        return hashlib.sha256(kanonisch(self.ereignisse).encode("utf-8")).hexdigest()


# --------------------------------------------------------------------------- Statistik

def _passt(e: dict, filter_: dict | None) -> bool:
    return all(e["parameter"].get(k) == v for k, v in (filter_ or {}).items())


def statistik(definition: dict, ereignisse: list[dict]):
    """Wert einer Statistik aus einer Ereignisliste; None, wenn nicht berechenbar."""
    art, quellen = definition["art"], definition["aus_ereignissen"]
    bezug, filt = definition.get("bezug"), definition.get("filter")
    passend = [e for e in ereignisse if e["id"] in quellen and _passt(e, filt)]
    if art == "zaehler":
        return len(passend)
    if art in ("summe", "maximum") and not bezug:
        return None   # ohne Bezugsfeld nicht berechenbar - nie stillschweigend 0
    werte = [e["parameter"][bezug] for e in passend
             if bezug and isinstance(e["parameter"].get(bezug), int)
             and not isinstance(e["parameter"].get(bezug), bool)]
    if art == "summe":
        return sum(werte)
    if art == "maximum":
        return max(werte) if werte else None
    if art == "verhaeltnis":
        if bezug:
            return teile_gerundet(sum(werte), len(werte)) if werte else None   # Einheit von bezug
        if len(quellen) == 2:
            oben = sum(1 for e in passend if e["id"] == quellen[0])
            unten = sum(1 for e in passend if e["id"] == quellen[1])
            return teile_gerundet(oben * 10000, unten) if unten else None      # Hundertstel-Prozent
        return None
    if art == "serie":
        if len(quellen) != 2:
            return None
        beste = lauf = 0
        for e in passend:
            if e["id"] == quellen[0]:
                lauf += 1
                beste = max(beste, lauf)
            else:
                lauf = 0
        return beste
    raise ValueError(f"unbekannte Statistik-Art {art!r}")


def nicht_berechenbar(kanon: dict) -> list[str]:
    """Statistiken, die das Grundgeruest mangels Zaehlbedingung in den Daten nicht rechnet."""
    aus = []
    for s in kanon["statistiken"]:
        n, art, bezug = len(s["aus_ereignissen"]), s["art"], s.get("bezug")
        if (art == "serie" and n != 2) \
                or (art == "verhaeltnis" and not bezug and n != 2) \
                or (art in ("summe", "maximum") and not bezug):
            aus.append(s["id"])
    return aus


# --------------------------------------------------------------------------- Bedingungen

def erfuellt(bed: dict, ereignisse: list[dict], kanon_statistiken: dict, heute: int) -> bool:
    form = bed["form"]
    if form == "ereignis":
        n = sum(1 for e in ereignisse if e["id"] == bed["ereignis"] and _passt(e, bed.get("filter")))
        return n >= bed.get("anzahl", 1)
    if form == "statistik":
        wert = statistik(kanon_statistiken[bed["statistik"]], ereignisse)
        if wert is None:
            return False
        if "min" in bed and wert < _als_einheit(bed["min"], kanon_statistiken[bed["statistik"]]):
            return False
        if "max" in bed and wert > _als_einheit(bed["max"], kanon_statistiken[bed["statistik"]]):
            return False
        return True
    if form == "und":
        return all(erfuellt(b, ereignisse, kanon_statistiken, heute) for b in bed["bedingungen"])
    if form == "oder":
        return any(erfuellt(b, ereignisse, kanon_statistiken, heute) for b in bed["bedingungen"])
    if form == "nicht":
        return not erfuellt(bed["bedingung"], ereignisse, kanon_statistiken, heute)
    if form == "folge":
        start = 0
        for b in bed["bedingungen"]:
            gefunden = None
            if b["form"] == "ereignis":
                # Gleiches Ergebnis wie die Schleife unten, in einem Durchgang (kleinstes Ende mit erreichter Anzahl).
                n = 0
                for i in range(start, len(ereignisse)):
                    e = ereignisse[i]
                    if e["id"] == b["ereignis"] and _passt(e, b.get("filter")):
                        n += 1
                        if n >= b.get("anzahl", 1):
                            gefunden = i + 1
                            break
            else:
                for ende in range(start + 1, len(ereignisse) + 1):
                    if erfuellt(b, ereignisse[start:ende], kanon_statistiken, heute):
                        gefunden = ende
                        break
            if gefunden is None:
                return False
            start = gefunden
        return True
    if form == "zeitfenster":
        schluessel = "tage" if "tage" in bed else "markttage"
        laenge = int(bed[schluessel])
        feld = "tag" if schluessel == "tage" else "markttag"
        jetzt = heute if schluessel == "tage" else (heute - 1) * 7
        erster = 1 if schluessel == "tage" else 0
        for ende in range(erster + laenge - 1, jetzt + 1):
            anfang = ende - laenge + 1
            fenster = [e for e in ereignisse if anfang <= e[feld] <= ende]
            if erfuellt(bed["bedingung"], fenster, kanon_statistiken, heute):
                return True
        return False
    raise ValueError(f"unbekannte Form {form!r}")


def _als_einheit(grenze, definition: dict) -> int:
    """Prozent-Statistiken stehen in Hundertsteln; Grenzen im Kanon sind ganze Prozent."""
    if definition.get("einheit") == "prozent":
        return int(grenze) * 100
    return int(grenze)
