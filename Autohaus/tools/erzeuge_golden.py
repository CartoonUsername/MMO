#!/usr/bin/env python3
"""Golden-Vektoren fuer den Godot-Regelkern (M1, ap_kern_basis und ap_golden_wirtschaft).

Schreibt nach godot/tests/golden/ JSON-Dateien mit Eingaben und den von der Python-Referenz
berechneten Ergebnissen. Die Godot-Tests rechnen dieselben Eingaben nach und muessen exakt
dasselbe liefern. Python ist die Wahrheit (Kapitel 04, Abschnitt 13.2).

Aufrufe:
    python3 tools/erzeuge_golden.py            # schreiben
    python3 tools/erzeuge_golden.py --pruefe   # Exit 1, wenn die Dateien veraltet sind
"""
from __future__ import annotations

import argparse
import json
import math
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kern_ref as K  # noqa: E402
import preissim as P  # noqa: E402

PROJEKT = os.path.dirname(HIER)
ZIEL = os.path.join(PROJEKT, "godot", "tests", "golden")
KERN_DATEN = os.path.join(PROJEKT, "godot", "daten", "kern")


def _lade(name: str) -> dict:
    return json.load(open(os.path.join(KERN_DATEN, name), encoding="utf-8"))


def _wert_fuer(typ: str, name: str, u: float, ids: dict):
    """Ein typgerechter Parameterwert fuer das Beispielprotokoll."""
    if typ in ("ganzzahl", "tag"):
        return int(u * 40)
    if typ == "betrag_eur":
        return int(500 + u * 24500)
    if typ == "prozent":
        return int(u * 3000)
    if typ == "wahrheitswert":
        return u < 0.5
    if typ == "aufzaehlung":
        auswahl = ids.get(name) or ["a", "b", "c"]
        return auswahl[int(u * len(auswahl)) % len(auswahl)]
    return f"{name}_{int(u * 5)}"


def beispielprotokoll(kanon: dict, seed: str = "golden", tage: int = 60) -> list[dict]:
    """Ein deterministisches Protokoll mit den haeufigsten Handelsereignissen."""
    ereignisse = {e["id"]: e for e in kanon["ereignisse"]}
    aufzaehlungen = {"quelle": [q for q in kanon.get("einkaufsquellen", {})] or ["privatinserat"],
                     "kanal": [k for k in kanon.get("verkaufskanaele", {})] or ["hof"]}
    haeufig = [i for i in ("fahrzeug_gekauft", "fahrzeug_verkauft", "reklamation_eingegangen",
                           "auktionsgebot_abgegeben", "auktion_gewonnen", "wertschaetzung_aufgeloest",
                           "inserat_gesichtet", "probefahrt_durchgefuehrt", "reparatur_abgeschlossen",
                           "verhandlung_abgeschlossen", "beschwerde_oeffentlich") if i in ereignisse]
    p = K.Protokoll(kanon)
    for tag in range(1, tage + 1):
        n = 1 + int(K.zufall(seed, "anzahl", "tag", tag) * 4)
        for z in range(n):
            eid = haeufig[int(K.zufall(seed, "art", "tag", tag, z) * len(haeufig))]
            params = {}
            for name, typ in sorted(ereignisse[eid].get("parameter", {}).items()):
                params[name] = _wert_fuer(typ, name, K.zufall(seed, "param", eid + name, tag, z),
                                          aufzaehlungen)
            p.schreibe(tag, (tag - 1) * 7, eid, params)
        p.schreibe(tag, (tag - 1) * 7, "tag_abgeschlossen",
                   {n: _wert_fuer(t, n, K.zufall(seed, "abschluss", n, tag), aufzaehlungen)
                    for n, t in sorted(ereignisse["tag_abgeschlossen"].get("parameter", {}).items())})
    return p.ereignisse


