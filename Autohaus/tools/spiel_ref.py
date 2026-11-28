#!/usr/bin/env python3
"""Python-Referenz der Handelskette im Regelkern (M1, ap_handel_kern).

Ein Spiel ist Zustand plus zwei Eingaenge (Kapitel 04, Abschnitte 3.2 und 6):
    befehl({"art": ...})  -> {"ok": True, "ereignisse": [...]} oder {"ok": False, "grund": ...}
    schritt()             -> ein Markttag in fester Reihenfolge (04 Abschnitt 6.3)

Die Kette dieser Stufe: drei Angebote je Spieltag, Sichtpruefung, Kauf, Reparatur in der
eigenen Werkstatt, Inserat, Kunde, Abrechnung mit Differenzbesteuerung. Geld im Zustand in
ganzen Cent, in Ereignissen in ganzen Euro (Kanon datentypen.betrag_eur). Zufall nur ueber
kern_ref.zufall bzw. preissim._samen, also SHA-256 - Godot (godot/kern/spiel.gd) rechnet
dieselben Zahlen.

Festlegungen dieser Stufe, Vorschlag (Claude, autorisiert nach CLAUDE.md), konfigurierbar
ueber KONFIG:
- Gekauft wird zum geforderten Preis oder darueber; Feilschen kommt mit ap_verhandlung_kern.
- Der Kunde zahlt den Inseratspreis abzueglich des Verhandlungsnachlasses aus K1.
- Ein Fahrzeug in der Werkstatt kann nicht verkauft werden.
- Fixkosten, Loehne und Aufbereitung sind noch nicht Teil der Kette (folgen mit K10).
- Die Kasse darf unter null fallen (Kontokorrent; Zinsen folgen mit K10). Reicht sie nicht mehr
  fuer warnschwelle_markttage laufende Kosten, schreibt der Tageswechsel eine liquiditaetswarnung.
"""
from __future__ import annotations

import copy
import math
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kern_ref as K  # noqa: E402
import preissim as P  # noqa: E402

KONFIG = {
    "startkasse_cent": 4_850_000,
    "region": "walbek",
    "angebote_je_spieltag": 3,
    "kanal": "onlineboerse",
    "kanaele": ["hof", "onlineboerse"],
    "fotos": 12,
    "kundentyp": "familie",
    "sichtpruefung_minuten": 20,
    "warnschwelle_markttage": 14,
    "bot_reserve_cent": 500_000,
}


def cent(eur: float) -> int:
    betrag = int(math.floor(abs(eur) * 100.0 + 0.5))
    return -betrag if eur < 0 else betrag


def eur(cent_betrag: int) -> int:
    """Cent -> ganze Euro fuer Ereignisse (halb weg von null)."""
    return K.teile_gerundet(cent_betrag, 100)


def _nummer(kennung: str) -> int:
    return int(kennung[1:])


