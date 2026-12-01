#!/usr/bin/env python3
"""Drehbuch (Markdown) -> daten/drehbuch.json, Deutsch und Englisch parallel.

Quellen (Kapitel K4a/K4b), je Sprache eine Datei mit GLEICHEM Aufbau:
    docs/kapitel/K4a-Drehbuch-Hauptgeschichte.md      docs/kapitel/en/K4a-Script-Main-Story.md
    docs/kapitel/K4b-Drehbuch-Nebenquests.md          docs/kapitel/en/K4b-Script-Side-Quests.md

Format (Vorschlag Claude, K4a "Lesehilfe"):
    ### Titel (`szenen_id`)                 neue Szene; ## Ueberschrift ohne ID beginnt einen Abschnitt
    **Ort · Zeit.** *erste Zeile*           art "ort"
    *Regie*                                  art "regie"; *[...]* ist eine Notiz fuer Entwickler ("notiz")
    **Name:** Text / **Name** *(Regie):* Text   art "rede" mit Figur-ID
    ▸ Antwort                                art "antwort"; der Rest des ABSATZES ist ihr Zweig
    > Zeile                                  art "schrift" (Brief, Notiz), aufeinanderfolgend zusammengefasst
    | Tabelle |                              art "tabelle"
    - Punkt                                  art "liste"
    ⟶ Hinweis                                art "hinweis"
    `[wenn ...]` / `[sonst]` / `[ende]`      Variantenblock (eigener Absatz); endet spaetestens mit der Szene

Deutsch und Englisch werden Eintrag fuer Eintrag zusammengefuehrt. Weicht der Aufbau ab (andere
Art, andere Figur, andere Anzahl), ist das ein Fehler - so kann keine Zeile in einer Sprache fehlen.

    python3 tools/baue_drehbuch.py            # schreiben
    python3 tools/baue_drehbuch.py --pruefe   # Exit 1, wenn daten/drehbuch.json veraltet ist
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
PROJEKT = os.path.dirname(HIER)
KAPITEL = os.path.join(PROJEKT, "docs", "kapitel")
ZIEL = os.path.join(PROJEKT, "daten", "drehbuch.json")

QUELLEN = [
    ("hauptgeschichte", "K4a-Drehbuch-Hauptgeschichte.md", os.path.join("en", "K4a-Script-Main-Story.md")),
    ("nebenquests", "K4b-Drehbuch-Nebenquests.md", os.path.join("en", "K4b-Script-Side-Quests.md")),
]

# Sprechername (wie im Text) -> Kanon-Person. Beide Sprachen benutzen dieselben Eigennamen.
SPRECHER = {
    "Greta": "greta_dornegg", "Lena": "lena_dornegg", "Bruno": "bruno_kessel", "Elfi": "elfi_trommer",
    "Jonas": "jonas_wiegand", "Teichmann": "rolf_teichmann", "Vera": "vera_halm", "Vera Halm": "vera_halm",
    "Ilka": "ilka_marosch", "Mila": "mila_brehm", "Mila Brehm": "mila_brehm", "Hanne": "hanne_pries",
    "Hanne Pries": "hanne_pries", "Sibel": "sibel_arlan", "Sibel Arlan": "sibel_arlan", "Küll": "matthias_kuell",
    "Kuell": "matthias_kuell", "Tarek": "tarek_sonnberg", "Derya": "derya_kolbe", "Udo": "udo_lenkeit",
    "Lenkeit": "udo_lenkeit", "Norbert": "norbert_sahm", "Paula": "paula_renk", "Walter": "walter_dornegg",
}
# Sprecher ohne Kanon-Person (bleiben ohne Namen, Weltbibel Abschnitt 6): Text -> feste ID
OHNE_PERSON = {
    "Nordkranz-Einkäufer": "nordkranz_einkaeufer", "Nordkranz buyer": "nordkranz_einkaeufer",
    "Die Witwe": "witwe", "The widow": "witwe", "Der Sohn": "sohn_schartenhof", "The son": "sohn_schartenhof",
    "Der Rentner": "rentner_kranweg", "The pensioner": "rentner_kranweg",
    "Die Enkelin": "enkelin_landarzt", "The granddaughter": "enkelin_landarzt",
    "Der Sammler": "sammler_lindhafen", "The collector": "sammler_lindhafen",
    "Jonas' Mutter": "mutter_jonas", "Jonas's mother": "mutter_jonas",
    "Die Kollegin": "kollegin_pries", "The colleague": "kollegin_pries",
    "Der Kunde": "kunde_leserbrief", "The customer": "kunde_leserbrief",
}

RE_SZENE = re.compile(r"^###\s+(?P<titel>.+?)\s*\(`(?P<id>[a-z0-9_]+)`[^)]*\)\s*$")
RE_ABSCHNITT = re.compile(r"^##\s+(?P<titel>.+?)\s*(?:\(`(?P<id>[a-z0-9_]+)`\))?\s*$")
RE_REDE = re.compile(r"^\*\*(?P<name>[^*:]+?)(?::)?\*\*(?:\s*\*\((?P<regie>.*?)\):\*)?\s*:?\s*(?P<text>.*)$")
RE_ORT = re.compile(r"^\*\*(?P<ort>[^*]+?\.)\*\*\s*(?P<rest>.*)$")
RE_MARKE = re.compile(r"^`\[(?P<inhalt>wenn .*|if .*|sonst|else|ende|end)\]`$")


class Fehler(Exception):
    pass


def _figur(name: str) -> tuple[str, bool]:
    name = name.strip()
    if name in SPRECHER:
        return SPRECHER[name], True
    if name in OHNE_PERSON:
        return OHNE_PERSON[name], False
    raise Fehler(f"unbekannter Sprecher {name!r}")


def _zeile(z: str) -> dict:
    """Eine Textzeile in einen Eintrag verwandeln (ohne Zweige und Varianten)."""
    if z.startswith("▸"):
        rest = z[1:].strip()
        mo = re.match(r"^`([a-z0-9_]+)=([a-z0-9_]+)`\s*(.*)$", rest)
        if mo:  # Entscheidungsoption: `entscheidung=wahl` (K4b-Format, IDs aus quests.json)
            return {"art": "antwort", "entscheidung": mo.group(1), "wahl": mo.group(2), "text": mo.group(3)}
        return {"art": "antwort", "text": rest}
    if z.startswith("⟶"):
        return {"art": "hinweis", "text": z[1:].strip()}
    if z.startswith(">"):
        return {"art": "schrift", "text": z[1:].strip()}
    if z.startswith("|"):
        return {"art": "tabelle", "zeilen": [z]}
    if z.lstrip().startswith("- "):
        return {"art": "liste", "punkte": [z.lstrip()[2:].strip()]}
    if z.startswith("*[") and z.endswith("]*"):
        return {"art": "notiz", "text": z[2:-2].strip()}
    m = RE_ORT.match(z)
    if m and ("·" in m.group("ort") or m.group("rest").startswith("*")) and not m.group("ort").startswith(("Entscheidung", "Decision")):
        ort = m.group("ort")
        if ort.endswith(".") and not ort.endswith(("a.m.", "p.m.")):
            ort = ort[:-1]
        return {"art": "ort", "ort": ort, "text": m.group("rest").strip("* ")}
    m = RE_REDE.match(z)
    if m and z.startswith("**") and (m.group("name").strip() in SPRECHER or m.group("name").strip() in OHNE_PERSON):
        figur, kanon = _figur(m.group("name"))
        e = {"art": "rede", "figur": figur, "sprecher": m.group("name").strip(), "text": m.group("text").strip()}
        if not kanon:
            e["ohne_kanonperson"] = True
        if m.group("regie"):
            e["regie"] = m.group("regie").strip()
        return e
    if z.startswith("*") and z.endswith("*"):
        return {"art": "regie", "text": z.strip("*").strip()}
    return {"art": "text", "text": z}


def _absatz(zeilen: list[str]) -> list[dict]:
    """Ein Absatz: Zeilen zu Eintraegen; Tabellen, Listen und Schrift zusammenfassen; Antwortzweige."""
    roh: list[dict] = []
    for z in zeilen:
        e = _zeile(z)
        if roh and e["art"] == roh[-1]["art"] and e["art"] in ("tabelle", "liste"):
            key = "zeilen" if e["art"] == "tabelle" else "punkte"
            roh[-1][key] += e[key]
            continue
        if roh and e["art"] == "schrift" and roh[-1]["art"] == "schrift":
            roh[-1]["text"] += "\n" + e["text"]
            continue
        roh.append(e)
    for e in roh:
        if e["art"] == "tabelle":
            e["zeilen"] = [[c.strip() for c in r.strip().strip("|").split("|")] for r in e["zeilen"]
                           if not re.match(r"^\|[\s:|-]+\|$", r.strip())]
    aus: list[dict] = []
    for e in roh:
        # Der Zweig einer Antwort ist der Rest ihres Absatzes bis zur naechsten Antwort.
        if aus and aus[-1]["art"] == "antwort" and e["art"] != "antwort":
            aus[-1].setdefault("zweig", []).append(e)
        else:
            aus.append(e)
    return aus


def lies(pfad: str) -> list[dict]:
    """Markdown -> Liste von Szenen {id, titel, abschnitt, eintraege}."""
    text = open(pfad, encoding="utf-8").read()
    szenen: list[dict] = []
    abschnitt = ""
    aktuell: dict | None = None
    absaetze: list[list[str]] = []
    puffer: list[str] = []
    for zeile in text.split("\n") + [""]:
        if not zeile.strip():
            if puffer:
                absaetze.append(puffer)
                puffer = []
            continue
        if zeile.startswith("#") or zeile.strip() == "---":
            # Ueberschriften und Trennlinien sind immer ein eigener Absatz
            if puffer:
                absaetze.append(puffer)
            absaetze.append([zeile.rstrip()])
            puffer = []
            continue
        puffer.append(zeile.rstrip())
    for absatz in absaetze:
        kopf = absatz[0]
        m = RE_SZENE.match(kopf)
        if m:
            aktuell = {"id": m.group("id"), "titel": m.group("titel").strip(), "abschnitt": abschnitt,
                       "eintraege": [], "_variante": None}
            me = re.search(r"(?:Entscheidung|decision) `([a-z0-9_]+)`", kopf)
            if me:
                aktuell["entscheidung"] = me.group(1)
            szenen.append(aktuell)
            absatz = absatz[1:]
            if not absatz:
                continue
        elif kopf.startswith("## ") or kopf.startswith("# "):
            ma = RE_ABSCHNITT.match(kopf)
            abschnitt = (ma.group("id") if ma and ma.group("id") else kopf.lstrip("# ").strip())
            aktuell = None
            continue
        elif kopf.startswith("### "):
            if abschnitt.startswith(("prolog", "akt_", "enden", "nq_", "art_")):
                raise Fehler(f"Szenenueberschrift ohne ID: {kopf!r}")
            aktuell = None
            continue
        elif kopf == "---":
            aktuell = None
            continue
        if aktuell is None:
            continue
        mm = RE_MARKE.match(absatz[0].strip())
        if mm:
            rest = absatz[1:]
            inhalt = mm.group("inhalt")
            if inhalt in ("ende", "end"):
                aktuell["_variante"] = None
            elif inhalt in ("sonst", "else"):
                if aktuell["_variante"] is None:
                    raise Fehler(f"{aktuell['id']}: [sonst] ohne [wenn]")
                aktuell["_variante"]["faelle"].append({"bedingung": "sonst", "eintraege": []})
            else:
                if aktuell["_variante"] is None:
                    aktuell["_variante"] = {"art": "variante", "faelle": []}
                    aktuell["eintraege"].append(aktuell["_variante"])
                bedingung = re.sub(r"^(wenn|if)\s+", "", inhalt)
                aktuell["_variante"]["faelle"].append({"bedingung": bedingung, "eintraege": []})
            if not rest:
                continue
            absatz = rest
        ziel = aktuell["_variante"]["faelle"][-1]["eintraege"] if aktuell["_variante"] else aktuell["eintraege"]
        ziel.extend(_absatz(absatz))
    for s in szenen:
        s.pop("_variante", None)
    return szenen


# ------------------------------------------------------------------ Zusammenfuehren
TEXTFELDER = ("text", "regie", "ort", "bedingung", "sprecher")


# Entwicklernotizen erkennt man am deutschen Text: Ausloeser-Saetze und Verweise auf IDs.
NOTIZ_ANFAENGE = ("Ausgelöst", "Wird angeboten", "Wird beim", "Bei der ersten", "Am zweiten Spieltag",
                  "Am dritten Spieltag", "Der Prolog ist", "Der Epilog wird", "Die Wahl (aus", "Das Bieten läuft",
                  "Das Spiel zeigt jetzt", "Die Wirkungen beider", "Erste Entscheidung", "Zweite Entscheidung",
                  "Entscheidung", "In jedem Fall schreibt", "Die Hauptgeschichte endet", "Ab jetzt tragen")
RE_VERWEIS = re.compile(r"\s*\([^()]*`[^()]*\)")


def _fuer_spieler(e: dict) -> dict:
    """Klammern mit ID-Verweisen aus Spielertext entfernen; reine Entwicklerzeilen werden 'notiz'."""
    if e.get("art") == "liste" and any("`" in p for p in e["punkte_de"]):
        return {"art": "notiz", "text_de": "\n".join(e["punkte_de"]), "text_en": "\n".join(e["punkte_en"])}
    if e.get("art") not in ("regie", "text", "hinweis", "rede", "antwort", "schrift", "ort"):
        return e
    original = {k: e[k] for k in ("text_de", "text_en") if k in e}
    for k in original:
        if e["art"] != "notiz":
            e[k] = RE_VERWEIS.sub("", e[k]).strip()
    if original and not e.get("text_de", "x").strip("*() ") and e["art"] in ("regie", "text"):
        e.update(original)  # reine Verweiszeile: als Notiz behalten, nicht leer anzeigen
        e["art"] = "notiz"
        return e
    if e["art"] in ("regie", "text") and (e["text_de"].startswith(NOTIZ_ANFAENGE) or "`" in e["text_de"]
                                          or e["text_de"].startswith("**Entscheidung")):
        e["art"] = "notiz"
    return e


def _verbinde(de, en, pfad: str):
    if isinstance(de, list):
        if not isinstance(en, list) or len(de) != len(en):
            raise Fehler(f"{pfad}: {len(de)} Eintraege deutsch, "
                         f"{len(en) if isinstance(en, list) else '?'} englisch")
        return [_verbinde(a, b, f"{pfad}[{i}]") for i, (a, b) in enumerate(zip(de, en))]
    if isinstance(de, dict):
        if de.get("art") != en.get("art"):
            raise Fehler(f"{pfad}: Art {de.get('art')!r} deutsch, {en.get('art')!r} englisch")
        if de.get("figur") != en.get("figur"):
            raise Fehler(f"{pfad}: Figur {de.get('figur')!r} deutsch, {en.get('figur')!r} englisch")
        if set(de) != set(en):
            raise Fehler(f"{pfad}: Felder {sorted(set(de) ^ set(en))} nur in einer Sprache")
        aus = {}
        for k in de:
            if k in TEXTFELDER:
                aus[k + "_de"] = de[k]
                aus[k + "_en"] = en[k]
            elif k in ("zeilen", "punkte"):
                if len(de[k]) != len(en[k]):
                    raise Fehler(f"{pfad}.{k}: {len(de[k])} deutsch, {len(en[k])} englisch")
                aus[k + "_de"], aus[k + "_en"] = de[k], en[k]
            elif k in ("art", "figur", "id", "ohne_kanonperson", "abschnitt", "entscheidung", "wahl"):
                aus[k] = de[k]
            elif k == "titel":
                aus["titel_de"], aus["titel_en"] = de[k], en[k]
            else:
                aus[k] = _verbinde(de[k], en[k], f"{pfad}.{k}")
        return _fuer_spieler(aus)
    return de


def baue() -> dict:
    teile = {}
    for name, de_datei, en_datei in QUELLEN:
        de_pfad, en_pfad = os.path.join(KAPITEL, de_datei), os.path.join(KAPITEL, en_datei)
        if not os.path.isfile(de_pfad):
            continue
        de = lies(de_pfad)
        if not os.path.isfile(en_pfad):
            raise Fehler(f"englische Fassung fehlt: {en_datei}")
        en = lies(en_pfad)
        ids_de, ids_en = [s["id"] for s in de], [s["id"] for s in en]
        if ids_de != ids_en:
            raise Fehler(f"{name}: Szenenfolge weicht ab: nur deutsch {sorted(set(ids_de) - set(ids_en))}, "
                         f"nur englisch {sorted(set(ids_en) - set(ids_de))}, oder andere Reihenfolge")
        if len(set(ids_de)) != len(ids_de):
            raise Fehler(f"{name}: doppelte Szenen-ID")
        teile[name] = [_verbinde(a, b, f"{name}.{a['id']}") for a, b in zip(de, en)]
    return {"_hinweis": "ERZEUGT von tools/baue_drehbuch.py aus docs/kapitel/K4a/K4b (deutsch) und "
                        "docs/kapitel/en/ (englisch). Nicht von Hand aendern.",
            "version": 1, "regelversion": "autohaus_regeln_v1", "stand": "2026-11-28", **teile}


def als_text(daten: dict) -> str:
    return json.dumps(daten, ensure_ascii=False, indent=1) + "\n"


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--pruefe", action="store_true")
    a = p.parse_args(argv)
    try:
        soll = als_text(baue())
    except Fehler as f:
        print(f"FEHLER: {f}")
        return 1
    if a.pruefe:
        ist = open(ZIEL, encoding="utf-8").read() if os.path.isfile(ZIEL) else ""
        print("AKTUELL: daten/drehbuch.json entspricht dem Drehbuch." if ist == soll
              else "VERALTET: python3 tools/baue_drehbuch.py")
        return 0 if ist == soll else 1
    open(ZIEL, "w", encoding="utf-8").write(soll)
    d = json.loads(soll)
    print("GESCHRIEBEN: daten/drehbuch.json - " + ", ".join(f"{k}: {len(v)} Szenen" for k, v in d.items()
                                                           if isinstance(v, list)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