def kern_basis() -> dict:
    kanon = _lade("kanon.json")
    statistiken = {s["id"]: s for s in kanon["statistiken"]}
    protokoll = beispielprotokoll(kanon)
    heute = protokoll[-1]["tag"]
    bedingungen = []
    for f in kanon["trigger_schema"]["formen"]:
        bedingungen.append(("kanon:" + f["form"], f["beispiel"]))
    for b in kanon["trigger_schema"].get("weitere_beispiele", []):
        bedingungen.append(("kanon:" + b["zweck"][:40], b["trigger"]))
    for e in _lade("erfolge.json").get("erfolge", []):
        bedingungen.append(("erfolg:" + e["id"], e["bedingung"]))
    quests = _lade("quests.json")
    for a in quests["hauptquest"]["akte"]:
        if isinstance(a.get("freischaltung"), dict):
            bedingungen.append(("akt:" + a["id"], a["freischaltung"]))
    for q in quests["nebenquests"]:
        if isinstance(q.get("freischaltung"), dict):
            bedingungen.append(("quest:" + q["id"], q["freischaltung"]))
    # Nur Bedingungen, deren Statistiken das Grundgeruest rechnen kann; der Rest steht als Liste.
    offen = set(K.nicht_berechenbar(kanon))

    def nutzt_offene(b) -> bool:
        if isinstance(b, dict):
            if b.get("form") == "statistik" and b.get("statistik") in offen:
                return True
            return any(nutzt_offene(v) for v in b.values())
        if isinstance(b, list):
            return any(nutzt_offene(v) for v in b)
        return False

    faelle, ausgelassen = [], []
    for name, b in bedingungen:
        if nutzt_offene(b) or (b.get("form") == "statistik" and b.get("statistik") not in statistiken):
            ausgelassen.append(name)
            continue
        faelle.append({"name": name, "bedingung": b, "erfuellt": K.erfuellt(b, protokoll, statistiken, heute)})
    return {
        "_hinweis": "ERZEUGT von tools/erzeuge_golden.py aus tools/kern_ref.py. Nicht von Hand aendern.",
        "zufall": [{"seed": s, "strom": st, "anlass": a, "tag": t, "zaehler": z, "u": K.zufall(s, st, a, t, z)}
                   for s in ("autohaus", "golden") for st in ("markt", "angebote", "kunden")
                   for a in ("kompaktklasse", "f-17") for t in (0, 1, 7, 2351) for z in (0, 3)],
        "kalender": [K.datum(t, kanon) for t in (1, 2, 7, 8, 28, 29, 57, 85, 113, 168, 336, 337, 673, 1000)],
        "rundung": [{"a": a, "b": b, "ergebnis": K.teile_gerundet(a, b)}
                    for a, b in ((5, 2), (-5, 2), (7, 3), (-7, 3), (4, 2), (0, 9), (123456789, 1000),
                                 (-1, 2), (1, 2), (15, 10), (25, 10), (-25, 10))],
        "kanonisch": [{"wert": w, "text": K.kanonisch(w)} for w in
                      ({"b": 1, "a": [True, None, "x\"y\\z"]}, [], {}, "äöü ß", -17, {"n": {"z": 0, "a": False}})],
        "protokoll": {"ereignisse": protokoll, "pruefsumme": _summe(kanon, protokoll)},
        "statistik": {sid: K.statistik(s, protokoll) for sid, s in sorted(statistiken.items())
                      if sid not in offen},
        "statistik_nicht_berechenbar": sorted(offen),
        "heute": heute,
        "bedingungen": faelle,
        "bedingungen_ausgelassen": ausgelassen,
    }


def _summe(kanon: dict, ereignisse: list[dict]) -> str:
    p = K.Protokoll(kanon)
    for e in ereignisse:
        p.schreibe(e["tag"], e["markttag"], e["id"], e["parameter"])
    return p.pruefsumme()


def cent(eur: float) -> int:
    """Geld auf Cent, halb weg von null (wie KernKalkulation.cent)."""
    betrag = int(math.floor(abs(eur) * 100.0 + 0.5))
    return -betrag if eur < 0 else betrag