class Spiel:
    def __init__(self, seed: str, modell: dict, kanon_roh: dict, konfig: dict | None = None):
        self.seed = str(seed)
        self.modell = modell
        self.kanon_roh = kanon_roh
        self.kanon = {"segmente": {s["id"]: s for s in kanon_roh["segmente"]},
                      "marken": {m["id"]: m for m in kanon_roh["marken"]},
                      "regionen": {r["id"]: r for r in kanon_roh["welt"]["regionen"]}}
        self.konfig = dict(KONFIG, **(konfig or {}))
        self.faktor = int(modell["zeit"]["marktzeit_faktor"])
        self.markt = P.Markt(self.seed, modell, self.kanon)
        self.protokoll = K.Protokoll(kanon_roh)
        self.markttag = 0
        self.kasse_cent = int(self.konfig["startkasse_cent"])
        self.angebote: list[dict] = []
        self.bestand: list[dict] = []
        self.werkstatt: list[dict] = []
        self.verkauft: list[dict] = []
        self.zaehler = {"angebot": 0, "fahrzeug": 0, "auftrag": 0, "kunde": 0}
        self._tagesbuch = {"einnahmen": 0, "ausgaben": 0}
        self._neue_angebote()

    # ------------------------------------------------------------------ Hilfen
    @property
    def spieltag(self) -> int:
        return self.markttag // self.faktor + 1

    def _tag(self) -> P.Tag:
        return P.tag_aus_markttag(self.markttag, self.modell)

    def _schreibe(self, eid: str, parameter: dict) -> dict:
        return self.protokoll.schreibe(self.spieltag, self.markttag, eid, parameter)

    def _fahrzeug(self, werte: dict) -> P.Fahrzeug:
        return P.Fahrzeug(**copy.deepcopy(werte))

    def _buche(self, betrag_cent: int) -> None:
        self.kasse_cent += betrag_cent
        self._tagesbuch["einnahmen" if betrag_cent > 0 else "ausgaben"] += abs(betrag_cent)

    def _suche(self, liste: list[dict], kennung) -> dict | None:
        return next((e for e in liste if e["id"] == kennung), None)

    # ------------------------------------------------------------------ Angebote
    def _neue_angebote(self) -> list[dict]:
        tag = self._tag()
        self.angebote = []
        neu = []
        for _ in range(int(self.konfig["angebote_je_spieltag"])):
            self.zaehler["angebot"] += 1
            nr = self.zaehler["angebot"]
            f = P.erzeuge_angebot(self.seed, nr, tag, self.konfig["region"], self.modell, self.kanon)
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            forderung = cent(self._forderung(f, mw, nr, tag))
            a = {"id": f"a{nr}", "fahrzeug": vars(f), "forderung_cent": forderung,
                 "marktwert_cent": cent(mw), "geprueft": False}
            self.angebote.append(a)
            neu.append(self._schreibe("inserat_gesichtet", {
                "angebot": a["id"], "quelle": f.einkaufsquelle, "fahrzeug": a["id"],
                "preisforderung_eur": eur(forderung), "verkaeufertyp": f.einkaufsquelle}))
        return neu

    def _forderung(self, f: P.Fahrzeug, marktwert_eur: float, nr: int, tag: P.Tag) -> float:
        """Preisforderung des Verkaeufers, wie preissim.Betrieb._einkaufspreis."""
        cfg = self.modell["einkauf"]["abschlag_erwartet"]
        grund = cfg.get(f.einkaufsquelle, 0.2)
        u = P._gleichverteilt(self.seed, "abschlag", nr)
        abschlag = grund + (u - 0.5) * 2 * cfg["streuung"]
        if marktwert_eur < cfg["kleinbetrag_grenze_eur"]:
            anteil = 1.0 - marktwert_eur / cfg["kleinbetrag_grenze_eur"]
            abschlag += (cfg["kleinbetrag_abschlag_max"] - grund) * anteil
        abschlag -= self.markt.einkaufsaufschlag(f.segment, tag.markttag)
        abschlag = max(0.0, min(0.6, abschlag))
        preis = marktwert_eur * (1.0 - abschlag)
        if f.einkaufsquelle == "haendlerauktion":
            nk = self.modell["nebenkosten"]
            preis += nk["auktion_kommission_fix_eur"] + nk["auktion_kommission_anteil"] * preis
        return preis

    # ------------------------------------------------------------------ Befehle
    def befehl(self, b: dict) -> dict:
        art = b.get("art")
        vorher = len(self.protokoll.ereignisse)
        if art == "pruefen":
            ergebnis = self._pruefen(b)
        elif art == "kaufen":
            ergebnis = self._kaufen(b)
        elif art == "reparieren":
            ergebnis = self._reparieren(b)
        elif art == "inserieren":
            ergebnis = self._inserieren(b)
        else:
            ergebnis = {"ok": False, "grund": "unbekannter_befehl"}
        if ergebnis.get("ok"):
            ergebnis["ereignisse"] = self.protokoll.ereignisse[vorher:]
        return ergebnis

    def _pruefen(self, b: dict) -> dict:
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        kosten = cent(self.modell["einkauf"]["pruefstufen"]["sichtpruefung"]["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if kosten:
            self._buche(-kosten)
        a["geprueft"] = True
        befunde = [bt for bt in P.STANDARDZUSTAND if a["fahrzeug"]["zustand"].get(bt, 2) >= 3]
        self._schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde,
                                                       "dauer_minuten": self.konfig["sichtpruefung_minuten"]})
        return {"ok": True, "befunde": befunde}

    def _kaufen(self, b: dict) -> dict:
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        preis = int(b.get("preis_cent", 0))
        if preis < a["forderung_cent"]:
            return {"ok": False, "grund": "preis_zu_niedrig"}
        if preis > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self.angebote.remove(a)
        self._buche(-preis)
        self.zaehler["fahrzeug"] += 1
        fid = f"f{self.zaehler['fahrzeug']}"
        f = dict(a["fahrzeug"], einkaufspreis_eur=preis / 100.0, kanaele=list(self.konfig["kanaele"]),
                 fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
        self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": preis, "reparatur_cent": 0,
                             "standkosten_cent": 0, "eingang_markttag": self.markttag,
                             "inserat_cent": None, "angebot": a["id"], "_woche": 0})
        self.markt.melde_kauf(f["segment"], self.markttag)
        mw = a["marktwert_cent"]
        self._schreibe("fahrzeug_gekauft", {
            "fahrzeug": fid, "verkaeufer": a["id"], "quelle": f["einkaufsquelle"], "kaufpreis_eur": eur(preis),
            "marktwert_eur": eur(mw), "abschlag_prozent": K.teile_gerundet((mw - preis) * 10000, mw) if mw else 0,
            "tag": self.spieltag})
        return {"ok": True, "fahrzeug": fid}

    def _reparieren(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        bauteil = b.get("bauteil")
        if bauteil not in P.STANDARDZUSTAND:
            return {"ok": False, "grund": "bauteil_unbekannt"}
        if p["fahrzeug"]["zustand"].get(bauteil, 2) <= 2:
            return {"ok": False, "grund": "nicht_noetig"}
        if any(w["fahrzeug"] == p["id"] and w["bauteil"] == bauteil for w in self.werkstatt):
            return {"ok": False, "grund": "schon_beauftragt"}
        r = P.reparaturkosten(self._fahrzeug(p["fahrzeug"]), bauteil, "standard", "eigene_werkstatt",
                              None, self.modell, self.kanon)
        kosten = cent(r["gesamt_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        self.zaehler["auftrag"] += 1
        wid = f"w{self.zaehler['auftrag']}"
        self.werkstatt.append({"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": kosten,
                               "rest_markttage": max(1, math.ceil(r["dauer_markttage"])),
                               "stunden": max(1, math.ceil(r["stunden"]))})
        self._schreibe("werkstattauftrag_erstellt", {
            "auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil, "qualitaetsstufe": "standard",
            "kosten_geplant_eur": eur(kosten), "dauer_geplant_stunden": max(1, math.ceil(r["stunden"]))})
        return {"ok": True, "auftrag": wid}

    def _inserieren(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        preis = int(b.get("preis_cent", 0))
        if preis <= 0:
            return {"ok": False, "grund": "preis_ungueltig"}
        p["inserat_cent"] = preis
        niveau = P.marktwert(self._fahrzeug(p["fahrzeug"]), self._tag(), self.markt, modell=self.modell,
                             kanon=self.kanon)["inseratsniveau_eur"]
        self._schreibe("fahrzeug_inseriert", {
            "fahrzeug": p["id"], "preis_eur": eur(preis), "kanal": self.konfig["kanal"],
            "preislabel": P.preislabel(preis / 100.0, niveau, self.modell)["label"], "markttag": self.markttag})
        return {"ok": True}

    # ------------------------------------------------------------------ Schritt
    def schritt(self) -> list[dict]:
        """Ein Markttag in der Reihenfolge aus Kapitel 04 Abschnitt 6.3."""
        vorher = len(self.protokoll.ereignisse)
        self.markttag += 1
        neuer_spieltag = self.markttag % self.faktor == 0
        # 1. zeit
        if neuer_spieltag:
            self._tag_abschliessen(self.spieltag - 1)
            self._schreibe("marktzeit_fortgeschritten", {"tag": self.spieltag, "markttage": self.faktor,
                                                         "faktor": self.faktor})
        tag = self._tag()
        laufend = 0
        # 3. bestand: Standkosten, nach Fahrzeugnummer
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            f = self._fahrzeug(p["fahrzeug"])
            wert = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            satz = cent(P.standkosten(1, f, tag, self.markt, modell=self.modell, kanon=self.kanon,
                                      wert_eur=wert)["satz_eur_je_markttag"])
            self._buche(-satz)
            laufend += satz
            p["standkosten_cent"] += satz
            p["_woche"] += satz
            if neuer_spieltag:
                tage = min(self.faktor, self.markttag - p["eingang_markttag"])
                self._schreibe("standkosten_verbucht", {"fahrzeug": p["id"], "markttage": tage,
                                                        "satz_eur": eur(K.teile_gerundet(p["_woche"], tage)),
                                                        "betrag_eur": eur(p["_woche"])})
                p["_woche"] = 0
        # 4. werkstatt, nach Auftragsnummer
        for w in sorted(self.werkstatt, key=lambda x: _nummer(x["id"])):
            w["rest_markttage"] -= 1
            if w["rest_markttage"] <= 0:
                p = self._suche(self.bestand, w["fahrzeug"])
                ziel = int(self.modell["reparatur"]["zielstufe_nach_reparatur"])
                p["fahrzeug"]["zustand"][w["bauteil"]] = ziel
                self.werkstatt.remove(w)
                self._schreibe("werkstattauftrag_abgeschlossen", {
                    "auftrag": w["id"], "fahrzeug": w["fahrzeug"], "kosten_eur": eur(w["kosten_cent"]),
                    "dauer_stunden": w["stunden"], "zustand_nachher": ziel, "nacharbeit_noetig": False})
        # 5. angebote
        if neuer_spieltag:
            self._neue_angebote()
        # 6. kunden, nach Fahrzeugnummer
        in_werkstatt = {w["fahrzeug"] for w in self.werkstatt}
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p["inserat_cent"] is None or p["id"] in in_werkstatt:
                continue
            f = self._fahrzeug(p["fahrzeug"])
            chance = P.verkaufswahrscheinlichkeit(f, p["inserat_cent"] / 100.0, tag, self.markt,
                                                  modell=self.modell, kanon=self.kanon)["p"]
            if K.zufall(self.seed, "kunden", p["id"], self.markttag, 0) >= chance:
                continue
            self._verkaufe(p, f, tag)
        # 8. finanzen: Fruehwarnung, einmal je Spieltag
        if neuer_spieltag and laufend > 0:
            schwelle = laufend * int(self.konfig["warnschwelle_markttage"])
            if self.kasse_cent < schwelle:
                self._schreibe("liquiditaetswarnung", {
                    "liquiditaet_eur": eur(self.kasse_cent), "schwelle_eur": eur(schwelle),
                    "tage_bis_zahlungsunfaehigkeit": max(0, self.kasse_cent // laufend),
                    "vorschlaege": ["preise_senken", "an_grosshandel_abgeben", "einkauf_pausieren"]})
        return self.protokoll.ereignisse[vorher:]

    def _verkaufe(self, p: dict, f: P.Fahrzeug, tag: P.Tag) -> None:
        markttage = self.markttag - p["eingang_markttag"]
        nachlass = P.verhandlungsnachlass(K.zufall(self.seed, "kunden", p["id"], self.markttag, 1),
                                          markttage, self.konfig["kundentyp"], self.modell)
        vk = cent(p["inserat_cent"] / 100.0 * (1.0 - nachlass))
        steuer = cent(P.differenzbesteuerung(p["ek_cent"] / 100.0, vk / 100.0, self.modell)["umsatzsteuer_eur"])
        ruecklage = cent(P.gewaehrleistungsrisiko(f, vk / 100.0, True, self.modell)["ruecklage_eur"])
        self._buche(vk)
        self._buche(-steuer)
        self._buche(-ruecklage)
        self.zaehler["kunde"] += 1
        kid = f"k{self.zaehler['kunde']}"
        rohertrag = vk - p["ek_cent"] - p["reparatur_cent"]
        bleibt = rohertrag - steuer - p["standkosten_cent"] - ruecklage
        self.bestand.remove(p)
        self.markt.melde_verkauf(f.segment, f.region, self.markttag)
        self.verkauft.append({"id": p["id"], "kunde": kid, "vk_cent": vk, "ek_cent": p["ek_cent"],
                              "reparatur_cent": p["reparatur_cent"], "standkosten_cent": p["standkosten_cent"],
                              "steuer_cent": steuer, "ruecklage_cent": ruecklage, "rohertrag_cent": rohertrag,
                              "bleibt_uebrig_cent": bleibt, "markttage": markttage})
        self._schreibe("fahrzeug_verkauft", {
            "fahrzeug": p["id"], "kunde": kid, "verkaufspreis_eur": eur(vk), "einkaufspreis_eur": eur(p["ek_cent"]),
            "standtage": (markttage + self.faktor - 1) // self.faktor, "markttage": markttage,
            "rohertrag_eur": eur(rohertrag), "differenzbesteuerung": True, "kanal": self.konfig["kanal"]})

    def _tag_abschliessen(self, spieltag: int) -> None:
        ein, aus = self._tagesbuch["einnahmen"], self._tagesbuch["ausgaben"]
        self.protokoll.schreibe(spieltag, self.markttag, "tag_abgeschlossen", {
            "tag": spieltag, "einnahmen_eur": eur(ein), "ausgaben_eur": eur(aus), "ergebnis_eur": eur(ein - aus),
            "liquiditaet_eur": eur(self.kasse_cent)})
        self._tagesbuch = {"einnahmen": 0, "ausgaben": 0}

    # ------------------------------------------------------------------ Lesen
    def zustand(self) -> dict:
        """Kopie fuer die Darstellung (04 Abschnitt 3.2: nur lesen)."""
        return copy.deepcopy({"markttag": self.markttag, "spieltag": self.spieltag, "kasse_cent": self.kasse_cent,
                              "angebote": self.angebote, "bestand": self.bestand, "werkstatt": self.werkstatt,
                              "verkauft": self.verkauft})


# ---------------------------------------------------------------------- Lehrbuch-Bot

def bot_befehle(spiel: Spiel) -> list[dict]:
    """Befehle eines ehrlichen Haendlers fuer den jetzigen Augenblick (nur Python; Godot spielt
    die aufgezeichneten Befehle nach). Kauft nur unter der Top-down-Grenze, repariert Technik,
    inseriert zum Inseratsniveau."""
    befehle: list[dict] = []
    tag = spiel._tag()
    for a in list(spiel.angebote):
        if not a["geprueft"]:
            befehle.append({"art": "pruefen", "angebot": a["id"]})
        f = spiel._fahrzeug(a["fahrzeug"])
        grenze = P.max_einkaufspreis(f, tag, None, "keine", None, "eigene_werkstatt", True, spiel.markt,
                                     spiel.seed, spiel.modell, spiel.kanon)["max_einkaufspreis_eur"]
        frei = spiel.kasse_cent - spiel.konfig["bot_reserve_cent"]
        if a["forderung_cent"] <= cent(grenze) and a["forderung_cent"] <= frei * 0.6:
            befehle.append({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
    return befehle


def bot_nach_kauf(spiel: Spiel) -> list[dict]:
    befehle: list[dict] = []
    offen = {(w["fahrzeug"], w["bauteil"]) for w in spiel.werkstatt}
    for p in spiel.bestand:
        if p["inserat_cent"] is not None:
            continue
        maengel = [bt for bt in spiel.modell["zustand"]["technikbauteile"]
                   if p["fahrzeug"]["zustand"].get(bt, 2) >= 3 and (p["id"], bt) not in offen]
        for bt in maengel:
            befehle.append({"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt})
        if not maengel and not any(w["fahrzeug"] == p["id"] for w in spiel.werkstatt):
            niveau = P.marktwert(spiel._fahrzeug(p["fahrzeug"]), spiel._tag(), spiel.markt, modell=spiel.modell,
                                 kanon=spiel.kanon)["inseratsniveau_eur"]
            befehle.append({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": cent(niveau)})
    return befehle


def spiele_bot(seed: str, markttage: int, modell: dict, kanon_roh: dict) -> tuple[Spiel, list[dict]]:
    """Laesst den Bot spielen und zeichnet jeden Befehl mit Markttag und Ergebnis auf (Replay)."""
    spiel = Spiel(seed, modell, kanon_roh)
    aufzeichnung: list[dict] = []

    def fuehre(b: dict) -> None:
        r = spiel.befehl(b)
        aufzeichnung.append({"markttag": spiel.markttag, "befehl": b, "ok": r["ok"], "grund": r.get("grund")})

    for _ in range(markttage):
        if spiel.markttag % spiel.faktor == 0:
            for b in bot_befehle(spiel):
                fuehre(b)
        for b in bot_nach_kauf(spiel):
            fuehre(b)
        spiel.schritt()
    return spiel, aufzeichnung
