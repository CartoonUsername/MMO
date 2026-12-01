#!/usr/bin/env python3
"""Liest eine Szene aus daten/drehbuch.json Schritt fuer Schritt - Spiegel von godot/skripte/drehbuch_leser.gd.

naechstes() liefert Anzeigeschritte ({"art": "rede", "sprecher": ..., "text": ...}), eine Wahl
({"art": "wahl", "optionen": [...]}, danach waehle(i)) oder {} am Ende der Szene. Entwicklernotizen
werden nie gezeigt; Varianten werden mit den bekannten Entscheidungen ausgewertet.
"""
from __future__ import annotations

import re


HAEPPCHEN = 130
NAMEN = ("vorname", "name_sie")  # Namen der Spielfigur im Drehbuch (AP23)


def haeppchen(text: str, grenze: int = HAEPPCHEN) -> list[str]:
    """Teilt einen langen Text an Satzenden in Stuecke von hoechstens grenze Zeichen (wie drehbuch_leser.gd)."""
    if len(text) <= grenze:
        return [text]
    saetze, start = [], 0
    for i, z in enumerate(text):
        if z in ".!?…" and (i + 1 == len(text) or text[i + 1] == " "):
            saetze.append(text[start:i + 1].strip())
            start = i + 1
    if text[start:].strip():
        saetze.append(text[start:].strip())
    aus, jetzt = [], ""
    for s in saetze:
        if jetzt and len(jetzt) + 1 + len(s) > grenze:
            aus.append(jetzt)
            jetzt = s
        else:
            jetzt = s if not jetzt else jetzt + " " + s
    if jetzt:
        aus.append(jetzt)
    return aus


class DrehbuchLeser:

    def __init__(self, drehbuch: dict, sprache: str = "de", entscheidungen: dict | None = None):
        self.drehbuch = drehbuch
        self.sprache = sprache
        self.entscheidungen = entscheidungen if entscheidungen is not None else {}
        self.szene: dict = {}
        self.werte: dict = {}
        self._warteschlange: list[dict] = []
        self._offene_wahl: list[dict] = []
        # Kurzfassung im Spiel (AP19, wie drehbuch_leser.gd): ohne Regie, Ort nur als Name, lange Reden in
        # Haeppchen von hoechstens HAEPPCHEN Zeichen.
        self.kurz = False

    def finde(self, szenen_id: str) -> dict:
        for teil in ("hauptgeschichte", "nebenquests"):
            for s in self.drehbuch.get(teil, []):
                if s["id"] == szenen_id:
                    return s
        return {}

    def starte(self, szenen_id: str) -> bool:
        self.szene = self.finde(szenen_id)
        self._warteschlange = list(self.szene.get("eintraege", []))
        self._offene_wahl = []
        return bool(self.szene)

    def titel(self) -> str:
        return str(self.szene.get("titel_" + self.sprache, ""))

    def naechstes(self) -> dict:
        if self._offene_wahl:
            return self._als_wahl(self._offene_wahl)
        while self._warteschlange:
            e = self._warteschlange.pop(0)
            if e["art"] == "notiz" or (self.kurz and e["art"] == "regie"):
                continue
            if e["art"] == "variante":
                self._warteschlange = self._passender_fall(e["faelle"]) + self._warteschlange
                continue
            if e["art"] == "antwort":
                self._offene_wahl = [e]
                while self._warteschlange and self._warteschlange[0]["art"] == "antwort":
                    self._offene_wahl.append(self._warteschlange.pop(0))
                return self._als_wahl(self._offene_wahl)
            a = self._anzeige(e)
            if self.kurz and a["art"] == "ort":
                a["text"] = ""
            if self.kurz and a["art"] == "rede":
                teile = haeppchen(a["text"])
                a["text"] = teile[0]
                self._warteschlange = [dict(e, art="_fortsetzung", _text=x) for x in teile[1:]] + self._warteschlange
            return a
        return {}

    def waehle(self, index: int) -> dict:
        if not 0 <= index < len(self._offene_wahl):
            return {}
        gewaehlt = self._offene_wahl[index]
        self._warteschlange = list(gewaehlt.get("zweig", [])) + self._warteschlange
        self._offene_wahl = []
        if "wahl" not in gewaehlt:
            return {}
        abschnitt = str(self.szene.get("abschnitt", ""))
        auftrag = abschnitt if abschnitt.startswith("akt_") else self.szene.get("id", "")
        return {"auftrag": auftrag, "entscheidung": gewaehlt["entscheidung"], "wahl": gewaehlt["wahl"]}

    def _als_wahl(self, gruppe: list[dict]) -> dict:
        return {"art": "wahl", "optionen": [self._text(a, "text") for a in gruppe]}

    def _anzeige(self, e: dict) -> dict:
        if e["art"] == "_fortsetzung":
            return {"art": "rede", "sprecher": self._text(e, "sprecher"), "figur": e.get("figur", ""),
                    "text": e["_text"], "fortsetzung": True}
        aus = {"art": e["art"]}
        if e["art"] == "rede":
            aus.update(sprecher=self._text(e, "sprecher"), figur=e.get("figur", ""), text=self._text(e, "text"))
        elif e["art"] == "ort":
            aus.update(ort=self._text(e, "ort"), text=self._text(e, "text"))
        elif e["art"] == "tabelle":
            aus["zeilen"] = e.get("zeilen_" + self.sprache, [])
        elif e["art"] == "liste":
            aus["punkte"] = e.get("punkte_" + self.sprache, [])
        else:
            aus["text"] = self._text(e, "text")
        return aus

    def _text(self, e: dict, feld: str) -> str:
        return self.ersetze(str(e.get(f"{feld}_{self.sprache}", e.get(f"{feld}_de", ""))))

    def ersetze(self, text: str) -> str:
        for k, v in self.werte.items():
            text = text.replace("{" + str(k) + "}", str(v))
        # Ohne Spielfigur faellt die Anrede samt Komma weg (AP23, wie drehbuch_leser.gd)
        for k in NAMEN:
            text = re.sub(r",?\s*\{" + k + r"\}", "", text)
        return re.sub(r"\{[a-z_]+\}", "–", text)

    def _passender_fall(self, faelle: list[dict]) -> list[dict]:
        for f in faelle:
            b = f.get("bedingung_de", "")
            if b != "sonst" and self.bedingung_erfuellt(b):
                return list(f["eintraege"])
        for f in faelle:
            if f.get("bedingung_de", "") == "sonst":
                return list(f["eintraege"])
        return []

    def bedingung_erfuellt(self, bedingung: str) -> bool:
        ungleich = "≠" in bedingung
        teile = bedingung.split("≠" if ungleich else "=", 1)
        if len(teile) != 2:
            return False
        schluessel = teile[0].strip()
        wert = (teile[1].strip().split(" ") or [""])[0]
        if schluessel not in self.entscheidungen:
            return False
        return (str(self.entscheidungen[schluessel]) != wert) if ungleich \
            else (str(self.entscheidungen[schluessel]) == wert)