def _golden_fahrzeug(i: int, kanon: dict, modell: dict) -> dict:
    """Ein deterministisch gestreutes Fahrzeug als Wortverzeichnis (Felder wie preissim.Fahrzeug)."""
    def u(name: str) -> float:
        return K.zufall("golden", "fahrzeug", name, i, 0)

    def eins(name: str, liste: list):
        return liste[int(u(name) * len(liste)) % len(liste)]

    stufen = [1, 2, 2, 2, 3, 3, 4, 5]
    zustand = {b: (eins("z_" + b, stufen) if i % 3 else 2) for b in P.STANDARDZUSTAND}
    if i % 7 == 0:
        zustand["motor"] = 2  # einige sicher fahrbereit
    alter = round(u("alter") * 22, 2)
    ausstattung = [g for g in modell["ausstattung"]["zuschlag"] if u("a_" + g) < 0.3] or ["basis"]
    return {
        "segment": eins("segment", list(kanon["segmente"])),
        "marke": eins("marke", list(kanon["marken"])),
        "antrieb": eins("antrieb", [a for a in modell["antrieb"]["preisfaktor"]]),
        "alter_jahre": alter,
        "km": int(u("km") * 320000),
        "zustand": zustand,
        "ausstattung": ausstattung,
        "region": eins("region", list(kanon["regionen"])),
        "unfall": eins("unfall", ["keine", "keine", "bagatelle", "leicht", "mittel", "schwer"]),
        "unfall_reparaturkosten_eur": float(int(u("ur") * 4000)),
        "unfall_offengelegt": u("uo") < 0.7,
        "tacho_nachgewiesen": u("tacho") < 0.1,
        "historienluecken": int(u("luecken") * 4),
        "vorbesitzer": 1 + int(u("vb") * 6),
        "hu_gueltig": u("hu") < 0.8,
        "hu_markttage_seit": int(u("hus") * 1400),
        "hu_ueberfaellig": u("hue") < 0.15,
        "scheckheft": u("sh") < 0.4,
        "batteriezustand": eins("bat", ["belegt_gut", "belegt_mittel", "unbelegt", "belegt_schwach"]),
        "wasserschaden": u("ws") < 0.05,
        "einkaufsquelle": eins("quelle", ["privatinserat", "haendlerauktion", "inzahlungnahme"]),
        "notloesungen": int(u("nl") * 3),
        "gewaehrleistung_verkuerzt": u("gv") < 0.3,
    }


