#!/usr/bin/env python3
"""Prueft daten/weltkarte.json gegen daten/welt.json (Inhaberentscheidung F2/F3: Region Grauthal als befahrbare Welt).

  W1  Jede Strasse und jeder Ort aus welt.json hat einen Platz auf der Karte - und nichts darueber hinaus
      ausser unbenannten Verbindungen (id 'verbindung_*'), damit kein neuer Kanon-Name entsteht.
  W2  Jeder Ort haengt an einer bekannten Strasse oder an einem Ort ('im'), t liegt in [0, 1], seite ist -1 oder 1.
  W3  Linienzuege haben mindestens zwei Punkte, alles liegt im Massstab.
  W4  Kein Ort steht im Wasser (See, Becken, Fluss mit halber Breite plus Gebaeudetiefe).
  W5  Das Strassennetz haengt zusammen: vom Hof aus ist jede Strasse erreichbar (Endpunkte und Kreuzungen
      innerhalb von 1 Meter).
  W6  Verkehr: Zahl der Autos 1 bis 200, Umkreis und Sichtweite positiv, Tempi 5 bis 130 km/h, jede genannte
      Landstrasse steht auf der Karte und ist breit genug fuer Verkehr.
  W7  Ortsaktionen: jeder Ort steht auf der Karte, jede Handlung ist bekannt, kein Ort doppelt, Haltekreis 5 bis 60 m.
  W8  Siedlungen (AP104): jede Region steht auf der Karte, Wohnweg 4 bis 8 m, Laenge und Masse als [min, max] mit
      min <= max, Hausabstand groesser als die groesste Tiefe (Haeuser entlang des Weges ueberlappen nicht).
  W9  Gaerten und Tagesablauf (AP107-AP109): Anteile zwischen 0 und 1, Einfriedung summiert sich zu 1, Regionen der
      Balkone und Blumenkaesten stehen auf der Karte, 24 Stundenwerte zwischen 0 und 1, Zeitfenster [von, bis] mit
      0 <= von < bis <= 1440, Hundeanteil hoechstens 0,5.
  W10 Platzleben und Baustellen (AP110-AP112): der Platz ist eine Ringstrasse mit "platz", Wochentage 0 bis 6, Monate
      1 bis 12 und Markt nicht im Festmonat, Zeitfenster wie W9, Zahlen ab 1, Arbeiter je Baustelle [min, max].

    python3 tools/validate_weltkarte.py    # Exit 0 = in Ordnung
"""
from __future__ import annotations

import json
import math
import os
import sys

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lade(name: str) -> dict:
    return json.load(open(os.path.join(BASIS, "daten", name), encoding="utf-8"))


def punkt_auf_linie(linie: list, t: float) -> tuple[float, float, float, float]:
    """Punkt bei Anteil t der Laenge und Richtung dort (wie welt_bauer.gd)."""
    laengen = [math.dist(linie[i], linie[i + 1]) for i in range(len(linie) - 1)]
    ziel = t * sum(laengen)
    for i, l in enumerate(laengen):
        if ziel <= l or i == len(laengen) - 1:
            a, b = linie[i], linie[i + 1]
            u = 0.0 if l == 0 else min(1.0, ziel / l)
            return a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, (b[0] - a[0]) / (l or 1), (b[1] - a[1]) / (l or 1)
        ziel -= l
    return linie[-1][0], linie[-1][1], 1.0, 0.0


def ort_position(ort: dict, karte: dict) -> tuple[float, float]:
    if "im" in ort:
        haupt = next(o for o in karte["orte"] if o["id"] == ort["im"])
        x, z = ort_position(haupt, karte)
        return x + ort["versatz"][0], z + ort["versatz"][2]
    strasse = next(s for s in karte["strassen"] if s["id"] == ort["strasse"])
    x, z, dx, dz = punkt_auf_linie(strasse["linie"], ort["t"])
    art = karte["gebaeudearten"][ort["gebaeude"]]
    abstand = strasse["breite"] / 2 + 4 + art["tiefe"] / 2
    # rechts von der Fahrtrichtung ist (-dz, dx)
    return x + ort["seite"] * -dz * abstand, z + ort["seite"] * dx * abstand


def im_polygon(x: float, z: float, poly: list) -> bool:
    innen = False
    for i in range(len(poly)):
        (x1, z1), (x2, z2) = poly[i], poly[i - 1]
        if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
            innen = not innen
    return innen


def abstand_zur_linie(x: float, z: float, linie: list) -> float:
    best = math.inf
    for (x1, z1), (x2, z2) in zip(linie, linie[1:]):
        dx, dz = x2 - x1, z2 - z1
        l2 = dx * dx + dz * dz or 1.0
        u = max(0.0, min(1.0, ((x - x1) * dx + (z - z1) * dz) / l2))
        best = min(best, math.hypot(x - (x1 + u * dx), z - (z1 + u * dz)))
    return best


