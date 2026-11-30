#!/usr/bin/env python3
"""Bot-Haendler fuer die M1-Abnahme (06 Abschnitt M1, daten/meilensteine.json m1_regelkern).

Spielt den ehrlichen Story-Bot und den Betrugs-Bot (verschweigt im Verkaufsgespraech, wo es geht) auf denselben
Seeds im Spielmodus und misst:

  ak_m1_rohertrag  Rohertrag je Fahrzeug des ehrlichen Bots (preissim-Definition: VK - EK - Reparatur - Steuer -
                   Gewaehrleistungsruecklage, bezogen auf den Umsatz), Mittel ueber alle Seeds       <= 18 %
  ak_m1_rendite    Umsatzrendite nach allen Kosten (Deckungsbeitrag minus Fixkosten minus Rueckabwicklungen und
                   Kreditzinsen, bezogen auf den Umsatz), Median ueber die Seeds                       <= 2 %
  ak_m1_betrug     Vorsprung des ehrlichen vor dem Betrugs-Bot im Betriebsvermoegen am Ende (Kasse plus Marktwert
                   des Bestands), Median der Differenz je Seed, bezogen auf den ehrlichen Wert          >= 5 %

Abweichung von der Messmethode in meilensteine.json ("100 Markttage"): gemessen werden 100 Spieltage (700 Markttage),
weil 100 Markttage nur rund zwei Wochen und eine Handvoll Verkaeufe sind. Vorschlag (Claude).

    python3 tools/bot_haendler.py              # 20 Seeds, Bericht und Exit 1, wenn ein Kriterium verfehlt wird
    python3 tools/bot_haendler.py --seeds 3    # schneller
    python3 tools/bot_haendler.py --seeds 60   # Kalibrierung: der Median ueber 20 Seeds schwankt um rund 0,6 Punkte
"""
from __future__ import annotations

import argparse
import json
import os
import statistics
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402

KERN = os.path.join(os.path.dirname(HIER), "godot", "daten", "kern")


def _lade(name: str) -> dict:
    with open(os.path.join(KERN, name + ".json"), encoding="utf-8") as d:
        return json.load(d)


def kennzahlen(s: S.Spiel) -> dict:
    roh = umsatz = db = 0
    for x in s.verkauft:
        r = x["vk_cent"] - x["ek_cent"] - x["reparatur_cent"] - x["steuer_cent"] - x["ruecklage_cent"]
        roh += r
        db += r - x["standkosten_cent"]
        umsatz += x["vk_cent"]
    rueck = sum(e["parameter"]["kosten_eur"] * 100 for e in s.protokoll.ereignisse
                if e["id"] == "reklamation_bearbeitet" and e["parameter"]["reklamation"].startswith("rt"))
    zinsen = sum(e["parameter"]["zinsanteil_eur"] * 100 for e in s.protokoll.ereignisse if e["id"] == "kreditrate_gezahlt")
    fix = s.fixkosten_je_markttag_cent() * s.markttag
    tag = s._tag()
    bestand = sum(S.cent(P.marktwert(s._fahrzeug(p["fahrzeug"]), tag, s.markt, modell=s.modell,
                                     kanon=s.kanon)["marktwert_eur"]) for p in s.bestand)
    return {"verkaeufe": len(s.verkauft), "umsatz_cent": umsatz, "rohertrag_cent": roh,
            "rendite": (db - fix - rueck - zinsen) / umsatz if umsatz else 0.0,
            "vermoegen_cent": s.kasse_cent + bestand - s.kreditschuld_cent(),
            "taeuschungen": sum(1 for e in s.protokoll.ereignisse if e["id"] == "mangel_verschwiegen"),
            "ruf_tiefst": min([0] + [e["parameter"]["nach"] for e in s.protokoll.ereignisse
                                     if e["id"] == "reputation_geaendert"]),
            "rueckabwicklungen_cent": rueck}


def messen(seeds: int, spieltage: int = 100) -> dict:
    modell = P.lade_modell()
    kanon, quests, drehbuch, vd = _lade("kanon"), _lade("quests"), _lade("drehbuch"), _lade("verhandlung")
    zeilen = []
    for i in range(seeds):
        seed = f"bot-haendler-{i + 1}"
        ehrlich, _ = S.spiele_bot(seed, 7 * spieltage, modell, kanon, quests, drehbuch, vd)
        betrug, _ = S.spiele_bot(seed, 7 * spieltage, modell, kanon, quests, drehbuch, vd, taeuscht=True)
        zeilen.append({"seed": seed, "ehrlich": kennzahlen(ehrlich), "betrug": kennzahlen(betrug)})
    roh = sum(z["ehrlich"]["rohertrag_cent"] for z in zeilen) / max(1, sum(z["ehrlich"]["umsatz_cent"] for z in zeilen))
    rendite = statistics.median(z["ehrlich"]["rendite"] for z in zeilen)
    vorsprung = statistics.median((z["ehrlich"]["vermoegen_cent"] - z["betrug"]["vermoegen_cent"])
                                  / abs(z["ehrlich"]["vermoegen_cent"]) for z in zeilen)
    return {"zeilen": zeilen, "rohertrag_prozent": roh * 100, "rendite_median_prozent": rendite * 100,
            "vorsprung_ehrlich_prozent": vorsprung * 100,
            "erfuellt": {"ak_m1_rohertrag": roh * 100 <= 18, "ak_m1_rendite": rendite * 100 <= 2,
                         "ak_m1_betrug": vorsprung * 100 >= 5}}


def main(argv: list[str] | None = None) -> int:
    a = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    a.add_argument("--seeds", type=int, default=20)
    a.add_argument("--spieltage", type=int, default=100)
    args = a.parse_args(argv)
    m = messen(args.seeds, args.spieltage)
    for z in m["zeilen"]:
        e, b = z["ehrlich"], z["betrug"]
        print(f"{z['seed']:>16}: ehrlich {e['vermoegen_cent'] / 100:>10.0f} EUR, {e['verkaeufe']:>3} Verkaeufe | "
              f"Betrug {b['vermoegen_cent'] / 100:>10.0f} EUR, {b['taeuschungen']:>2} verschwiegen, Ruf bis {b['ruf_tiefst']:>3}, "
              f"Rueckabwicklung {b['rueckabwicklungen_cent'] / 100:>7.0f} EUR")
    print(f"ak_m1_rohertrag: {m['rohertrag_prozent']:.1f} % (Ziel <= 18)")
    print(f"ak_m1_rendite:   {m['rendite_median_prozent']:.1f} % Median (Ziel <= 2)")
    print(f"ak_m1_betrug:    {m['vorsprung_ehrlich_prozent']:.1f} % Vorsprung des ehrlichen Bots (Ziel >= 5)")
    ok = all(m["erfuellt"].values())
    print("ERFUELLT" if ok else "VERFEHLT: " + ", ".join(k for k, v in m["erfuellt"].items() if not v))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