def wirtschaft() -> dict:
    """Wirtschaftskern: Markt, Marktwert mit Teilfaktoren, Kalkulation - auf den Cent."""
    modell, kanon = P.lade_modell(), P.lade_kanon_daten()
    markte = {s: P.Markt(s, modell, kanon) for s in ("autohaus", "golden")}
    markt_faelle = []
    for seed, m in markte.items():
        for markttag in (0, 6, 7, 300, 777, 2351, 4000, 9000):
            for segment in ("kleinwagen", "kompaktklasse", "suv_gelaendewagen", "transporter"):
                idx = m.index(segment, markttag, "mirell")
                markt_faelle.append({"seed": seed, "markttag": markttag, "segment": segment, "marke": "mirell",
                                     "wert": idx["wert"], "ursachen": idx["ursachen"],
                                     "antrieb_elektro": m.index_antrieb("elektro", markttag),
                                     "antrieb_diesel": m.index_antrieb("diesel", markttag)})
    ursachen = {seed: [[u["id"], u["start"], u["ende"], u["marke"]] for u in m._ursachen]
                for seed, m in markte.items()}
    faelle = []
    for i in range(60):
        fz = _golden_fahrzeug(i, kanon, modell)
        fahrzeug = P.Fahrzeug(**fz)
        seed = "golden" if i % 2 else "autohaus"
        spieltag = 1 + int(K.zufall("golden", "fahrzeug", "tag", i, 0) * 1300)
        tag = P.tag_aus_spieltag(spieltag, modell)
        mw = P.marktwert(fahrzeug, tag, markte[seed], modell=modell, kanon=kanon)
        v = mw["marktwert_eur"]
        ek = P.max_einkaufspreis(fahrzeug, tag, None, ["keine", "basis", "standard", "premium"][i % 4],
                                 None, ["eigene_werkstatt", "fremd_frei"][i % 2], i % 5 != 0,
                                 markte[seed], seed, modell, kanon,
                                 ["sichtpruefung", "probefahrt", "technikpruefung"][i % 3],
                                 1.0 + (i % 3) * 0.25, i % 4 == 1)
        sk = P.standkosten(21 + i, fahrzeug, tag, markte[seed], seed, modell, kanon, wert_eur=v)
        gw = P.gewaehrleistungsrisiko(fahrzeug, v, i % 2 == 0, modell)
        hu = P.hu_erwartungskosten(fahrzeug, modell, kanon)
        verkauf = round(v * 1.04)
        einkauf = max(0, ek["max_einkaufspreis_eur"])
        st = P.differenzbesteuerung(einkauf, verkauf, modell)
        faelle.append({
            "fahrzeug": fz, "seed": seed, "spieltag": spieltag,
            "tag": {"markttag": tag.markttag, "monat": tag.monat, "spieljahr": tag.spieljahr},
            "marktwert_cent": cent(v), "inseratsniveau_cent": cent(mw["inseratsniveau_eur"]),
            "grundwert_cent": cent(mw["grundwert_eur"]), "maengelabzug_cent": cent(mw["maengelabzug_eur"]),
            "faktoren": mw["faktoren"], "marktursachen": mw["marktursachen"],
            "max_einkauf": {"optionen": {"aufbereitung": ["keine", "basis", "standard", "premium"][i % 4],
                                         "werkstatt": ["eigene_werkstatt", "fremd_frei"][i % 2],
                                         "reparieren": i % 5 != 0,
                                         "pruefstufe": ["sichtpruefung", "probefahrt", "technikpruefung"][i % 3],
                                         "flaechenfaktor": 1.0 + (i % 3) * 0.25,
                                         "eigener_aufbereiter": i % 4 == 1},
                            **{k: cent(ek[k]) for k in ("max_einkaufspreis_eur", "marktwert_nach_arbeit_eur",
                                                        "reparatur_eur", "aufbereitung_eur", "standkosten_eur",
                                                        "gewaehrleistungsruecklage_eur", "nebenkosten_eur",
                                                        "zielrohertrag_eur")}},
            "standkosten": {"markttage": 21 + i, "satz_cent": cent(sk["satz_eur_je_markttag"]),
                            "gesamt_cent": cent(sk["gesamt_eur"])},
            "gewaehrleistung": {"offengelegt": i % 2 == 0, "ruecklage_cent": cent(gw["ruecklage_eur"]),
                                "risikofaktor": gw["risikofaktor"]},
            "hu_cent": cent(hu["gesamt_eur"]),
            "steuer": {"einkauf_eur": einkauf, "verkauf_eur": verkauf,
                       "umsatzsteuer_cent": cent(st["umsatzsteuer_eur"])},
        })
    beispiel = P.differenzbesteuerung(15300, 18000, modell)
    return {
        "_hinweis": "ERZEUGT von tools/erzeuge_golden.py aus tools/preissim.py. Nicht von Hand aendern.",
        "samen": [{"teile": t, "wert": str(P._samen(*t))} for t in
                  (["autohaus", "welle", "kleinwagen", 1], ["golden", "ursache", "x", 0, "start"], ["ä|ß", 7])],
        "ursachen": ursachen,
        "markt": markt_faelle,
        "saison": [{"segment": s, "monat": mo, "faktor": P.saisonfaktor(s, mo, modell)}
                   for s in ("cabrio_roadster", "kompaktklasse", "suv_gelaendewagen") for mo in range(1, 13)],
        "zielrohertrag": [{"marktwert_eur": w, "betrag_cent": cent(P.zielrohertrag(w, modell)["betrag_eur"])}
                          for w in (800.0, 2500.0, 9999.99, 18000.0, 45000.0, 120000.0)],
        "v8_beispiel": {"einkauf_eur": 15300, "verkauf_eur": 18000,
                        "marge_cent": cent(beispiel["marge_eur"]),
                        "umsatzsteuer_cent": cent(beispiel["umsatzsteuer_eur"])},
        "fahrzeuge": faelle,
    }


def _anzeige(modell, kanon_roh, quests) -> list:
    import spiel_ref as S
    s = S.Spiel("anzeige", modell, kanon_roh, dict(S.SPIELMODUS_V1), quests, _lade("verhandlung.json"))
    s.inspektion = _lade("inspektion.json")
    return anzeige_szenario(s, s.befehl)