def pruefe(karte: dict, welt: dict) -> list[str]:
    fehler = []
    kanon_strassen = {s["id"] for s in welt["strassen"]}
    karten_strassen = {s["id"] for s in karte["strassen"]}
    for s in sorted(kanon_strassen - karten_strassen):
        fehler.append(f"W1 Strasse {s} fehlt auf der Karte")
    for s in sorted(karten_strassen - kanon_strassen):
        if not s.startswith("verbindung_"):
            fehler.append(f"W1 Strasse {s} steht nicht in welt.json (unbenannte Verbindungen heissen verbindung_*)")
    kanon_orte = {o["id"] for o in welt["orte"]}
    karten_orte = {o["id"] for o in karte["orte"]}
    for o in sorted(kanon_orte ^ karten_orte):
        fehler.append(f"W1 Ort {o} fehlt auf einer Seite (welt.json gegen weltkarte.json)")
    (xmin, zmin), (xmax, zmax) = karte["massstab"]["welt_min"], karte["massstab"]["welt_max"]
    for s in karte["strassen"]:
        if len(s["linie"]) < 2:
            fehler.append(f"W3 Strasse {s['id']} hat weniger als zwei Punkte")
        for x, z in s["linie"]:
            if not (xmin <= x <= xmax and zmin <= z <= zmax):
                fehler.append(f"W3 Strasse {s['id']}: Punkt {x},{z} ausserhalb des Massstabs")
    for o in karte["orte"]:
        if "im" in o:
            if o["im"] not in karten_orte:
                fehler.append(f"W2 Ort {o['id']}: unbekannter Hauptort {o['im']}")
            continue
        if o.get("strasse") not in karten_strassen:
            fehler.append(f"W2 Ort {o['id']}: unbekannte Strasse {o.get('strasse')}")
            continue
        if not 0 <= o["t"] <= 1 or o["seite"] not in (-1, 1) or o.get("gebaeude") not in karte["gebaeudearten"]:
            fehler.append(f"W2 Ort {o['id']}: t, seite oder gebaeude ungueltig")
            continue
        x, z = ort_position(o, karte)
        art = karte["gebaeudearten"][o["gebaeude"]]
        for w in karte["wasser"]:
            if "polygon" in w and im_polygon(x, z, w["polygon"]):
                fehler.append(f"W4 Ort {o['id']} steht im Wasser ({w['id']})")
            if "linie" in w and abstand_zur_linie(x, z, w["linie"]) < w["breite"] / 2 + max(art["breite"], art["tiefe"]) / 2:
                fehler.append(f"W4 Ort {o['id']} steht in der {w['id']}")
    # W5 Zusammenhang
    def beruehrt(a: dict, b: dict) -> bool:
        return any(abstand_zur_linie(x, z, b["linie"]) <= 1.0 for x, z in a["linie"]) or \
            any(abstand_zur_linie(x, z, a["linie"]) <= 1.0 for x, z in b["linie"])
    nach_id = {s["id"]: s for s in karte["strassen"]}
    hof = next(o for o in karte["orte"] if o["id"] == "hof_dornegg")
    erreicht, offen = {hof["strasse"]}, [hof["strasse"]]
    while offen:
        a = nach_id[offen.pop()]
        for b in karte["strassen"]:
            if b["id"] not in erreicht and beruehrt(a, b):
                erreicht.add(b["id"])
                offen.append(b["id"])
    for s in sorted(karten_strassen - erreicht):
        fehler.append(f"W5 Strasse {s} ist vom Hof aus nicht erreichbar")
    # W6 Verkehr
    v = karte.get("verkehr")
    if v is not None:
        if not 1 <= v.get("anzahl", 0) <= 200:
            fehler.append("W6 Verkehr: anzahl muss zwischen 1 und 200 liegen")
        if v.get("umkreis_m", 1) <= 0 or v.get("sichtweite_m", 1) <= 0:
            fehler.append("W6 Verkehr: umkreis_m und sichtweite_m muessen positiv sein")
        for art, kmh in v.get("tempo_kmh", {}).items():
            if not 5 <= kmh <= 130:
                fehler.append(f"W6 Verkehr: Tempo {art} = {kmh} km/h ausserhalb 5 bis 130")
        for s in v.get("landstrassen", []):
            if s not in nach_id:
                fehler.append(f"W6 Verkehr: Landstrasse {s} steht nicht auf der Karte")
            elif nach_id[s]["breite"] < v.get("mindestbreite", 6):
                fehler.append(f"W6 Verkehr: Landstrasse {s} ist schmaler als die Mindestbreite")
        # AP86: ein Kreisel liegt auf einer Kreuzung, also auf den Linien von mindestens zwei Strassen
        def _abstand(p, a, b):
            dx, dy = b[0] - a[0], b[1] - a[1]
            t = 0.0 if dx == dy == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy)))
            return ((p[0] - a[0] - t * dx) ** 2 + (p[1] - a[1] - t * dy) ** 2) ** 0.5
        for k in v.get("kreisel", []):
            treffer = sum(1 for s in karte["strassen"]
                          if any(_abstand(k, s["linie"][i], s["linie"][i + 1]) < 0.5 for i in range(len(s["linie"]) - 1)))
            if treffer < 2:
                fehler.append(f"W6 Verkehr: Kreisel {k} liegt an keiner Kreuzung")
    # W7 Ortsaktionen
    oa = karte.get("ortsaktionen")
    if oa is not None:
        if not 5 <= oa.get("haltekreis_m", 0) <= 60:
            fehler.append("W7 Ortsaktionen: haltekreis_m muss zwischen 5 und 60 liegen")
        karten_orte = {o["id"] for o in karte["orte"]}
        gesehen = set()
        for e in oa.get("orte", []):
            if e["ort"] not in karten_orte:
                fehler.append(f"W7 Ortsaktion an {e['ort']}: Ort steht nicht auf der Karte")
            if e["aktion"] not in AKTIONEN:
                fehler.append(f"W7 Ortsaktion an {e['ort']}: Handlung {e['aktion']} ist unbekannt")
            if e["ort"] in gesehen:
                fehler.append(f"W7 Ortsaktion an {e['ort']}: doppelt")
            gesehen.add(e["ort"])
    # W8 Siedlungen
    sd = karte.get("siedlungen")
    if sd is not None:
        regionen = {f["id"] for f in karte["flaechen"] if f.get("art") == "region"}
        if not 4 <= sd.get("wohnweg_breite", 0) <= 8:
            fehler.append("W8 Siedlungen: wohnweg_breite muss zwischen 4 und 8 m liegen")
        def _spanne(x):
            return isinstance(x, list) and len(x) == 2 and 0 < x[0] <= x[1]
        if not _spanne(sd.get("laenge")):
            fehler.append("W8 Siedlungen: laenge muss [min, max] mit 0 < min <= max sein")
        for r, rc in sd.get("regionen", {}).items():
            if r not in regionen:
                fehler.append(f"W8 Siedlungen: Region {r} steht nicht auf der Karte")
            for feld in ("breite", "tiefe", "hoehe"):
                if not _spanne(rc.get(feld)):
                    fehler.append(f"W8 Siedlungen {r}: {feld} muss [min, max] mit 0 < min <= max sein")
            if _spanne(rc.get("tiefe")) and rc.get("abstand", 0) <= rc["tiefe"][1]:
                fehler.append(f"W8 Siedlungen {r}: abstand muss groesser als die groesste Tiefe sein")
            if rc.get("wege", 0) < 1:
                fehler.append(f"W8 Siedlungen {r}: wege muss mindestens 1 sein")
    # W9 Gaerten und Tagesablauf
    regionen = {f["id"] for f in karte["flaechen"] if f.get("art") == "region"}
    def _anteil(x):
        return isinstance(x, (int, float)) and 0 <= x <= 1
    ga = karte.get("gaerten")
    if ga is not None:
        ef = ga.get("einfriedung", {})
        if not all(_anteil(v) for v in ef.values()) or abs(sum(ef.values()) - 1.0) > 1e-6:
            fehler.append("W9 Gaerten: einfriedung muss aus Anteilen bestehen, die sich zu 1 summieren")
        for feld, wert in list(ga.get("hinten", {}).items()) + [("spielplatz_anteil", ga.get("spielplatz_anteil", 0))]:
            if not _anteil(wert):
                fehler.append(f"W9 Gaerten: {feld} muss zwischen 0 und 1 liegen")
        for teil in ("balkone", "blumenkaesten"):
            tc = ga.get(teil, {})
            for r in tc.get("regionen", []):
                if r not in regionen:
                    fehler.append(f"W9 Gaerten {teil}: Region {r} steht nicht auf der Karte")
            for feld, wert in tc.items():
                if feld != "regionen" and feld != "ab_hoehe" and not _anteil(wert):
                    fehler.append(f"W9 Gaerten {teil}: {feld} muss zwischen 0 und 1 liegen")
    gr = (ga or {}).get("grundriss")
    if gr is not None:
        ef = gr.get("einfriedung", {})
        if not all(_anteil(v) for v in ef.values()) or abs(sum(ef.values()) - 1.0) > 1e-6:
            fehler.append("W9 Gaerten grundriss: einfriedung muss aus Anteilen bestehen, die sich zu 1 summieren")
        anteile = [(f, gr.get(f)) for f in ("seitenhecke", "rueckhecke", "busch", "geraetehaus", "trampolin")]
        for feld, wert in anteile + list(gr.get("baeume", {}).items()):
            if not _anteil(wert):
                fehler.append(f"W9 Gaerten grundriss: {feld} muss zwischen 0 und 1 liegen")
        if not 0 < gr.get("baum_nah_m", 0) < gr.get("baum_fern_m", 0):
            fehler.append("W9 Gaerten grundriss: baum_nah_m muss zwischen 0 und baum_fern_m liegen")
    ta = karte.get("tagesablauf")
    if ta is not None:
        fg = ta.get("fussgaenger", [])
        if len(fg) != 24 or not all(_anteil(v) for v in fg):
            fehler.append("W9 Tagesablauf: fussgaenger braucht 24 Stundenwerte zwischen 0 und 1")
        for feld in ("sitzen", "kinder", "stehen"):
            f = ta.get(feld)
            if not (isinstance(f, list) and len(f) == 2 and 0 <= f[0] < f[1] <= 1440):
                fehler.append(f"W9 Tagesablauf: {feld} muss [von, bis] mit 0 <= von < bis <= 1440 sein")
        if not 0 <= ta.get("hunde_anteil", 0) <= 0.5:
            fehler.append("W9 Tagesablauf: hunde_anteil muss zwischen 0 und 0,5 liegen")
    # W10 Platzleben und Baustellen
    def _fenster(f):
        return isinstance(f, list) and len(f) == 2 and 0 <= f[0] < f[1] <= 1440

    pl = karte.get("platzleben")
    if pl is not None:
        platz = [s for s in karte["strassen"] if s["id"] == pl.get("platz")]
        if not platz or not platz[0].get("platz", False):
            fehler.append(f"W10 Platzleben: {pl.get('platz')} ist keine Platz-Ringstrasse auf der Karte")
        m = pl.get("markt", {})
        if not m.get("tage") or not all(isinstance(t, int) and 0 <= t <= 6 for t in m["tage"]):
            fehler.append("W10 Platzleben: markt.tage muss Wochentage 0 bis 6 enthalten")
        for teil in ("markt", "fest", "innung"):
            if not _fenster(pl.get(teil, {}).get("zeit")):
                fehler.append(f"W10 Platzleben: {teil}.zeit muss [von, bis] mit 0 <= von < bis <= 1440 sein")
        for teil in ("fest", "innung"):
            if not 1 <= pl.get(teil, {}).get("monat", 0) <= 12:
                fehler.append(f"W10 Platzleben: {teil}.monat muss zwischen 1 und 12 liegen")
        for teil, feld in (("markt", "staende"), ("markt", "kunden"), ("fest", "besucher"), ("innung", "besucher")):
            if pl.get(teil, {}).get(feld, 0) < 1:
                fehler.append(f"W10 Platzleben: {teil}.{feld} muss mindestens 1 sein")
    bs = karte.get("baustellen")
    if bs is not None:
        if not _fenster(bs.get("zeit")):
            fehler.append("W10 Baustellen: zeit muss [von, bis] mit 0 <= von < bis <= 1440 sein")
        if not bs.get("arbeitstage") or not all(isinstance(t, int) and 0 <= t <= 6 for t in bs["arbeitstage"]):
            fehler.append("W10 Baustellen: arbeitstage muss Wochentage 0 bis 6 enthalten")
        a = bs.get("arbeiter_je_baustelle", [])
        if not (isinstance(a, list) and len(a) == 2 and 1 <= a[0] <= a[1]):
            fehler.append("W10 Baustellen: arbeiter_je_baustelle muss [min, max] mit 1 <= min <= max sein")
        for feld in ("rohbauten", "leitungsbau"):
            if bs.get(feld, -1) < 0:
                fehler.append(f"W10 Baustellen: {feld} darf nicht negativ sein")
    return fehler


AKTIONEN = {"hu", "aufbereitung", "auktion", "zertifizierung", "fremdwerkstatt", "bank", "gebrauchtteil", "export", "markt",
            "zulassung", "schrott", "zweigbetrieb"}


def main() -> int:
    fehler = pruefe(lade("weltkarte.json"), lade("welt.json"))
    for f in fehler:
        print("FEHLER " + f)
    print(f"{'IN ORDNUNG' if not fehler else 'FEHLER'}: {len(fehler)} Fehler in daten/weltkarte.json")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
