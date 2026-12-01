#!/usr/bin/env python3
"""Lasttest ueber drei Spieljahre mit dem Story-Bot und allen Systemen (AP43, ap_lasttest_balance).

Spielt je Seed 1.008 Spieltage (drei Marktjahre zu 336 Spieltagen) im aktuellen Spielmodus. Der Bot handelt wie in
den Kalibrierungstests, nimmt jeden angebotenen Nebenauftrag an und entscheidet ihn mit der ersten Option, sobald
seine uebrigen Schritte erfuellt sind. Je Quartal (84 Spieltage) werden Kasse, Betriebsvermoegen, Umsatzrendite,
Bestand, Protokolllaenge und Rechenzeit festgehalten; am Ende prueft das Werkzeug Invarianten (wie beim Laden eines
Spielstands) und die Leitplanken: Umsatzrendite im Zielband, kein Vermoegen aus dem Nichts, Schnappschuss
verlustfrei.

    python3 tools/lasttest.py                    # drei Seeds, drei Jahre, Bericht als Tabelle
    python3 tools/lasttest.py --jahre 1 --seeds a b   # kuerzer
    python3 tools/lasttest.py --json bericht.json
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)

import kern_ref as K  # noqa: E402
import spiel_ref as S  # noqa: E402
from test_spiel_ref import DREHBUCH, KANON_KERN, MODELL, QUESTS, VERHANDLUNG  # noqa: E402

SPIELTAGE_JE_JAHR = 336
QUARTAL = 84
ZIELBAND_PROZENT = (-2.0, 6.0)  # wie test_spiel_ref.V8Betrieb.test_kennzahlen_im_zielband


def invarianten(s: S.Spiel) -> list[str]:
    """Dieselben Pruefungen wie dienste/spielstand.gd invarianten() nach dem Laden."""
    fehler, ids = [], set()
    for p in s.bestand + s.verkauft:
        if p["id"] in ids:
            fehler.append("fahrzeug_doppelt")
        ids.add(p["id"])
    nummern = [int(i[1:]) for i in ids if i.startswith("f") and i[1:].isdigit()]
    if nummern and max(nummern) > s.zaehler["fahrzeug"]:
        fehler.append("zaehler_fahrzeug")
    angebote = [a["id"] for a in s.angebote]
    if len(angebote) != len(set(angebote)):
        fehler.append("angebot_doppelt")
    bestand = {p["id"] for p in s.bestand}
    if any(w["fahrzeug"] not in bestand and not str(w["fahrzeug"]).startswith("c") for w in s.werkstatt):
        fehler.append("werkstatt_ohne_fahrzeug")
    if s.protokoll.ereignisse and s.protokoll.ereignisse[-1]["markttag"] > s.markttag:
        fehler.append("protokoll_aus_der_zukunft")
    return fehler


def _nebenauftraege(s: S.Spiel, fuehre) -> None:
    for qid, z in list(s.nebenquests.items()):
        if z["status"] == "angeboten":
            fuehre({"art": "nebenquest", "auftrag": qid, "annehmen": True})
        elif z["status"] == "angenommen":
            q = next(x for x in s.quests["nebenquests"] if x["id"] == qid)
            offen = [st for st in q["schritte"] if st["id"] not in z["schritte"]
                     and st["trigger"].get("ereignis") != "quest_entscheidung_getroffen"]
            if not offen:
                for e in q["entscheidungen"]:
                    if f"{qid}.{e['id']}" not in s.entscheidungen:
                        fuehre({"art": "entscheiden", "auftrag": qid, "entscheidung": e["id"],
                                "wahl": e["optionen"][0]["id"]})


def _summen(s: S.Spiel) -> dict:
    """Wie test_kennzahlen_im_zielband: Rohertrag, Deckungsbeitrag nach Standkosten, Umsatz, Standtage."""
    roh = db = umsatz = tage = 0
    for x in s.verkauft:
        r = x["vk_cent"] - x["ek_cent"] - x["reparatur_cent"] - x["steuer_cent"] - x["ruecklage_cent"]
        roh += r
        db += r - x["standkosten_cent"]
        umsatz += x["vk_cent"]
        tage += x["markttage"]
    return {"roh": roh, "db": db, "umsatz": umsatz, "tage": tage, "n": len(s.verkauft)}


def _kredit(s: S.Spiel) -> None:
    """Wie ein umsichtiger Haendler: unter der Reserve die Kreditlinie nutzen (60 Prozent des Bestandswerts, K1),
    ueber der doppelten Reserve tilgen. Nur fuer die Messung, keine Spielregel."""
    reserve = s.konfig["bot_reserve_cent"]
    frei = s.kreditlinie_cent() - s.kreditschuld_cent()
    if s.kasse_cent < reserve and frei >= 100_000:
        s.befehl({"art": "kredit_aufnehmen", "betrag_cent": min(frei, 2 * reserve - s.kasse_cent)})
    elif s.kredit and s.kasse_cent > 3 * reserve:
        s.befehl({"art": "kredit_tilgen", "betrag_cent": s.kasse_cent - 2 * reserve})


SAISON_SCHWELLE_PROMILLE = 1000  # Vorschlag (Claude): unter Durchschnitt der naechsten zwei Monate gilt als Tief
SAISON_HOF_ANTEIL = 0.5  # im Tief haelt der Bot den Hof hoechstens halb voll


def _saison_filter(s: S.Spiel, befehle: list[dict]) -> list[dict]:
    """Saisonplanung des Bots (AUT-5, nur Messung, keine Spielregel): Liegt der Saisonfaktor eines Segments in den
    naechsten zwei Monaten im Mittel unter dem Jahresmittel, kauft der Bot dieses Segment nur, solange der Hof
    hoechstens halb voll ist. So bindet er im Wintertief kein Kapital in Autos, die lange stehen."""
    grenze = s.stellplatz_grenze()
    if grenze is None:
        return befehle
    kal = s.marktkalender()["segmente"]
    am_hof = s.am_hof()
    raus = []
    for b in befehle:
        if b["art"] != "kaufen":
            raus.append(b)
            continue
        a = next((x for x in s.angebote if x["id"] == b["angebot"]), None)
        seg = a["fahrzeug"]["segment"] if a else None
        sp = kal.get(seg, {}).get("saison_promille", [1000, 1000, 1000])
        tief = (sp[1] + sp[2]) / 2 < SAISON_SCHWELLE_PROMILLE
        if tief and am_hof >= int(grenze) * SAISON_HOF_ANTEIL:
            continue
        am_hof += 1
        raus.append(b)
    return raus


def spiele(seed: str, spieltage: int, konfig: dict | None = None, kredit: bool = False, saison: bool = False) -> dict:
    s = S.Spiel(seed, MODELL, KANON_KERN, dict(konfig if konfig is not None else S.SPIELMODUS), QUESTS, VERHANDLUNG)
    start = time.time()
    quartale, vorher, fix = [], {"db": 0, "umsatz": 0, "fix": 0, "zeit": start}, 0
    # dieselbe Schleife wie spiel_ref.spiele_bot (Gespraeche in jedem Markttakt, drei Durchgaenge mit Diagnose),
    # dazu je Spieltag die Nebenauftraege
    for tag in range(spieltage):
        for takt in range(s.faktor):
            if takt == 0:
                for b in S.bot_geschichte(s, DREHBUCH):
                    s.befehl(b)
                if not s.ist_ruhetag():
                    _nebenauftraege(s, s.befehl)
                    if kredit:
                        _kredit(s)
                S.bot_auktion(s, s.befehl)
                for _ in range(3 if s.konfig.get("diagnose", False) else 1):
                    bef = S.bot_befehle(s)
                    for b in (_saison_filter(s, bef) if saison else bef):
                        s.befehl(b)
            S.bot_gespraech(s, s.befehl, False)
            for b in S.bot_nach_kauf(s):
                s.befehl(b)
            fix += s.fixkosten_je_markttag_cent()  # Fixkosten des jeweiligen Rangs
            s.schritt()
        if (tag + 1) % QUARTAL == 0:
            sm = _summen(s)
            q_umsatz = sm["umsatz"] - vorher["umsatz"]
            q_ergebnis = (sm["db"] - vorher["db"]) - (fix - vorher["fix"])
            jetzt = time.time()
            quartale.append({"quartal": len(quartale) + 1, "spieltag": s.spieltag, "kasse_eur": s.kasse_cent // 100,
                             "vermoegen_eur": s.vermoegen_cent() // 100, "verkauft": len(s.verkauft),
                             "bestand": len(s.bestand), "rendite_prozent": round(q_ergebnis * 100 / q_umsatz, 2)
                             if q_umsatz else 0.0, "ereignisse": len(s.protokoll.ereignisse),
                             "sekunden": round(jetzt - vorher["zeit"], 1)})
            vorher = {"db": sm["db"], "umsatz": sm["umsatz"], "fix": fix, "zeit": jetzt}
    sm = _summen(s)
    umsatz, ergebnis = sm["umsatz"], sm["db"] - fix
    t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
    return {"seed": seed, "spieltage": spieltage, "sekunden": round(time.time() - start, 1),
            "umsatzrendite_prozent": round(ergebnis * 100 / umsatz, 2) if umsatz else 0.0,
            "rohertrag_prozent": round(sm["roh"] * 100 / umsatz, 2) if umsatz else 0.0,
            "standtage_mittel": round(sm["tage"] / sm["n"], 1) if sm["n"] else 0.0,
            "verkauft": len(s.verkauft), "kasse_eur": s.kasse_cent // 100, "vermoegen_eur": s.vermoegen_cent() // 100,
            "ereignisse": len(s.protokoll.ereignisse), "rang": s.konfig["haendlerrang"],
            "nebenauftraege": {k: v["status"] for k, v in s.nebenquests.items()},
            "pleite": s.pleite, "invarianten": invarianten(s), "schnappschuss_gleich": t.protokoll.pruefsumme() == s.protokoll.pruefsumme(),
            "quartale": quartale}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--jahre", type=float, default=3.0)
    ap.add_argument("--seeds", nargs="*", default=["last-a", "last-b", "last-c"])
    ap.add_argument("--json", default="")
    ap.add_argument("--kredit", action="store_true", help="Bot nutzt die Kreditlinie (Messung, keine Regel)")
    ap.add_argument("--saison", action="store_true", help="Bot plant Einkauf nach Saison (AUT-5, Messung, keine Regel)")
    a = ap.parse_args(argv)
    tage = int(a.jahre * SPIELTAGE_JE_JAHR)
    berichte, rot = [], 0
    for seed in a.seeds:
        r = spiele(seed, tage, kredit=a.kredit, saison=a.saison)
        berichte.append(r)
        im_band = ZIELBAND_PROZENT[0] <= r["umsatzrendite_prozent"] <= ZIELBAND_PROZENT[1]
        ok = im_band and not r["pleite"] and not r["invarianten"] and r["schnappschuss_gleich"]
        rot += 0 if ok else 1
        print(f"{seed}: {tage} Spieltage in {r['sekunden']} s, Rendite {r['umsatzrendite_prozent']} %, "
              f"{r['verkauft']} verkauft, Rohertrag {r['rohertrag_prozent']} %, Standtage {r['standtage_mittel']}, "
              f"{'PLEITE, ' if r['pleite'] else ''}Vermoegen {r['vermoegen_eur']} EUR, Rang {r['rang']}, "
              f"{r['ereignisse']} Ereignisse, Invarianten {r['invarianten'] or 'ok'}, "
              f"Schnappschuss {'gleich' if r['schnappschuss_gleich'] else 'ABWEICHUNG'} -> {'ok' if ok else 'ROT'}")
        for q in r["quartale"]:
            print(f"   Q{q['quartal']:>2} Tag {q['spieltag']:>4}: Rendite {q['rendite_prozent']:>6} %, Kasse "
                  f"{q['kasse_eur']:>8} EUR, Vermoegen {q['vermoegen_eur']:>8} EUR, Bestand {q['bestand']:>3}, "
                  f"Ereignisse {q['ereignisse']:>6}, {q['sekunden']} s")
    if a.json:
        with open(a.json, "w", encoding="utf-8") as f:
            json.dump(berichte, f, ensure_ascii=False, indent=1)
    return 1 if rot else 0


if __name__ == "__main__":
    sys.exit(main())