def handel() -> dict:
    """Angebotserzeugung, Verkaufswahrscheinlichkeit, Nachlass und ein Bot-Replay der Handelskette."""
    import spiel_ref as S
    modell, kanon = P.lade_modell(), P.lade_kanon_daten()
    kanon_roh = _lade("kanon.json")
    angebote = []
    for nr in range(1, 61):
        tag = P.tag_aus_spieltag(1 + (nr * 37) % 900, modell)
        region = list(kanon["regionen"])[nr % len(kanon["regionen"])]
        f = P.erzeuge_angebot("golden", nr, tag, region, modell, kanon)
        f.kanaele, f.fotos = (["hof", "onlineboerse"], 12) if nr % 2 else (["hof"], 3)
        f.historie_offengelegt, f.beschreibung_vollstaendig = nr % 3 != 0, nr % 4 != 0
        m = P.Markt("golden", modell, kanon)
        mw = P.marktwert(f, tag, m, modell=modell, kanon=kanon)
        # ganze Cent wie im Spiel: Kommazahlen kommen durch Godots JSON-Leser nicht bitgenau zurueck
        preis = cent(mw["inseratsniveau_eur"] * (0.85 + (nr % 7) * 0.05)) / 100.0
        vw = P.verkaufswahrscheinlichkeit(f, preis, tag, m, modell=modell, kanon=kanon)
        zb = P.zahlungsbereitschaft(["familie", "berufspendler", "schnaeppchenjaeger"][nr % 3], f, tag,
                                    None if nr % 5 else 9000.0, (nr % 10) / 10.0, nr % 2 == 0, m,
                                    modell=modell, kanon=kanon)
        angebote.append({"nummer": nr, "spieltag": tag.spieltag, "region": region, "fahrzeug": vars(f),
                         "preis_cent": cent(preis), "p": vw["p"], "label": vw["label"],
                         "zahlungsbereitschaft_cent": cent(zb["zahlungsbereitschaft_eur"]),
                         "kundentyp": ["familie", "berufspendler", "schnaeppchenjaeger"][nr % 3],
                         "budget_eur": None if nr % 5 else 9000.0, "passung": (nr % 10) / 10.0,
                         "finanzierung": nr % 2 == 0})
    nachlass = [{"u": u, "standtage": t, "kundentyp": k, "wert": P.verhandlungsnachlass(u, t, k, modell)}
                for u in (0.0, 0.1, 0.5, 0.93, 0.999) for t in (0, 30, 70, 120) for k in ("familie", "haendlerkollege")]
    spiel, aufzeichnung = S.spiele_bot("replay-1", 7 * 40, modell, kanon_roh)
    quests = _lade("quests.json")
    drehbuch = _lade("drehbuch.json")
    story, story_befehle = S.spiele_bot("story-1", 7 * 45, modell, kanon_roh, quests, drehbuch)
    vd = _lade("verhandlung.json")
    voll, voll_befehle = S.spiele_bot("story-2", 7 * 100, modell, kanon_roh, quests, drehbuch, vd, dict(S.SPIELMODUS_V1))
    knapp = S.Spiel("knapp", modell, kanon_roh, {"startkasse_cent": 0})
    erstes = knapp.angebote[0]
    knapp.kasse_cent = erstes["forderung_cent"]
    knapp.befehl({"art": "kaufen", "angebot": erstes["id"], "preis_cent": erstes["forderung_cent"]})
    for _ in range(14):
        knapp.schritt()
    return {
        "_hinweis": "ERZEUGT von tools/erzeuge_golden.py aus tools/preissim.py und tools/spiel_ref.py. "
                    "Nicht von Hand aendern.",
        "angebote": angebote,
        "nachlass": nachlass,
        "replay": {"seed": "replay-1", "markttage": 7 * 40, "befehle": aufzeichnung,
                   "kasse_cent": spiel.kasse_cent, "ereignisse": len(spiel.protokoll.ereignisse),
                   "pruefsumme": spiel.protokoll.pruefsumme(),
                   "verkauft": spiel.verkauft, "bestand": sorted(p["id"] for p in spiel.bestand)},
        "geschichte": {"seed": "story-1", "markttage": 7 * 45, "befehle": story_befehle,
                       "faellig": story.faellig_verlauf, "kasse_cent": story.kasse_cent,
                       "ereignisse": len(story.protokoll.ereignisse), "pruefsumme": story.protokoll.pruefsumme(),
                       "entscheidungen": story.entscheidungen, "gesehen": story.gesehen,
                       "kapitel": {str(k): v for k, v in story.kapitel.items()},
                       "faellig_am_ende": story.faellige_szenen()},
        "mit_verhandlung": {"seed": "story-2", "markttage": 7 * 100, "befehle": voll_befehle,
                            "faellig": voll.faellig_verlauf, "kasse_cent": voll.kasse_cent,
                            "ereignisse": len(voll.protokoll.ereignisse), "pruefsumme": voll.protokoll.pruefsumme(),
                            "entscheidungen": voll.entscheidungen, "gesehen": voll.gesehen,
                            "kapitel": {str(k): v for k, v in voll.kapitel.items()},
                            "verkauft": len(voll.verkauft), "faellig_am_ende": voll.faellige_szenen()},
        "anzeige": _anzeige(modell, kanon_roh, quests),
        "knapp": {"kasse_cent": knapp.kasse_cent, "pruefsumme": knapp.protokoll.pruefsumme(),
                  "warnungen": [e["parameter"] for e in knapp.protokoll.ereignisse
                                if e["id"] == "liquiditaetswarnung"]},
    }


