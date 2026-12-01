#!/usr/bin/env python3
"""Textmodus (M1, ap_textmodus): das Spiel ohne Grafik auf der Python-Referenz spielen.

Fuer Inhaber und Tester: dieselben Regeln wie in Godot (spiel_ref.Spiel, gegen Godot auf den Cent
geprueft), Szenen aus dem Drehbuch, Verkaufsgespraech, Auktion, Pruefung. Jede Eingabe ist ein
Befehl an den Kern; der Textmodus rechnet nichts selbst.

    python3 tools/spiele_text.py                 # neues Spiel, Seed aus der Uhrzeit
    python3 tools/spiele_text.py --seed probe-1  # wiederholbar
    python3 tools/spiele_text.py --aufzeichnung lauf.jsonl   # Befehle mitschreiben (Replay)
    python3 tools/spiele_text.py < befehle.txt   # Befehle aus einer Datei

"hilfe" zeigt alle Befehle.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402
from drehbuch_leser import DrehbuchLeser  # noqa: E402

KERN = os.path.join(os.path.dirname(HIER), "godot", "daten", "kern")
SPIELMODUS = S.SPIELMODUS

HILFE = """Befehle (Kennungen wie a3, f2, v1, l4, r1 stehen in den Listen):
  lage                     Kopf, Kapitelaufgaben, wartende Kunden, faellige Szenen
  angebote | bestand       Listen
  pruefen a3|f2            Sichtpruefung          kaufen a3 [euro]       Kaufen (Forderung, wenn ohne Betrag)
  probefahrt a3            Probefahrt mit dem Verkaeufer (Motor, Getriebe, Fahrwerk, Bremsen, Elektrik)
  auftrag a3 technik|vollcheck|gutachten   Pruefauftrag (49/89/299 EUR), Ergebnis mit dem naechsten Tag
  schritt a3 papiere|historie|lack|fehler  Pruefschritt (0/15/29/25 EUR): Papiere, Historienabgleich,
                           Lackschichtmessung, Fehlerspeicher - deckt Betrug auf
  schritt a3 anzeige|nachfrage|teppich|unterboden   weitere Schritte (0/0/0/20 EUR): Anzeige lesen und
                           Nachfrage vom Schreibtisch, Teppich und Unterboden vor Ort (AP39)
  standorte                eigene Grundstuecke mit Bautypen, Standorte mit Ausbaustufen (AP48)
  bauen bauluecke_grauthal autohaus|verkaufsplatz   auf eigenem Grundstueck bauen
  standortstufe eigen_bauluecke_grauthal werbepylon   Standort ausbauen (plaetze_1, plaetze_2, werbepylon, schauraum)
  auftraege                Nebenquests: Angebote, laufende und erledigte Auftraege (AP41)
  auftrag nq_x annehmen|ablehnen   ein angebotenes Auftragsangebot beantworten
  routine a3 kurz|haus     Pruefroutine in einem Gang (Kurzrunde ab 10 Besichtigungen)
  diagnose                 Diagnosestufe, Bonus, Hinweisquote, Routinen
  figur Ada Dornegg [frau|herr|keine] [werkstatt|verkauf|kaufmann]   Spielfigur festlegen (nur am ersten Morgen)
  ausbau | bauen stufe     Ausbaustufen mit Status, eine Stufe beauftragen (Bau-Engine)
  grundstuecke | grundstueck id kaufen|pachten|pacht_beenden|verpachten|verpachtung_beenden|verkaufen
  zweige | zweig grauthal  Zweigbetriebe mit Status, Plaetzen, Nachfrage; einen Zweigbetrieb bauen
  umstellen f2 grauthal|hof   ein Auto per Ueberfuehrung in einen Zweigbetrieb oder zurueck zum Hof
  personal | ausschreiben mechaniker|werkstattmeister|verkaeufer|aufbereiter | einstellen b1
  gehalt m1 3200 | kuendigen m1 | hausaufbereitung f2 basis|standard|premium   Mitarbeiter
  verkauf | bank | zusatz garantie|zulassung|winterraeder an|aus   Bank und Zusatzprodukte
  inserat f2 [onlineboerse,anzeigenblatt] keine|handy|sorgfaeltig|profi [beschreibung] | werbung 0..3
  einkauf | einkaufsauftrag 9000 150000 [kleinwagen,kompaktklasse] | einkaufsauftrag aus | paket p1
  kundenwerkstatt | annehmen c1 | ablehnen c1   Kundenauftraege der Werkstatt
  rang                     Haendlerrang mit Nachweisen fuer den naechsten Rang
  marken | markenvertrag kaldra [kuendigen] | neuwagen n1   Markenvertrag und Neuwagen-Kontingent
  kalender | einlagern f2 | auslagern f2   Saisonvorschau, Marktursachen, Winterlager
  konkurrenz | rivalenangebot v1 ja|nein   Rivalen, Preisaktionen, Ankaufangebote
  kennzeichen              Zulassungsstelle: rotes Haendlerkennzeichen (600 EUR, ein Jahr, keine Kurzzeitkennzeichen)
  schrott f2               zum Schrottplatz Immen: verschrotten zum Schrottwert
  hu f2                    zur Pruefstelle fahren (HU 163 EUR, Nachpruefung 20 EUR)
  aufbereiten f2 basis|standard|premium     zur Aufbereitung Walbek fahren
  fremd f2 kessel|jandt|brauch bauteil     zur Werkstatt Kessel, zum Reifenhaus Jandt oder zur Lackiererei Brauch
  kredit 5000 | tilgen 5000                Regionalbank Grauthal (Rahmen 60 Prozent des Bestandswerts)
  gebraucht f2 motor       Gebrauchtteil vom Teilehof Grasnick (ein Zehntel, haelt nicht immer)
  export f2                an den Export am Speditionshof abgeben (82 Prozent des Marktwerts minus 150 EUR)
  markt nordkranz|lenkeit  Preise bei Nordkranz oder Autohaus Lenkeit ansehen
  reparieren f2 motor      Werkstattauftrag       inserieren f2 [euro]   Inserat (Inseratsniveau, wenn ohne Betrag)
  papiere f2 | gutachten f2                       reklamation r1 nachbessern|ablehnen
  szene                    faellige Szenen lesen und entscheiden
  kunde v1                 Verkaufsgespraech fuehren (darin: hilfe)
  auktion                  Haendlerauktion Lindhafen (ab Kapitel 4)   bieten l3 euro
  pruefung                 Innungspruefung "Geprueftes Haus" beantragen (ab Kapitel 5)
  tag [n]                  Tag(e) beenden
  ende                     Spiel beenden"""

GESPRAECH_HILFE = """Im Gespraech:  bedarf | zeigen | 1..n (Antwort auf den Einwand) | weiter (Einwand uebergehen)
  zugabe | forderung (Kunde nennt Preis) | annehmen | halten | abschluss | gehen
  altwagen (bewerten) | anrechnen euro | zurueck"""


def eur(cent: int) -> str:
    s = f"{abs(round(cent / 100)):,}".replace(",", ".")
    return ("-" if cent < 0 else "") + s + " €"



def _standort(kurz: str) -> str:
    """grauthal -> zweigbetrieb_grauthal; hof bleibt hof."""
    return kurz if kurz == "hof" or kurz.startswith("zweigbetrieb_") else "zweigbetrieb_" + kurz

class Textspiel:

    def __init__(self, seed: str, sprache: str = "de", aus=None, aufzeichnung=None, ausfuehrlich: bool = False):
        self.ausfuehrlich = ausfuehrlich  # Szenen mit Regie und Ortsbeschreibung (sonst Kurzfassung, AP19)
        lade = lambda n: json.load(open(os.path.join(KERN, n + ".json"), encoding="utf-8"))  # noqa: E731
        self.quests, self.drehbuch, self.kanon_roh = lade("quests"), lade("drehbuch"), lade("kanon")
        self.spiel = S.Spiel(seed, P.lade_modell(), self.kanon_roh, dict(SPIELMODUS), self.quests, lade("verhandlung"))
        self.kanon = self.spiel.kanon
        self.spiel.inspektion = json.load(open(os.path.join(KERN, "inspektion.json"), encoding="utf-8")) \
            if os.path.exists(os.path.join(KERN, "inspektion.json")) else None
        self.sprache = sprache
        self.aus = aus or sys.stdout
        self.aufzeichnung = aufzeichnung
        self.eingaben = None

    # ------------------------------------------------------------- Hilfen
    def sag(self, text: str = "") -> None:
        print(text, file=self.aus)

    def befehl(self, b: dict, gut: str = "") -> dict:
        r = self.spiel.befehl(b)
        if self.aufzeichnung is not None:
            self.aufzeichnung.write(json.dumps({"markttag": self.spiel.markttag, "befehl": b, "ok": r["ok"]},
                                               ensure_ascii=False) + "\n")
        if not r["ok"]:
            self.sag("  Geht nicht: " + str(r.get("grund", "?")).replace("_", " "))
        elif r.get("grund") == "schon_verkauft":
            self.sag("  Schon weg - ein anderer Haendler war schneller.")
        elif r.get("grund") == "vorkasse_verloren":
            self.sag("  Vorkasse ueberwiesen - und das Auto gab es nie. Das Geld ist weg.")
        elif gut:
            self.sag("  " + gut)
        return r

    def name(self, fid: str) -> str:
        p = self.spiel._suche(self.spiel.bestand, fid)
        if p and p.get("geerbt"):
            g = next(x for x in self.quests["geerbte_fahrzeuge"] if x["id"] == p["geerbt"])
            return f"{fid} {g['name_' + self.sprache]}"
        return fid

    def fahrzeug(self, f: dict) -> str:
        marke = self.kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
        segment = self.kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"])
        km = f"{int(f['km']):,}".replace(",", ".")
        return f"{marke} {segment}, {int(f['alter_jahre'])} J, {km} km"

    def kapitel(self) -> int:
        return max(self.spiel.kapitel) if self.spiel.kapitel else 0

    # ------------------------------------------------------------- Anzeigen
    def lage(self) -> None:
        s = self.spiel
        nr = self.kapitel()
        akt = self.quests["hauptquest"]["akte"][nr - 1] if nr else {}
        self.sag(f"\n== Tag {s.spieltag} · Kasse {eur(s.kasse_cent)} · Kapitel {nr}: {akt.get('titel_de', '')} ==")
        self.sag(f"   Bestand {len(s.bestand)}/{s.konfig['stellplaetze']} · Betrieb {eur(s.fixkosten_je_markttag_cent() * s.faktor)} je Tag")
        if s.konfig.get("tagesuhr"):
            u = s.uhr_minuten
            self.sag("   Feierabend: draussen geht heute nichts mehr" if s.feierabend()
                     else f"   Uhr {u // 60}:{u % 60:02d} (Feierabend 19 Uhr; Wege und Besichtigungen kosten Zeit)")
        if s.ruf_kaeufer:
            self.sag(f"   Ruf bei Kaeufern {s.ruf_kaeufer:+d} (wirkt auf die Verkaufschance)")
        if s.kreditschuld_cent():
            self.sag(f"   Kredit {eur(s.kreditschuld_cent())} (Zinsen monatlich)")
        for a in akt.get("aufgaben", []):
            fertig = s._erfuellt(a["trigger"])
            self.sag(("   [x] " if fertig else "   [ ] ") + a["text_de"])
        for g in s.gespraeche:
            if g["status"] == "offen":
                self.sag(f"   Kunde {g['id']} wartet bei {self.name(g['fahrzeug'])} -> 'kunde {g['id']}'")
        for r in s.reklamationen:
            if r["status"] == "offen":
                self.sag(f"   Reklamation {r['id']} zu {self.name(r['fahrzeug'])}: {eur(r['forderung_cent'])}")
        if s.pruefung is not None:
            self.sag(f"   Die Innungspruefer sind im Haus (noch {-(-s.pruefung['rest'] // s.faktor)} Tage).")
        if s.faellige_szenen():
            self.sag("   Eine Szene wartet -> 'szene'")

    def namen(self) -> dict:
        """Namen der Spielfigur fuer das Drehbuch (AP23, wie spiel.gd _namen)."""
        c = self.spiel.charakter
        en = self.sprache == "en"
        if not c:
            return {"anrede_brief": "Dear owner" if en else "Sehr geehrte Inhaberin, sehr geehrter Inhaber"}
        voll = f"{c['vorname']} {c['nachname']}"
        if c["anrede"] == "frau":
            sie, brief = ("Ms " if en else "Frau ") + c["nachname"], ("Dear Ms " if en else "Sehr geehrte Frau ") + c["nachname"]
        elif c["anrede"] == "herr":
            sie, brief = ("Mr " if en else "Herr ") + c["nachname"], ("Dear Mr " if en else "Sehr geehrter Herr ") + c["nachname"]
        else:
            sie, brief = voll, ("Dear " if en else "Guten Tag ") + voll
        return {"vorname": c["vorname"], "name_sie": sie, "anrede_brief": brief}

    def hinweise(self, aid: str) -> None:
        """Gefundene Betrugshinweise eines Angebots mit dem Text aus K9 (AP17)."""
        a = self.spiel._suche(self.spiel.angebote, aid)
        if a is None:
            return
        daten = {m["id"]: m for m in (self.spiel.inspektion or {}).get("betrugsmuster", [])}
        for hid in a.get("hinweise", []):
            muster, nr = hid.rsplit("_", 1)
            liste = daten.get(muster, {}).get("hinweise", [])
            i = int(nr) - 1
            text = liste[i]["text_de"] if i < len(liste) else (
                "Die Datenbank kennt einen hoeheren Kilometerstand von einer frueheren HU."
                if muster == "tachomanipulation" else "Die Datenbank kennt eine Schadenmeldung zu diesem Fahrzeug.")
            self.sag("  ! " + text)
        for m in a.get("betrug_erkannt", []):
            self.sag(f"  Nachgewiesen: {daten.get(m, {}).get('name_de', m)}. Neue Forderung {eur(a['forderung_cent'])}.")
        if a.get("verdacht_tacho") and "tachomanipulation" not in a.get("betrug_erkannt", []):
            self.sag("  Zwei Hinweise auf einen zurueckgedrehten Tacho - ein Verdacht, noch kein Beweis.")

    def angebote(self) -> None:
        for a in self.spiel.angebote:
            zusatz = ""
            geprueft = self.spiel.geprueft_bauteile(a)
            if geprueft:
                befunde = [b for b in geprueft if a["fahrzeug"]["zustand"].get(b, 2) >= 3]
                offen = [b for b in P.STANDARDZUSTAND if b not in geprueft]
                zusatz = " · Befunde: " + (", ".join(befunde) or "keine")
                if offen:
                    zusatz += " · nicht geprueft: " + ", ".join(offen)
            if a.get("pruefauftrag"):
                zusatz += f" · {a['pruefauftrag']['stufe']} laeuft"
            if a.get("gutachten"):
                zusatz += f" · Gutachten: Note {a['gutachten']['zustandsnote']}, " + \
                    (", ".join(a["gutachten"]["maengel"]) or "ohne Maengel")
            self.sag(f"  {a['id']}: {self.fahrzeug(a['fahrzeug'])} · Forderung {eur(a['forderung_cent'])}{zusatz}")

    def bestand(self) -> None:
        s = self.spiel
        werkstatt = {w["fahrzeug"] for w in s.werkstatt}
        for p in s.bestand:
            teile = []
            if p.get("geprueft"):
                befunde = [b for b in P.STANDARDZUSTAND if p["fahrzeug"]["zustand"].get(b, 2) >= 3]
                teile.append("Befunde: " + (", ".join(befunde) or "keine"))
            if p["id"] in werkstatt:
                teile.append("in der Werkstatt")
            if p.get("aufbereitung_auftrag"):
                teile.append("in der Aufbereitung")
            if s.hu_faellig(p["fahrzeug"]):
                teile.append("HU faellig")
            if p["inserat_cent"] is not None:
                teile.append("inseriert " + eur(p["inserat_cent"]))
            teile.append(f"{s.markttag - p['eingang_markttag']} Markttage")
            self.sag(f"  {self.name(p['id'])}: {self.fahrzeug(p['fahrzeug'])} · EK {eur(p['ek_cent'])} · " + " · ".join(teile))

    # ------------------------------------------------------------- Szenen
    def lies(self) -> str:
        zeile = self.eingaben.readline()
        if not zeile:
            raise EOFError
        if self.eingaben is not sys.stdin or not sys.stdin.isatty():
            self.sag("> " + zeile.rstrip())
        return zeile.strip()

    def szenen(self) -> None:
        for sid in self.spiel.faellige_szenen():
            leser = DrehbuchLeser(self.drehbuch, self.sprache, self.spiel.entscheidungen)
            leser.kurz = not self.ausfuehrlich
            leser.werte = self.namen()
            leser.starte(sid)
            self.sag(f"\n--- {leser.titel()} ---")
            sprecher = ""
            while True:
                schritt = leser.naechstes()
                if not schritt:
                    break
                if schritt["art"] == "wahl":
                    for i, o in enumerate(schritt["optionen"], 1):
                        self.sag(f"   {i}) {o}")
                    wahl = 0
                    while not 1 <= wahl <= len(schritt["optionen"]):
                        try:
                            wahl = int(self.lies() or "0")
                        except ValueError:
                            wahl = 0
                    e = leser.waehle(wahl - 1)
                    if e:
                        self.befehl({"art": "entscheiden", **e}, "Entschieden: " + e["wahl"].replace("_", " "))
                elif schritt["art"] == "rede":
                    sprecher = sprecher or schritt.get("figur", "")
                    self.sag(f"{schritt['sprecher']}: {schritt['text']}")
                elif schritt["art"] == "ort":
                    self.sag(f"[{schritt['ort']}] {schritt['text']}".rstrip())
                elif schritt["art"] == "tabelle":
                    for z in schritt["zeilen"]:
                        self.sag("   | " + " | ".join(map(str, z)))
                elif schritt["art"] == "liste":
                    for pkt in schritt["punkte"]:
                        self.sag("   - " + str(pkt))
                else:
                    self.sag(schritt.get("text", ""))
            self.befehl({"art": "szene_gesehen", "szene": sid, "person": sprecher})

    # ------------------------------------------------------------- Gespraech
    def zeige_gespraech(self, g: dict) -> None:
        sp, kunde = g["spiel"], g["lage"].kunde
        stimmung = next((x["name_de"] for x in sp.vd["stimmungsstufen"]
                         if x["vertrauen_bereich"][0] <= sp.vertrauen <= x["vertrauen_bereich"][1]), "?")
        typ = kunde.typ.replace("_", " ") if sp.bedarf_ermittelt else "noch unbekannt"
        self.sag(f"  Kunde ({typ}) · Stimmung {stimmung} · Geduld {sp.geduld} · Preis {eur(S.cent(sp.preis))}"
                 + (f" · bietet {eur(S.cent(g['angebot']))}" if g["angebot"] is not None else ""))
        if sp.offen:
            e = sp.katalog[sp.offen[0]]
            self.sag(f"  „{e['text_de']}“" + (" (muss geklaert werden)" if e["hart"] else ""))
            for i, o in enumerate(e["antwortoptionen"], 1):
                self.sag(f"   {i}) {o['text_de']}" + ("" if sp._option_waehlbar(o, sp.offen[0]) else "  [nicht moeglich]"))
        else:
            self.sag("  Keine offenen Einwaende.")
        a = g.get("altwagen")
        if a:
            self.sag(f"  Altwagen: {self.fahrzeug(a['fahrzeug'])} · Marktwert {eur(a['marktwert_cent'])} · "
                     f"Ihre Rechnung hoechstens {eur(a['vorschlag_cent'])} · {a['status']}")
        elif kunde.hat_altfahrzeug and sp.bedarf_ermittelt:
            self.sag("  Der Kunde hat einen Altwagen -> 'altwagen'")

    def gespraech(self, gid: str) -> None:
        g = self.spiel.gespraech(gid) if hasattr(self.spiel, "gespraech") else \
            next((x for x in self.spiel.gespraeche if x["id"] == gid), None)
        if g is None or g["status"] != "offen":
            self.sag("  Kein wartender Kunde " + gid)
            return
        self.sag(GESPRAECH_HILFE)
        zuege = {"bedarf": "bedarf", "zeigen": "praesentation", "weiter": "uebergehen", "zugabe": "zugabe",
                 "forderung": "forderung", "annehmen": "annehmen", "halten": "halten", "abschluss": "abschliessen",
                 "gehen": "aufgeben", "altwagen": "inzahlung_bewerten"}
        while g["status"] == "offen":
            self.zeige_gespraech(g)
            teile = self.lies().split()
            if not teile or teile[0] == "zurueck":
                return
            b = {"art": "gespraech", "verhandlung": gid}
            if teile[0] == "hilfe":
                self.sag(GESPRAECH_HILFE)
                continue
            if teile[0].isdigit() and g["spiel"].offen:
                optionen = g["spiel"].katalog[g["spiel"].offen[0]]["antwortoptionen"]
                i = int(teile[0]) - 1
                if 0 <= i < len(optionen):
                    self.befehl(dict(b, zug="antwort", option=optionen[i]["id"]))
                continue
            if teile[0] == "anrechnen" and len(teile) > 1:
                self.befehl(dict(b, zug="inzahlung_anbieten", betrag_cent=int(float(teile[1]) * 100)))
                continue
            if teile[0] in zuege:
                r = self.befehl(dict(b, zug=zuege[teile[0]]))
                if r["ok"] and teile[0] == "abschluss":
                    self.sag(f"  Handschlag: verkauft fuer {eur(r['preis_cent'])}.")
                continue
            self.sag("  ? (hilfe)")
        if g["status"] == "kunde_abgesprungen":
            self.sag("  Der Kunde ist gegangen.")

    # ------------------------------------------------------------- Auktion
    def auktion(self) -> None:
        s = self.spiel
        if s.auktion["woche"] != (s.spieltag - 1) // 7:
            if not self.befehl({"art": "auktion_betreten"})["ok"]:
                return
        self.sag("  Haendlerauktion Lindhafen - Gebote der anderen sind verdeckt; dazu Kommission und Transport.")
        for los in s.auktion["lose"]:
            self.sag(f"  {los['id']}: {self.fahrzeug(los['fahrzeug'])} · {los['status']}")

    # ------------------------------------------------------------- Schleife
    def spiele(self, eingaben=None) -> None:
        self.eingaben = eingaben or sys.stdin
        self.sag("Autohaus Dornegg - Textmodus. 'hilfe' zeigt die Befehle.")
        try:
            self.szenen()
        except EOFError:
            self.sag(f"Ende an Tag {self.spiel.spieltag}, Kasse {eur(self.spiel.kasse_cent)}.")
            return
        self.lage()
        while True:
            try:
                teile = self.lies().split()
            except EOFError:
                break
            if not teile:
                continue
            c, args = teile[0], teile[1:]
            if c == "ende":
                break
            try:
                self.ausfuehren(c, args)
            except EOFError:
                break
            if self.spiel.faellige_szenen():
                self.sag("  (Eine Szene wartet -> 'szene')")
        self.sag(f"Ende an Tag {self.spiel.spieltag}, Kasse {eur(self.spiel.kasse_cent)}.")

    def abend(self, b: dict) -> None:
        """Der Abendabschluss in Kurzform (fuenf Zahlen, Ursache, Vorschau, Ziel)."""
        self.sag(f"  -- Abend, Tag {b['tag']} --")
        self.sag(f"  Handelsspanne aus Verkaeufen {eur(b['rohertrag_cent'])} ({eur(b['rohertrag_cent'] - b['rohertrag_vortag_cent'])} ggue. gestern)")
        self.sag(f"  Nach Standkosten und Steuer  {eur(b['bleibt_cent'])} ({eur(b['bleibt_cent'] - b['bleibt_woche_cent'])} ggue. Wochenmittel)")
        self.sag(f"  Kasse in sieben Tagen        {eur(b['kasse_in_sieben_cent'])} (ohne Verkaeufe)")
        self.sag(f"  Markttage im Bestand         {b['standzeit_mittel']} ({b['langsteher']} Langsteher)")
        sch = b["schaetzung_prozent"]
        self.sag("  Letzte Schaetzung            " + (f"{abs(sch)} % daneben" if sch is not None else "noch keine"))
        u = b["ursache"]
        if u.get("art") == "zugaben":
            self.sag(f"  Zugaben haben {eur(u['betrag_cent'])} gekostet.")
        elif u.get("art") == "langsteher":
            self.sag(f"  {u['anzahl']} Langsteher haben {eur(u['betrag_cent'])} Standkosten verursacht.")
        self.sag(f"  Morgen: {b['vorschau']['art']}")

    def ausfuehren(self, c: str, args: list[str]) -> None:
        s = self.spiel
        if c == "hilfe":
            self.sag(HILFE)
        elif c == "lage":
            self.lage()
        elif c == "angebote":
            self.angebote()
        elif c == "bestand":
            self.bestand()
        elif c == "pruefen" and args:
            schluessel = "angebot" if args[0].startswith("a") else "fahrzeug"
            r = self.befehl({"art": "pruefen", schluessel: args[0]})
            if r.get("zurueckgezogen"):
                self.sag("  Vor Ort ist kein Auto: ein Scheinangebot. Gemeldet.")
            elif r["ok"]:
                self.sag("  Befunde: " + (", ".join(r.get("befunde", [])) or "keine"))
                self.hinweise(args[0])
        elif c == "schritt" and len(args) > 1:
            schritt = {"papiere": "papierpruefung", "historie": "historienabgleich", "lack": "lackschichtmessung",
                       "fehler": "fehlerspeicher", "anzeige": "inserat_lesen", "nachfrage": "nachfrage_telefon",
                       "teppich": "innenraum_oeffnen", "unterboden": "unterbodenpruefung"}.get(args[1], args[1])
            r = self.befehl({"art": "pruefschritt", "angebot": args[0], "schritt": schritt})
            if r.get("zurueckgezogen"):
                self.sag("  Vor Ort ist kein Auto: ein Scheinangebot. Gemeldet.")
            elif r["ok"]:
                self.sag(f"  {schritt} fuer {eur(r['kosten_cent'])} · Befunde: " + (", ".join(r["befunde"]) or "keine"))
                self.hinweise(args[0])
        elif c == "bauen" and len(args) > 1:
            self.befehl({"art": "standort_bauen", "grundstueck": args[0], "typ": args[1]}, "Baustelle eingerichtet.")
        elif c == "standortstufe" and len(args) > 1:
            self.befehl({"art": "standort_ausbauen", "standort": args[0], "stufe": args[1]}, "Baustelle eingerichtet.")
        elif c == "standorte":
            a = self.spiel.standortbau_ansicht()
            for g in a["bauland"]:
                for typ, t in g["typen"].items():
                    self.sag(f"  {g['grundstueck']} {typ}: {eur(t['kosten_cent'])}, {t['dauer_tage']} Tage, {t['plaetze']} Plaetze"
                             + ("" if t["erlaubt"] else " (nicht moeglich)"))
            for o in a["standorte"]:
                self.sag(f"  {o['standort']}: {o['belegt']}/{o['stellplaetze']} Plaetze, Nachfrage {o['nachfrage_promille'] / 10:.0f} %, "
                         + ", ".join(f"{k} {v}" for k, v in o["stufen"].items()))
            for x in a["im_bau"]:
                self.sag(f"  Baustelle {x['standort']}: {x['typ'] or x['stufe']}, noch {x['rest_tage']} Tage")
        elif c == "auftraege":
            a = self.spiel.nebenquests_ansicht()
            for art in ("angeboten", "laufend", "erledigt"):
                for e in a[art]:
                    erfuellt = sum(1 for x in e["schritte"] if x["erfuellt"])
                    self.sag(f"  {e['id']}: {e['status']} ({erfuellt}/{len(e['schritte'])} Schritte)")
            if not any(a.values()):
                self.sag("  Keine Auftraege.")
        elif c == "auftrag" and len(args) > 1:
            self.befehl({"art": "nebenquest", "auftrag": args[0], "annehmen": args[1] == "annehmen"}, "Erledigt.")
        elif c == "routine" and len(args) > 1:
            r = self.befehl({"art": "pruefroutine", "angebot": args[0], "routine": args[1]})
            if r["ok"]:
                self.sag("  Befunde: " + (", ".join(r["befunde"]) or "keine"))
                self.hinweise(args[0])
        elif c == "figur" and len(args) >= 2:
            anrede = args[2] if len(args) > 2 else "keine"
            herkunft = args[3] if len(args) > 3 else "werkstatt"
            r = self.befehl({"art": "spielfigur", "vorname": args[0], "nachname": args[1], "anrede": anrede,
                             "aussehen": {"haut": 1, "haar": 1, "kleidung": 0}, "herkunft": herkunft,
                             "startauto": "kleinwagen"})
            if r["ok"]:
                self.sag(f"  Du bist {args[0]} {args[1]} ({herkunft}).")
        elif c == "ausbau":
            a = self.spiel.ausbau_ansicht()
            self.sag(f"  Grundstueck {a['grundstueck_qm']} qm, frei {a['freie_flaeche_qm']} qm · {a['stellplaetze']} Stellplaetze"
                     f" · {a['hebebuehnen']} Hebebuehnen · Kundenstrom +{a['kundenstrom_prozent']}")
            for b in a["baustellen"]:
                self.sag(f"  Baustelle {b['stufe']}: noch {b['rest_tage']} Tage")
            for st, status in a["stufen"].items():
                if status in ("moeglich", "im_bau"):
                    d = S.AUSBAU["stufen"][st]
                    self.sag(f"  {st}: {status} · {d['kosten_eur']} EUR, {d['dauer_tage']} Tage")
        elif c == "bauen" and args:
            r = self.befehl({"art": "ausbauen", "stufe": args[0]})
            if r["ok"]:
                self.sag(f"  Beauftragt fuer {eur(r['kosten_cent'])}, fertig in {r['tage']} Tagen.")
        elif c == "grundstuecke":
            a = self.spiel.immobilien_ansicht()
            self.sag(f"  Grundbesitz {eur(a['grundbesitz_cent'])} · beleihbar {eur(a['beleihung_cent'])}"
                     f" · Abstellplaetze ausserhalb {a['abstellplaetze']}")
            for gid, g in a["grundstuecke"].items():
                self.sag(f"  {gid}: {g['status']} · {g['qm']} qm, Wert {eur(g['wert_cent'])} · kaufen {eur(g['kaufpreis_cent'])}"
                         f" · Pacht {eur(g['pacht_cent'])} im Monat · {g['plaetze']} Plaetze")
        elif c == "grundstueck" and len(args) > 1:
            r = self.befehl({"art": "grundstueck", "grundstueck": args[0], "aktion": args[1]})
            if r["ok"]:
                self.sag("  Erledigt.")
        elif c == "zweige":
            a = self.spiel.zweig_ansicht()
            self.sag(f"  Am Hof {a['am_hof']} Autos · Hofleitung {eur(a['hofleitung_cent'])} je Marktmonat")
            for sid, z in a["standorte"].items():
                extra = f", noch {z['rest_tage']} Tage" if z["status"] == "im_bau" else ""
                self.sag(f"  {sid}: {z['status']}{extra} · {z['belegt']}/{z['stellplaetze']} Plaetze · Nachfrage"
                         f" {z['nachfrage_promille'] / 10:.0f} · bauen {eur(z['kosten_cent'])}, {z['dauer_tage']} Tage")
        elif c == "zweig" and args:
            r = self.befehl({"art": "zweigbetrieb", "standort": _standort(args[0])})
            if r["ok"]:
                self.sag(f"  Beauftragt fuer {eur(r['kosten_cent'])}, eroeffnet in {r['tage']} Tagen.")
        elif c == "umstellen" and len(args) > 1:
            r = self.befehl({"art": "ueberstellen", "fahrzeug": args[0], "standort": _standort(args[1])})
            if r["ok"]:
                self.sag(f"  Umgestellt, Kosten {eur(r['kosten_cent'])}.")
        elif c == "personal":
            a = self.spiel.personal_ansicht()
            self.sag(f"  Loehne im Monat {eur(a['lohn_monat_cent'])} · Verkaeufer +{a['verkaeufer_promille'] / 10:.0f} von 100")
            for m in a["mitarbeiter"]:
                self.sag(f"  {m['id']} {m['name']}: {m['rolle']}, Stufe {m['stufe']}, {m['stimmung']}, {m['vorgaenge']}"
                         f" Vorgaenge ({m['nacharbeit']} Nacharbeit), Gehalt {m['gehalt_eur']} EUR")
            for x in a["bewerber"]:
                self.sag(f"  Bewerbung {x['id']} {x['name']}: {x['rolle']}, {x['erfahrung_jahre']} Jahre, Stufe {x['stufe']},"
                         f" {x['vorgaenge']} Vorgaenge ({x['nacharbeit']} Nacharbeit), moechte {x['wunsch_eur']} EUR")
        elif c == "ausschreiben" and args:
            r = self.befehl({"art": "ausschreiben", "rolle": args[0]})
            if r["ok"]:
                self.sag(f"  Anzeige geschaltet, {len(r['bewerber'])} Bewerbung(en): {', '.join(r['bewerber'])}.")
        elif c == "einstellen" and args:
            r = self.befehl({"art": "einstellen", "bewerber": args[0]})
            if r["ok"]:
                self.sag(f"  Eingestellt als {r['mitarbeiter']}.")
        elif c == "gehalt" and len(args) > 1:
            if self.befehl({"art": "gehalt_aendern", "mitarbeiter": args[0], "gehalt_eur": int(args[1])})["ok"]:
                self.sag("  Gehalt geaendert.")
        elif c == "kuendigen" and args:
            r = self.befehl({"art": "kuendigen", "mitarbeiter": args[0]})
            if r["ok"]:
                self.sag(f"  Gekuendigt, letzter Markttag {r['letzter_markttag']}.")
        elif c == "hausaufbereitung" and len(args) > 1:
            r = self.befehl({"art": "aufbereiten", "fahrzeug": args[0], "umfang": args[1], "im_haus": True})
            if r["ok"]:
                self.sag(f"  Aufbereitung im Haus fuer {eur(r['kosten_cent'])} Material, {r['markttage']} Markttage.")
        elif c == "verkauf":
            a = self.spiel.verkaufsplus_ansicht()
            self.sag(f"  Bankpartner: {'ja' if a['bank'] else 'nein'} ({a['verkaeufe']} von {a['mindest_verkaeufe']} Verkaeufen)"
                     f" · zusaetzlich verdient {eur(a['erloes_cent'])}")
            for produkt, d in a["produkte"].items():
                self.sag(f"  {produkt}: {'an' if d['an'] else 'aus'} · {d['erloes_eur'][0]} bis {d['erloes_eur'][1]} EUR,"
                         f" Aufwand {d['aufwand_promille'] / 10:.0f} von 100, Quote {d['quote_promille'] / 10:.0f} von 100")
        elif c == "bank":
            if self.befehl({"art": "bankpartner"})["ok"]:
                self.sag("  Die Regionalbank ist jetzt dein Finanzierungspartner.")
        elif c == "zusatz" and len(args) > 1:
            if self.befehl({"art": "zusatzprodukt", "produkt": args[0], "an": args[1] == "an"})["ok"]:
                self.sag("  Verkaufsangebot geaendert.")
        elif c == "inserat" and len(args) > 1:
            kanaele = ["hof"] + [k for k in args[1].split(",") if k and k != "hof"] if len(args) > 2 else ["hof"]
            fotos = args[2] if len(args) > 2 else args[1]
            r = self.befehl({"art": "inserat_gestalten", "fahrzeug": args[0], "kanaele": kanaele, "fotos": fotos,
                             "beschreibung": "beschreibung" in args})
            if r["ok"]:
                self.sag(f"  Inserat steht, Sichtbarkeit {r['sichtbarkeit_promille'] / 10:.0f} von 100.")
        elif c == "werbung" and args:
            if self.befehl({"art": "werbung", "stufe": int(args[0])})["ok"]:
                self.sag(f"  Werbestufe {args[0]}.")
        elif c == "einkauf":
            a = self.spiel.einkauf_ansicht()
            self.sag(f"  Auftrag: {a['auftrag'] or 'keiner'} · Einkaeufer: {a['einkaeufer']}")
            for x in a["pakete"]:
                self.sag(f"  Paket {x['id']}: {len(x['autos'])} Autos fuer {eur(x['preis_cent'])} (einzeln {eur(x['summe_cent'])},"
                         f" Marktwert {eur(x['marktwert_cent'])})")
        elif c == "einkaufsauftrag" and args:
            if args[0] == "aus":
                b = {"art": "einkaufsauftrag", "aus": True}
            else:
                b = {"art": "einkaufsauftrag", "max_preis_eur": int(args[0]), "max_km": int(args[1]) if len(args) > 1 else 150000,
                     "segmente": [x for x in args[2].split(",") if x] if len(args) > 2 else []}
            if self.befehl(b)["ok"]:
                self.sag("  Auftrag gilt.")
        elif c == "paket" and args:
            r = self.befehl({"art": "paket_kaufen", "paket": args[0]})
            if r["ok"]:
                self.sag(f"  Paket gekauft: {', '.join(r['fahrzeuge'])}.")
        elif c == "kundenwerkstatt":
            a = self.spiel.kundenwerkstatt_ansicht()
            self.sag(f"  Bisher {eur(a['erloes_cent'])}, {a['erledigt']} erledigt, {a['verspaetet']} zu spaet")
            for x in a["anfragen"]:
                self.sag(f"  Anfrage {x['id']}: {x['arbeit']}, {x['markttage']} Markttage, bringt {eur(x['erloes_cent'])}")
            for w in a["laufend"]:
                self.sag(f"  In Arbeit {w['id']}: {w['arbeit']}, noch {w['rest_markttage']}, faellig Markttag {w['frist_markttag']}")
        elif c in ("annehmen", "ablehnen") and args:
            if self.befehl({"art": "kundenauftrag", "auftrag": args[0], "annehmen": c == "annehmen"})["ok"]:
                self.sag("  Erledigt.")
        elif c == "rang":
            a = self.spiel.rang_ansicht()
            self.sag(f"  Rang: {a['rang']} · naechster: {a['naechster'] or '-'}")
            for n in a["nachweise"]:
                self.sag(f"  {'[x]' if n['erfuellt'] else '[ ]'} {n['id']}: {n['ist']} von {n['soll']}")
        elif c == "marken":
            a = self.spiel.marke_ansicht()
            self.sag(f"  Vertrag: {a['vertrag'] or 'keiner'} · Quartal {a['quartal_verkauft']} von {a['quartalsziel']}"
                     f" · Abmahnungen {a['abmahnungen']} · Bonus {eur(a['bonus_cent'])}")
            for m, d in a["marken"].items():
                self.sag(f"  {m}: {d['verkauft']} verkauft · {d['status']}")
            for x in a["kontingent"]:
                self.sag(f"  Neuwagen {x['id']}: {x['segment']}, Haendlerpreis {eur(x['preis_cent'])}")
        elif c == "markenvertrag" and args:
            if self.befehl({"art": "markenvertrag", "marke": args[0], "kuendigen": "kuendigen" in args})["ok"]:
                self.sag("  Erledigt.")
        elif c == "neuwagen" and args:
            r = self.befehl({"art": "neuwagen_kaufen", "auto": args[0]})
            if r["ok"]:
                self.sag(f"  Neuwagen auf dem Hof: {r['fahrzeug']}.")
        elif c == "kalender":
            a = self.spiel.marktkalender()
            self.sag("  Monate: " + " ".join(str(m) for m in a["monate"]))
            for seg, d in a["segmente"].items():
                self.sag(f"  {seg}: heute {d['index_promille'] / 10:.0f} · " + " ".join(f"{w // 10}" for w in d["saison_promille"]))
            for u in a["ursachen"]:
                self.sag(f"  Lage: {u['id']} bis Tag {u['bis_tag']}")
            self.sag(f"  Winterlager {len(a['lager'])} von {a['lagerplaetze']}")
        elif c in ("einlagern", "auslagern") and args:
            if self.befehl({"art": c, "fahrzeug": args[0]})["ok"]:
                self.sag("  Erledigt.")
        elif c == "konkurrenz":
            a = self.spiel.rivalen_ansicht()
            for r in a["rivalen"]:
                aktion = f", Preisaktion bis Tag {r['aktion_bis_tag']}" if r["aktion_bis_tag"] else ""
                self.sag(f"  {r['name']}: {', '.join(r['segmente'])} · weggekauft {r['weggekauft']}{aktion}")
            for x in a["angebote"]:
                self.sag(f"  Angebot {x['id']}: {x['rivale']} kauft {x['fahrzeug']} fuer {eur(x['preis_cent'])}")
        elif c == "rivalenangebot" and len(args) > 1:
            if self.befehl({"art": "rivalenangebot", "angebot": args[0], "annehmen": args[1] == "ja"})["ok"]:
                self.sag("  Erledigt.")
        elif c == "kennzeichen":
            r = self.befehl({"art": "haendlerkennzeichen"})
            if r["ok"]:
                self.sag(f"  Rotes Kennzeichen fuer {eur(r['kosten_cent'])}, gueltig bis Tag "
                         f"{r['gueltig_bis_markttag'] // self.spiel.faktor + 1}.")
        elif c == "schrott" and args:
            r = self.befehl({"art": "verschrotten", "fahrzeug": args[0]})
            if r["ok"]:
                self.sag(f"  Verschrottet fuer {eur(r['erloes_cent'])}; der Verwertungsnachweis liegt im Ordner.")
        elif c == "diagnose":
            d = self.spiel.diagnose_ansicht()
            quote = "noch keine" if d["hinweisquote"] is None else f"{d['hinweisquote']} Prozent"
            self.sag(f"  Diagnosestufe {d['stufe']} (Bonus {d['bonus']} Punkte) · Hinweisquote {quote} · "
                     f"{d['kaeufe']} Kaeufe, Serie ohne uebersehenen Betrug {d['serie']} · "
                     f"{d['besichtigungen']} Besichtigungen · Routinen: " + (", ".join(d["routinen"]) or "noch keine"))
        elif c == "probefahrt" and args:
            r = self.befehl({"art": "probefahrt", "angebot": args[0]})
            if r["ok"]:
                offen = [b for b in S.PROBEFAHRT_TREFFER if b not in r["geprueft"]]
                self.sag("  Geprueft: " + ", ".join(r["geprueft"]) + " · Befunde: " + (", ".join(r["befunde"]) or "keine")
                         + (" · nicht dazu gekommen: " + ", ".join(offen) if offen else ""))
        elif c == "auftrag" and len(args) > 1:
            stufe = {"technik": "technikpruefung"}.get(args[1], args[1])
            r = self.befehl({"art": "pruefauftrag", "angebot": args[0], "stufe": stufe})
            if r["ok"]:
                self.sag(f"  Auftrag erteilt fuer {eur(r['kosten_cent'])}; der Verkaeufer haelt das Auto bis zum Ergebnis.")
        elif c == "hu" and args:
            r = self.befehl({"art": "hu_vorfuehren", "fahrzeug": args[0]})
            if r["ok"]:
                self.sag("  HU bestanden." if r["bestanden"] else "  Durchgefallen: " + ", ".join(r["maengel"])
                         + ". Nachpruefung innerhalb eines Monats fuer 20 EUR.")
        elif c == "aufbereiten" and len(args) > 1:
            r = self.befehl({"art": "aufbereiten", "fahrzeug": args[0], "umfang": args[1]})
            if r["ok"]:
                self.sag(f"  Aufbereitung fuer {eur(r['kosten_cent'])}, {r['markttage']} Markttage.")
        elif c == "fremd" and len(args) > 2:
            ort = {"kessel": "werkstatt_kessel", "jandt": "reifenhaus_jandt", "brauch": "lackiererei_brauch"}.get(args[1], args[1])
            r = self.befehl({"art": "fremdreparatur", "fahrzeug": args[0], "werkstatt": ort, "bauteil": args[2]})
            if r["ok"]:
                self.sag(f"  Auftrag fuer {eur(r['kosten_cent'])}" + (", gleich fertig." if r["markttage"] == 0
                                                                       else f", {r['markttage']} Markttage."))
        elif c == "kredit" and args:
            r = self.befehl({"art": "kredit_aufnehmen", "betrag_cent": int(float(args[0]) * 100)})
            if r["ok"]:
                self.sag("  Gewaehrt." if r["gewaehrt"] else f"  Abgelehnt: Rahmen {eur(s.kreditlinie_cent())}.")
        elif c == "tilgen" and args:
            r = self.befehl({"art": "kredit_tilgen", "betrag_cent": int(float(args[0]) * 100)})
            if r["ok"]:
                self.sag(f"  Restschuld {eur(r['schuld_cent'])}.")
        elif c == "gebraucht" and len(args) > 1:
            r = self.befehl({"art": "gebrauchtteil", "fahrzeug": args[0], "bauteil": args[1]})
            if r["ok"]:
                self.sag(f"  Teil gekauft, Einbau {eur(r['kosten_cent'])} gesamt, {r['markttage']} Markttage.")
        elif c == "export" and args:
            r = self.befehl({"art": "an_grosshandel", "fahrzeug": args[0]})
            if r["ok"]:
                self.sag(f"  Abgegeben fuer {eur(r['erloes_cent'])}.")
        elif c == "markt" and args:
            ort = {"nordkranz": "nordkranz_filiale_walbek", "lenkeit": "autohaus_lenkeit"}.get(args[0], args[0])
            r = self.befehl({"art": "markt_beobachten", "ort": ort})
            if r["ok"]:
                self.sag("  Referenzauto: 6 Jahre, 84.000 km, ordentlicher Zustand")
                for x in r["bericht"]:
                    gruende = (" · " + ", ".join(x["ursachen"])) if x["ursachen"] else ""
                    self.sag(f"  {x['segment']}: {eur(x['preis_cent'])} · Marktindex {x['index_hundertstel']} %{gruende}")
        elif c == "kaufen" and args:
            a = s._suche(s.angebote, args[0])
            preis = int(float(args[1]) * 100) if len(args) > 1 else (a["forderung_cent"] if a else 0)
            r = self.befehl({"art": "kaufen", "angebot": args[0], "preis_cent": preis})
            if r["ok"] and r.get("gekauft", True):
                self.sag(f"  Gekauft fuer {eur(preis)}.")
        elif c == "reparieren" and len(args) > 1:
            self.befehl({"art": "reparieren", "fahrzeug": args[0], "bauteil": args[1]}, "Werkstattauftrag erstellt.")
        elif c == "inserieren" and args:
            p = s._suche(s.bestand, args[0])
            if len(args) > 1:
                preis = int(float(args[1]) * 100)
            elif p:
                preis = S.cent(P.marktwert(s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=s.modell,
                                           kanon=s.kanon)["inseratsniveau_eur"])
            else:
                preis = 0
            self.befehl({"art": "inserieren", "fahrzeug": args[0], "preis_cent": preis}, f"Inseriert fuer {eur(preis)}.")
        elif c == "papiere" and args:
            self.befehl({"art": "papiere_pruefen", "fahrzeug": args[0]}, "Papiere gelesen.")
        elif c == "gutachten" and args:
            self.befehl({"art": "gutachten", "fahrzeug": args[0]}, "Gutachten beauftragt.")
        elif c == "reklamation" and len(args) > 1:
            loesung = "nacherfuellung" if args[1].startswith("nach") else "ablehnen"
            self.befehl({"art": "reklamation_bearbeiten", "reklamation": args[0], "loesung": loesung}, "Erledigt.")
        elif c == "szene":
            self.szenen()
        elif c == "kunde" and args:
            self.gespraech(args[0])
        elif c == "auktion":
            self.auktion()
        elif c == "bieten" and len(args) > 1:
            r = self.befehl({"art": "auktion_bieten", "los": args[0], "limit_cent": int(float(args[1]) * 100)})
            if r["ok"]:
                self.sag("  Zuschlag!" if r["gewonnen"] else "  Ueberboten.")
        elif c == "pruefung":
            self.befehl({"art": "zertifizierung", "zertifikat": "geprueftes_haus"}, "Antrag gestellt, die Pruefer kommen.")
        elif c == "tag":
            for _ in range(int(args[0]) if args else 1):
                ende = s.spieltag
                ziel = (s.markttag // s.faktor + 1) * s.faktor
                while s.markttag < ziel:
                    s.schritt()
            self.abend(s.abendbericht(ende))
            self.lage()
        else:
            self.sag("  ? (hilfe)")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--seed", default=f"text-{int(time.time())}")
    ap.add_argument("--sprache", default="de", choices=["de", "en"])
    ap.add_argument("--aufzeichnung", help="Befehle als JSON-Zeilen mitschreiben")
    ap.add_argument("--ausfuehrlich", action="store_true", help="Szenen mit Regie und Ortsbeschreibung")
    a = ap.parse_args(argv)
    datei = open(a.aufzeichnung, "w", encoding="utf-8") if a.aufzeichnung else None
    try:
        Textspiel(a.seed, a.sprache, aufzeichnung=datei, ausfuehrlich=a.ausfuehrlich).spiele()
    finally:
        if datei:
            datei.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