def anzeige_szenario(spiel, tu) -> list:
    """Festes Szenario fuer die Anzeige-Hilfen der Handelsbildschirme (03 Abschnitt 4). Python und Godot
    fuehren dieselben Schritte aus; 'tu' fuehrt einen Befehl aus und gibt das Ergebnis zurueck."""
    aus = []
    for p in list(spiel.bestand):  # inserieren, damit Kunden kommen (Gespraechsansicht)
        aus.append({"art": "befehl", "wert": tu({"art": "inserieren", "fahrzeug": p["id"],
                                                 "preis_cent": spiel.auszeichnung(p["id"], 100)["niveau_cent"]})["ok"]})
    gefuehrt = set()
    for tag in range(6):
        for g in list(spiel.gespraeche):
            if g["status"] != "offen":
                continue
            aus.append({"art": "gespraech", "wert": spiel.gespraech_ansicht(g["id"])})
            if g["id"] not in gefuehrt:
                gefuehrt.add(g["id"])
                for zug in ("bedarf", "zugabe"):
                    aus.append({"art": "befehl", "wert": tu({"art": "gespraech", "verhandlung": g["id"], "zug": zug})["ok"]})
                    aus.append({"art": "gespraech", "wert": spiel.gespraech_ansicht(g["id"])})
        for a in list(spiel.angebote):
            aus.append({"art": "info", "wert": spiel.angebot_info(a["id"])})
        if tag == 1 and spiel.angebote:
            a = spiel.angebote[0]
            aus.append({"art": "befehl", "wert": tu({"art": "schaetzen", "angebot": a["id"],
                                                     "wert_cent": a["marktwert_cent"] * 9 // 10})["ok"]})
            aus.append({"art": "befehl", "wert": tu({"art": "kaufen", "angebot": a["id"],
                                                     "preis_cent": a["forderung_cent"]})["ok"]})
            if len(spiel.angebote) > 1:
                aus.append({"art": "befehl", "wert": tu({"art": "ablehnen", "angebot": spiel.angebote[-1]["id"]})["ok"]})
        for p in spiel.bestand:
            for bt in sorted(p["fahrzeug"]["zustand"]):
                if p["fahrzeug"]["zustand"][bt] >= 3:
                    for q in ("notloesung", "standard", "neuteil"):
                        aus.append({"art": "werkstatt", "wert": spiel.werkstatt_angebot(p["id"], bt, q)})
            for anteil in (90, 100, 110):
                aus.append({"art": "auszeichnung", "wert": spiel.auszeichnung(p["id"], 400_000 * anteil // 100 + 12_345)})
        if tag == 2:
            for p in spiel.bestand:
                maengel = [bt for bt in sorted(p["fahrzeug"]["zustand"]) if p["fahrzeug"]["zustand"][bt] >= 3]
                if maengel:
                    aus.append({"art": "befehl", "wert": tu({"art": "reparieren", "fahrzeug": p["id"],
                                                             "bauteil": maengel[0], "qualitaet": "notloesung"})["ok"]})
                    break
        for _ in range(spiel.faktor):
            spiel.schritt()
    aus.append({"art": "ende", "wert": {"pruefsumme": spiel.protokoll.pruefsumme(), "kasse_cent": spiel.kasse_cent}})
    return aus


def verhandlung() -> dict:
    """Gespraechslagen und Ergebnisse aller Vorgehen aus tools/verhandlungssim.py (K2)."""
    import verhandlungssim as V
    lagen = V.erzeuge_lagen(120, seed="golden-k2")
    faelle = []
    for lage in lagen:
        k = lage.kunde
        ergebnisse = {}
        for v in V.VORGEHEN:
            e = V.spiele(lage, v)
            ergebnisse[v] = {
                "abschluss": e.abschluss, "grund": e.grund, "preis_cent": cent(e.preis_eur),
                "nachlass_cent": cent(e.nachlass_eur), "deckungsbeitrag_cent": cent(e.deckungsbeitrag_eur),
                "rohertrag_cent": cent(e.rohertrag_eur), "zusatz_db_cent": cent(e.zusatz_db_eur),
                "schaetzung_cent": cent(e.schaetzung_eur), "runden": e.runden, "eingaben": e.eingaben,
                "geduld_rest": e.geduld_rest, "vertrauen_ende": e.vertrauen_ende, "mit_beleg": e.mit_beleg,
                "mit_zugestaendnis": e.mit_zugestaendnis, "mit_preis": e.mit_preis,
                "offenlegung": e.offenlegung, "taeuschung_entdeckt": e.taeuschung_entdeckt}
        faelle.append({
            "nummer": lage.nummer, "standtage": lage.standtage, "einwaende": lage.einwaende,
            "belege": sorted(lage.belege_vorhanden),
            "posten": [[p[0], cent(p[1])] for p in lage.posten],
            "kunde": {"typ": k.typ, "quelle": k.quelle, "geduld": k.geduld, "vertrauen": k.vertrauen,
                      "besuch": k.besuch, "hat_altfahrzeug": k.hat_altfahrzeug, "budget_cent": cent(k.budget_eur)},
            "cent": {"schildpreis_eur": cent(lage.schildpreis_eur), "untergrenze_eur": cent(lage.untergrenze_eur),
                     "einkaufspreis_eur": cent(lage.einkaufspreis_eur), "zb_grund_eur": cent(lage.zb_grund_eur),
                     "zb_max_eur": cent(lage.zb_max_eur), "marktwert_eur": cent(lage.marktwert_eur),
                     "finanzierungsluft_eur": cent(lage.finanzierungsluft_eur)},
            "ergebnisse": ergebnisse})
    return {"_hinweis": "ERZEUGT von tools/erzeuge_golden.py aus tools/verhandlungssim.py. Nicht von Hand aendern.",
            "seed": "golden-k2", "faelle": faelle}


ERZEUGER = {"kern_basis.json": kern_basis, "wirtschaft.json": wirtschaft, "handel.json": handel,
            "verhandlung.json": verhandlung}


def erzeuge() -> dict[str, bytes]:
    return {name: (json.dumps(f(), ensure_ascii=False, indent=1) + "\n").encode("utf-8")
            for name, f in ERZEUGER.items()}


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--pruefe", action="store_true")
    a = p.parse_args(argv)
    soll = erzeuge()
    if a.pruefe:
        veraltet = [n for n, inhalt in soll.items()
                    if not os.path.isfile(os.path.join(ZIEL, n)) or open(os.path.join(ZIEL, n), "rb").read() != inhalt]
        print("VERALTET: " + ", ".join(veraltet) if veraltet else "AKTUELL: Golden-Vektoren entsprechen der Referenz.")
        return 1 if veraltet else 0
    os.makedirs(ZIEL, exist_ok=True)
    for name, inhalt in soll.items():
        open(os.path.join(ZIEL, name), "wb").write(inhalt)
        daten = json.loads(inhalt)
        print(f"GESCHRIEBEN: {name} - {len(daten.get('bedingungen', []))} Bedingungen, "
              f"{len(daten.get('statistik', {}))} Statistiken, "
              f"{len(daten.get('protokoll', {}).get('ereignisse', []))} Ereignisse")
    return 0


if __name__ == "__main__":
    sys.exit(main())
