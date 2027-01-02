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
import re
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kern_ref as K  # noqa: E402
import ausbau_daten as AD  # noqa: E402
import preissim as P  # noqa: E402
import verhandlungssim as V  # noqa: E402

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
    # V8 zweite Ebene: Betriebskosten und Inhaberentnahme je Markttag (preismodell.fixkosten). Aus, damit die
    # Replays der reinen Handelskette gueltig bleiben; das Spiel und der Story-Bot schalten sie ein.
    "fixkosten": False,
    # Wettbewerb (preismodell.wettbewerb, wie preissim.Betrieb._schon_weg): je weiter eine Forderung unter der
    # Einkaufsgrenze liegt, desto eher war ein anderer Haendler schneller. Aus fuer die alten Replays.
    "wettbewerb": False,
    # Stellplaetze des Hofs (preismodell.fortschritt_referenz, Hinterhof 7). None = ohne Grenze (alte Replays).
    "stellplaetze": None,
    # Zahlungsunfaehigkeit (preismodell.finanzierung.zahlungsunfaehig_wenn_liquiditaet_unter = 0): faellt die Kasse
    # am Tageswechsel darunter, ist der Betrieb pleite. Aus fuer die alten Replays.
    "zahlungsunfaehigkeit": False,
    "haendlerrang": "hinterhof",
    # "automatisch": der Kunde zahlt Inseratspreis minus K1-Nachlass (bisheriges Verhalten).
    # "spieler": der Kunde wartet, der Spieler fuehrt das Verkaufsgespraech (K2) selbst.
    "verkaufsgespraech": "automatisch",
    "kunde_wartet_markttage": 14,
    "auktion_lose": 4,
    "auktion_transport_cent": 15_000,
    "auktion_schritt_cent": 10_000,
    # Pruefung "Geprueftes Haus" (betrieb.json zertifikate_zugang: 2.400 EUR, 14 Tage; Schaetzung K10).
    # Die Ausbau-Voraussetzung (Schauraum, Historienarchiv) wartet auf den Ausbau im Kern (M3).
    "zertifizierung_kosten_cent": 240_000,
    "zertifizierung_dauer_spieltage": 14,
    "zertifizierung_max_standtage": 84,
    # Pruefstufen getrennt (K9 pruefschritte, Inhaberwunsch 2026-11-30 "Probefahrt als Pruefstufe"): die
    # Sichtpruefung deckt nur ihre Baugruppen auf, Motor, Getriebe, Fahrwerk und Elektrik erst die Probefahrt.
    # Aus fuer die alten Replays (dort deckt die Sichtpruefung alle neun auf).
    "pruefstufen_getrennt": False,
    "probefahrt_minuten": 30,
    # Tagesuhr (Inhaberwunsch 2026-11-30 "Wegzeit als Kostenfaktor"; K6 Zeitmodell): der Arbeitstag geht von 7 bis
    # 19 Uhr. Besichtigen kostet beim ersten Mal die Wegzeit (K9 einkaufsquellen.zeitaufwand_minuten), jede Handlung
    # ausser Haus ihre Minuten; nach Feierabend geht nichts mehr bis zum naechsten Tag. Aus fuer alle aelteren Replays.
    "tagesuhr": False,
    # Sonntag als Ruhetag (Kanon welt.kalender.ruhetag, K6: kurzer Tag ohne Kundenverkehr): keine neuen Angebote,
    # keine Kunden, Orte geschlossen; die Nachfrage der Woche verteilt sich auf die sechs offenen Tage (x 7/6).
    "ruhetag": False,
    # Diagnose-Meisterschaft (K9 meisterschaft, AP17) steht bewusst nicht hier, sondern nur im SPIELMODUS: so bleiben
    # die Schnappschuesse aelterer Replays byte-gleich (Abfrage mit konfig.get("diagnose", False)).
}

TAGESUHR = {"beginn": 7 * 60, "feierabend": 19 * 60,
            "minuten": {"pruefen": 20, "probefahrt": 30, "pruefauftrag": 30, "kaufen": 20, "hu_vorfuehren": 60,
                        "aufbereiten": 15, "fremdreparatur": 15, "gebrauchtteil": 30, "an_grosshandel": 20,
                        "markt_beobachten": 20, "kredit_aufnehmen": 30, "kredit_tilgen": 10, "auktion_betreten": 120,
                        "zertifizierung": 30, "haendlerkennzeichen": 45, "verschrotten": 30, "ausbauen": 20,
                        "zweigbetrieb": 20, "ueberstellen": 60,
                        "ausschreiben": 20, "einstellen": 30, "kuendigen": 15, "gehalt_aendern": 15,
                        "bankpartner": 45, "einkaufsauftrag": 10, "paket_kaufen": 30,
                        "kundenauftrag": 10, "markenvertrag": 60, "neuwagen_kaufen": 20,
                        "einlagern": 30, "auslagern": 30, "rivalenangebot": 15}}
# Handlungen an einem Angebot: beim ersten Mal kommt die Wegzeit dazu (hinfahren, Termin, zurueck).
MIT_WEG = ("pruefen", "probefahrt", "pruefauftrag", "kaufen", "pruefschritt", "pruefroutine")

# K9 pruefschritte.deckt_auf, beschraenkt auf die neun Baugruppen (Test gegen inspektion.json).
SICHT_DECKT = ["karosserie", "lack", "reifen", "bremsen", "innenraum"]
# Probefahrt-Stufe = Kaltstart (motor, elektrik; 65 Prozent) und Probefahrt (getriebe, fahrwerk, bremsen, motor; 75).
PROBEFAHRT_TREFFER = {"motor": 75, "getriebe": 75, "fahrwerk": 75, "bremsen": 75, "elektrik": 65}
# Quellen ohne Probefahrt (K9 einkaufsquellen.besichtigung): Auktionen, Insolvenzposten, Import.
OHNE_PROBEFAHRT = ["haendlerauktion", "onlineauktion", "insolvenzposten", "import"]
# Pruefauftraege am Angebot (Inhaberwunsch 2026-11-30 "weitere Pruefstufen"): Baugruppen mit Trefferwahrscheinlichkeit
# aus K9 pruefschritte (je Stufe der hoechste Wert der zugehoerigen Schritte, beschraenkt auf die neun Baugruppen;
# Test gegen inspektion.json), Dauer der Arbeit in Minuten fuer das Ereignis. Kosten und Wartezeit: K1 pruefstufen.
PRUEFAUFTRAG = {
    "technikpruefung": {"treffer": {"motor": 85, "getriebe": 85, "karosserie": 85, "fahrwerk": 85, "bremsen": 85},
                        "minuten": 60},
    "vollcheck": {"treffer": {bt: 92 for bt in ("motor", "getriebe", "karosserie", "fahrwerk", "bremsen", "reifen",
                                                 "elektrik", "innenraum", "lack")}, "minuten": 150},
    "gutachten": {"treffer": {bt: 97 for bt in ("motor", "getriebe", "karosserie", "fahrwerk", "bremsen", "reifen",
                                                 "elektrik", "innenraum", "lack")}, "minuten": 180},
}
PRUEFSTUFEN_FOLGE = ["sichtpruefung", "probefahrt", "technikpruefung", "vollcheck", "gutachten"]
# Ohne Zugriff auf das Auto keine Werkstatt und kein Gutachter (K9 einkaufsquellen: nur Fotos).
OHNE_WERKSTATT = ["onlineauktion", "import"]
VOLLCHECK_PRUEFPUNKTE = 80  # R2 Abschnitt 8: TUEV NORD Gebrauchtwagencheck mit 80 Pruefpunkten
# Diagnose-Meisterschaft (K9 meisterschaft.stufen, AP17): Bonus in Prozentpunkten je Stufe 1 bis 5. Aufstieg nur ueber
# eine Quote oder Serie, nie ueber Menge allein (K9 kein_grind): (Stufe, mindestens Kaeufe, Hinweisquote in Prozent
# ueber die letzten 20 Kaeufe). Stufe 5: Stufe 4 und zehn Kaeufe in Folge ohne uebersehenen Betrug. Vorschlag (Claude).
DIAGNOSEBONUS = (0, 6, 12, 18, 24)
DIAGNOSE_STUFEN = ((2, 5, 50), (3, 10, 70), (4, 20, 80))
DIAGNOSE_SERIE_STUFE5 = 10
DIAGNOSE_FENSTER = 20
# K9 betrugsmuster.hinweise (Reihenfolge wie in inspektion.json; Test dagegen): (Pruefschritt, Erkennbarkeit, Art).
# Dazu je ein Eintrag fuer den Historienabgleich (K9 gegenprobe: Datenbank mit HU-Staenden und Schadenmeldungen,
# Trefferwahrscheinlichkeit des Schritts 70). Ein Muster ist nachgewiesen mit einem messbaren Hinweis, beim Unfall
# auch mit zwei Hinweisen; zwei Hinweise auf den Tacho sind ein Verdacht (Kanon tachomanipulation_vermutet).
BETRUGSHINWEISE = {
    "tachomanipulation": [("papierpruefung", 75, "papier"), ("sichtpruefung", 65, "sichtbar"),
                          ("papierpruefung", 60, "papier"), ("fehlerspeicher", 80, "messbar"),
                          ("sichtpruefung", 45, "sichtbar"), ("historienabgleich", 70, "messbar")],
    "unfall_verschwiegen": [("sichtpruefung", 60, "sichtbar"), ("lackschichtmessung", 90, "messbar"),
                            ("unterbodenpruefung", 80, "sichtbar"), ("papierpruefung", 55, "papier"),
                            ("historienabgleich", 70, "messbar")],
}
# K9 betrugsmuster unfall_verschwiegen.haeufigkeit_prozent je Quelle (Anteil aller Angebote). Verschwiegen werden kann
# nur ein echter Unfall ab "leicht" (K1-Erzeugung: 26 Prozent der Fahrzeuge); daher die Schwelle Rate / 26.
UNFALL_VERSCHWIEGEN_PROZENT = {"privatinserat": 10, "zeitungsanzeige": 11, "haendlerauktion": 6, "onlineauktion": 8,
                               "inzahlungnahme": 9, "insolvenzposten": 7, "behoerdenverkauf": 3, "leasingrueckgabe": 4,
                               "haendlerkollege": 5, "import": 14, "nachlass": 5, "bekanntenkreis": 3}
UNFALL_ANTEIL_PROZENT = 26
# Zulassungsstelle und Schrottplatz (AP18, Kanon-Vorschlag w3_orte_zulassung_schrott). Rotes Haendlerkennzeichen (06er):
# Gebuehr 60 EUR plus Haftpflicht 540 EUR, gilt zwolf Marktmonate; solange es gilt, kosten Probefahrten ohne HU und die
# Selbstabholung von der Auktion kein Kurzzeitkennzeichen (K1 nebenkosten 90 EUR). Schrottplatz: zahlt den Schrottwert
# aus K1 bodenwert (marktwert.schrottwert_eur) und stellt den Verwertungsnachweis aus. Zahlen Vorschlag (Claude).
# Spielfigur (AP20, Inhaberwunsch V20): Herkunft mit kleiner Wirkung, Startauto als Privatwagen fuer die Welt.
# werkstatt: Diagnose beginnt auf Stufe 2 (K9 Bonus 6); verkauf: Ruf bei Kaeufern +5; kaufmann: 3.000 EUR Erspartes.
# Vorschlag (Claude), absichtlich klein: die Herkunft gibt einen Startvorteil, keinen Weg am Koennen vorbei.
HERKUENFTE = {"werkstatt": {"diagnose_stufe": 2}, "verkauf": {"ruf_kaeufer": 5},
              "kaufmann": {"erspartes_cent": 300_000}}
STARTAUTOS = ("kleinwagen", "mittelklasse", "transporter")
ANREDEN = ("frau", "herr", "keine")
# Aussehen der Spielfigur (nur Darstellung): die ersten drei immer, die weiteren seit AP175 und nur, wenn angegeben.
AUSSEHEN_PFLICHT = {"haut": (0, 9), "haar": (0, 9), "kleidung": (0, 9)}
AUSSEHEN_MEHR = {"figur": (0, 63), "hose": (0, 9), "schuhe": (0, 9), "groesse": (150, 205), "statur": (0, 2)}


def aussehen_pruefen(a) -> dict | None:
    """Gepruefte Kopie des Aussehens, None bei einem unbekannten Wert."""
    if not isinstance(a, dict) or any(k not in a for k in AUSSEHEN_PFLICHT):
        return None
    aus = {}
    for k, (lo, hi) in {**AUSSEHEN_PFLICHT, **AUSSEHEN_MEHR}.items():
        if k not in a:
            continue
        if not isinstance(a[k], int) or not lo <= a[k] <= hi:
            return None
        aus[k] = a[k]
    return aus
# Bau-Engine (AP26, K10 ausbaustufen): hoechstens zwei Baustellen zugleich; Flaechen in Zehntel-Quadratmetern.
BAUSTELLEN_MAX = 2
AUSBAU = AD.lade()
# Immobilien-Engine (AP28, Inhaberwunsch V23; Zahlen Vorschlag Claude nach Recherche): Gewerbegrundstuecke aus
# weltkarte.json grundstuecke (Test auf Gleichheit). Kauf: Preis plus 6,5 Prozent Nebenkosten (Grunderwerbsteuer 5,
# Notar und Grundbuch 1,5); Verkauf: minus 3,6 Prozent Makler. Pacht 5 Prozent des Werts im Jahr, Verpachtung 4,5.
# Grundsteuer 0,3 Prozent im Marktjahr; Wert je Marktjahr plus 2,5 Prozent, gestreut von minus 0,5 bis plus 6,5.
# Beleihung: 60 Prozent des Beleihungswerts (80 Prozent des Verkehrswerts) zusaetzlich zur Kreditlinie.
# Der Hof Dornegg (Walbek, 95 EUR je qm) ist eigen und unverkaeuflich, zaehlt aber fuer Grundsteuer und Beleihung.
GRUNDSTUECKE = {
    "lagerplatz_walbek": {"qm": 650, "eur_qm": 95, "nutzung": "abstellflaeche", "plaetze": 20, "gebaeude_eur": 0},
    "freiflaeche_bockwiesen": {"qm": 1800, "eur_qm": 55, "nutzung": "abstellflaeche", "plaetze": 50, "gebaeude_eur": 0},
    "bauluecke_grauthal": {"qm": 780, "eur_qm": 210, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0},
    "halle_lindhafen": {"qm": 1200, "eur_qm": 140, "nutzung": "halle", "plaetze": 24, "gebaeude_eur": 60000},
}
HOF_EUR_QM = 95
# Immobilienmarkt (AP50, Vorschlag Claude): sechs weitere Grundstuecke aus weltkarte.json (markt true, Test auf
# Gleichheit), nur mit dem Schalter immobilienmarkt und jedes erst ab seinem Spieltag zu haben.
GRUNDSTUECKE_MARKT = {
    "tankstelle_seegrund": {"qm": 1020, "eur_qm": 110, "nutzung": "halle", "plaetze": 18, "gebaeude_eur": 35000,
        "ab_spieltag": 1},
    "autohaus_weidner_oberdorne": {"qm": 1584, "eur_qm": 65, "nutzung": "halle", "plaetze": 32, "gebaeude_eur": 90000,
        "ab_spieltag": 60},
    "gewerbeflaeche_drahtzieherweg": {"qm": 1440, "eur_qm": 85, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0,
        "ab_spieltag": 120},
    "schotterplatz_lindhafen": {"qm": 900, "eur_qm": 80, "nutzung": "abstellflaeche", "plaetze": 30, "gebaeude_eur": 0,
        "ab_spieltag": 1},
    "seeblick_seeweg": {"qm": 840, "eur_qm": 240, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0,
        "ab_spieltag": 30},
    "eckgrundstueck_muehlentor": {"qm": 840, "eur_qm": 230, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0,
        "ab_spieltag": 200},
}
# Region je Grundstueck (weltkarte.json grundstuecke.orte, Test auf Gleichheit): Nachfrage eines eigenen Autohauses (AP48)
GRUNDSTUECK_REGION = {"lagerplatz_walbek": "walbek", "freiflaeche_bockwiesen": "oberdorne",
                      "bauluecke_grauthal": "grauthal_mitte", "halle_lindhafen": "lindhafen",
                      "tankstelle_seegrund": "seegrund",
                      "autohaus_weidner_oberdorne": "oberdorne",
                      "gewerbeflaeche_drahtzieherweg": "walbek",
                      "schotterplatz_lindhafen": "lindhafen",
                      "seeblick_seeweg": "seegrund",
                      "eckgrundstueck_muehlentor": "grauthal_mitte"}
IMMO = {"kauf_nebenkosten_promille": 65, "verkauf_promille": 36, "pacht_promille_jahr": 50,
        "verpachtung_promille_jahr": 45, "grundsteuer_promille_jahr": 3, "beleihung_promille": 480,
        "wert_promille_jahr": 25, "streuung_promille": [-30, 40]}
ZULASSUNG_ORT = "zulassungsstelle"
HAENDLERKENNZEICHEN = {"gebuehr_eur": 60, "versicherung_eur": 540, "marktmonate": 12}
SCHROTT_ORT = "schrottplatz_immen"
# Zweigbetriebe (AP29, K10 standorte, Inhaberwunsch V24; Vorschlag Claude): ein weiterer Hof wird gebaut (Kosten,
# Bauzeit in Spieltagen, Voraussetzung aus K10) und unter Hofleitung gefuehrt. Leitplanke: kostendeckend, nie
# gewinnbringend: der Zweigbetrieb verkauft nur Autos, die der Spieler selbst kauft und hinstellt; er kostet je
# Marktmonat das Gehalt der Hofleitung (K10 Vollkosten 4.148 EUR, Test gegen betrieb.json). Eigene Stellplaetze;
# Verkaufschance mal Nachfrage des Standorts, bei Schwerpunkt-Segment mal 1,1; Standkosten nach Stellplatzkosten
# des Standorts im Verhaeltnis zum Hof. Ueberstellen: selbst gefahren kostenlos, sonst Ueberfuehrung 90 EUR (mit
# rotem Kennzeichen kostenlos) und eine Stunde. Repariert und aufbereitet wird nur am Hof.
STANDORTE = AUSBAU["standorte"]
HOF_STELLPLATZKOSTEN_ZEHNTEL = AUSBAU["hof_stellplatzkosten_zehntel"]
BF = AUSBAU["betriebsfuehrung"]  # daten/betriebsfuehrung.json (AP29 bis AP34)
HOFLEITUNG_EUR_MONAT = BF["zweigbetrieb"]["hofleitung_eur_monat"]
UEBERFUEHRUNG_EUR = BF["zweigbetrieb"]["ueberfuehrung_eur"]
SCHWERPUNKT_PROMILLE = BF["zweigbetrieb"]["schwerpunkt_promille"]
# Mitarbeiter (AP30, K10 mitarbeiter, Inhaberwunsch V25; Vorschlag Claude): Stelle im Anzeiger ausschreiben (120 EUR),
# 1 bis 3 Bewerber mit lesbarem Lebenslauf (Vorgaenge, Nacharbeiten, Vielfalt; keine verborgenen Werte), einstellen ab
# Gehaltswunsch. Lohn je Marktmonat: Fixum anteilig nach Markttagen plus 22 Prozent Arbeitgeberaufschlag (K1), der
# Verkaeufer zusaetzlich 10 Prozent vom Rohertrag, mindestens 100 EUR je Verkauf (K1). Lernen nur aus eigener Arbeit
# (K10 lernkurve mit Guetetor), Stimmung je Marktmonat aus Gehalt im Band, Sozialraum und angeordnetem Pfusch;
# kuendigungsbereit ueber einen Marktmonat -> Kuendigung mit 28 Markttagen Frist. Wirkung: jeder Mechaniker arbeitet
# einen Werkstattauftrag (bis zur Zahl der Hebebuehnen, der Inhaber arbeitet einen), Fehler nach K10 fehlerarten; der
# Werkstattmeister faengt Nacharbeit vor dem Kunden ab; Verkaeufer heben die Verkaufschance am Hof um 25 Prozent
# (zusammen hoechstens 50, K1); Aufbereiter bereiten im Haus auf (nur Material, 30 Prozent des Fremdpreises); die
# Hofleitung uebernimmt jeden Zweigbetrieb. In der Einarbeitung (14 Markttage) halbe Leistung, doppelte Fehler.
# Verkaufsprodukte (AP31, Inhaberwunsch V26; Vorschlag Claude nach K1): Bankpartner der Regionalbank ab fuenf Verkaeufen
# (die Bank will Umsatz sehen). Dann finanziert jeder vierte Kaeufer ueber die Bank (K1 finanzierung.vermittlungsquote),
# junge Autos bis vier Jahre zu 40 Prozent als Leasing; Provision einmalig 200 bis 600 EUR (K1). Weil mehr Kunden
# sich das Auto leisten koennen, steigt die Verkaufschance um 8 Prozent. Zusatzprodukte, die der Spieler anbietet:
# Garantie (K1 gewaehrleistung.garantieprodukt: 150 bis 600 EUR, 60 Prozent eigener Aufwand, 35 Prozent nehmen sie),
# Zulassungsservice (K1 nebenkosten.zulassung_dienstleistung_eur 110 EUR, 30 Prozent Aufwand, 60 Prozent nehmen ihn),
# Winterraeder von Oktober bis Februar (480 bis 900 EUR, 70 Prozent Aufwand, 20 Prozent). Ertrag immer nur mit Verkauf.
_VP = BF["verkaufsprodukte"]
BANK = dict(_VP["bank"], laufzeiten=tuple(_VP["bank"]["laufzeiten"]))
ZUSATZ = {k: dict(v, erloes_eur=tuple(v["erloes_eur"]), monate=tuple(v["monate"])) for k, v in _VP["zusatz"].items()}
PRODUKTE = tuple(_VP["produkte"])
# Inserate und Werbung (AP32, V26; Vorschlag Claude nach K1 verkaufswahrscheinlichkeit.sichtbarkeit): neu gekaufte Autos
# stehen erst nur auf dem Hof, ohne Fotos und Beschreibung (Sichtbarkeit rund 0,16 gegen 1,0 beim Referenzinserat).
# Das Inserat gestaltet der Spieler: Kanaele Hof, Onlineboerse (22 EUR je Marktmonat, K1), Anzeigenblatt (12 EUR);
# Fotos keine, Handy (5), sorgfaeltig (12, 15 Minuten) oder Profi (20, 25 Minuten, nur mit Fotoplatz: 15 Prozent
# mehr Anfragen, K10 fotoplatz); Beschreibung 10 Minuten, Grundaufwand 5: das Referenzinserat dauert 30 Minuten.
# Werbung in drei Stufen je Marktmonat, anteilig nach Tagen: Anzeiger 250 EUR (+5 Prozent Kunden), Online-Hervorhebung
# 600 EUR (+10), Kampagne 1.200 EUR (+15).
INSERAT_KANAELE = tuple(BF["inserate"]["kanaele"])
FOTOS = BF["inserate"]["fotos"]
INSERAT_MINUTEN = BF["inserate"]["minuten"]
PROFI_PROMILLE = BF["inserate"]["profi_promille"]
WERBUNG = tuple(BF["inserate"]["werbung"])
EINSTELLBAR = tuple(BF["personal"]["einstellbar"])
# Einkaeufer und Paketkauf (AP33, V26; Vorschlag Claude nach K10 einkaeufer): der Einkaeufer arbeitet einen Auftrag ab
# (Segmente, Hoechstpreis, Hoechst-km, Reserve auf dem Konto): Sichtpruefung, laesst sichtbare schwere Schaeden stehen,
# kauft nur unter der Top-down-Grenze (K1), hoechstens 1 + Stufe/2 Autos je Spieltag, im Wettbewerb wie der Spieler.
# Fehler K10 zu_teuer_eingekauft (200 bis 2.200 EUR zu viel). Montags bietet die Leasinggesellschaft ein Paket aus 3 bis
# 5 Rueckläufern (2 bis 4 Jahre, ein Vorbesitzer, Scheckheft) an: nur zusammen, 8 Prozent unter den Einzelforderungen.
# Kundenwerkstatt (AP34, V26; Vorschlag Claude nach K1 servicegeschaeft): je Spieltag fragen Kunden Arbeiten an
# (zufaellig 0 bis 2 je Hebebuehne), der Spieler nimmt an oder lehnt ab. Angenommene Auftraege belegen einen Arbeiter
# (Inhaber oder Mechaniker) und eine Hebebuehne wie eigene Reparaturen und gehen vor, weil sie einen Termin haben.
# Erloes als Deckungsbeitrag nach K1: 250 EUR je Hebebuehne und Markttag, gestreut 80 bis 120 Prozent. Frist: Arbeit
# plus ein Spieltag; spaeter fertig heisst 30 Prozent Nachlass und Ruf bei Kaeufern -1. Fehler des Mechanikers wie bei
# eigenen Autos: mit Meister Nacharbeit vor der Abholung, ohne Meister kommt der Kunde zurueck (Kosten, Ruf -1).
# Ersetzt die Kostendeckungs-Pauschale freier Mechaniker aus AP30.
KUNDENARBEITEN = tuple(BF["kundenwerkstatt"]["arbeiten"])
KUNDENARBEIT_TAGE = BF["kundenwerkstatt"]["arbeit_tage"]
KUNDENWERKSTATT = {k: (tuple(v) if isinstance(v, list) else v) for k, v in BF["kundenwerkstatt"].items()
                   if k in ("streuung_prozent", "puffer_markttage", "verspaetung_promille")}
EINKAUF = BF["einkauf"]
ROLLEN = AUSBAU["rollen"]
LERNEN = AUSBAU["lernen"]
# Haendlerrang als Fortschritt (AP35): Nachweise und Freischaltungen aus daten/fortschritt.json, Eigenkapital,
# Stellplaetze und Hebebuehnen aus K1 fortschritt_referenz, Zweigbetriebe ab K10 standorte.ab_stufe.
FORTSCHRITT = AUSBAU["fortschritt"]
# Markenvertrag (AP36): Zahlen in daten/fortschritt.json markenvertrag.
MARKENVERTRAG = FORTSCHRITT["markenvertrag"]
# Rivalen-Autohaeuser (AP38): Zahlen in daten/rivalen.json.
RIVALEN = AUSBAU["rivalen"]
# Betrugsmuster (AP39): Wasserschaden, gefaelschte Papiere, Strohmann-Haendler und Scheinangebot mit Vorkasse aus K9
# inspektion.json (Hinweise, Haeufigkeit je Quelle), ihre Pruefschritte und die Spielregeln (betrug_spielregeln).
BETRUG = AUSBAU["betrug"]
ALBEN = AUSBAU["alben"]  # AP55: Sammlungen, die der Kern beim Verkauf fuellt
MANGELARTEN = AUSBAU["mangelarten"]  # AP54: je Baugruppe die Mangelarten aus K9 mit Hinweisen
# Eigene Autohaeuser auf eigenem Grund und Ausbau aller Standorte (AP48): Zahlen in daten/standortbau.json.
STANDORTBAU = AUSBAU["standortbau"]
FEHLER = AUSBAU["fehler"]
PERSONAL = {k: v for k, v in BF["personal"].items() if k not in ("einstellbar", "stimmungen", "stimmung_fehler_prozent",
                                                                  "vornamen", "nachnamen")}
STIMMUNGEN = tuple(BF["personal"]["stimmungen"])
STIMMUNG_FEHLER_PROZENT = tuple(BF["personal"]["stimmung_fehler_prozent"])
VORNAMEN = tuple(BF["personal"]["vornamen"])
NACHNAMEN = tuple(BF["personal"]["nachnamen"])
# Einzelne Pruefschritte am Angebot (K9 pruefschritte: Kosten, Minuten, Baugruppen mit Trefferwahrscheinlichkeit).
PRUEFSCHRITTE = {
    "papierpruefung": {"kosten_eur": 0, "minuten": 15, "treffer": {}},
    "historienabgleich": {"kosten_eur": 15, "minuten": 10, "treffer": {}},
    "lackschichtmessung": {"kosten_eur": 29, "minuten": 15, "treffer": {"karosserie": 90, "lack": 90}},
    "fehlerspeicher": {"kosten_eur": 25, "minuten": 15, "treffer": {"motor": 85, "getriebe": 85, "elektrik": 85}},
}
# K9 pruefroutinen: Kurzrunde (Sichtpruefung und Kaltstart) ab 10 Besichtigungen, Hausrunde (dazu Probefahrt und
# Papiere) ab 30 Besichtigungen und Diagnosestufe 3; Minuten = Summe der K9-Schritte der Routine (Inserat lesen und
# Innenraum oeffnen stecken im Befehl pruefen), Zeitgewinn gegen die Einzelschritte in Prozent.
KALTSTART_TREFFER = {"motor": 65, "elektrik": 65}
PRUEFROUTINEN = {
    "kurz": {"id": "routine_kurz", "besichtigungen": 10, "stufe": 1, "minuten": 28, "zeitgewinn_prozent": 25},
    "haus": {"id": "routine_standard", "besichtigungen": 30, "stufe": 3, "minuten": 83, "zeitgewinn_prozent": 35},
}
# Orte mit Spielwirkung (Inhaberwunsch 2026-11-30): HU an der Pruefstelle, Aufbereitung in Walbek. Eine HU ist
# faellig, wenn sie fehlt, ueberfaellig ist oder in den naechsten drei Marktmonaten ablaeuft (wie angebot_info).
HU_ORT = "pruefstelle_grauthal"
AUFBEREITUNG_ORT = "aufbereitung_walbek"
NACHPRUEFUNG_FRIST_MARKTTAGE = 28  # ein Marktmonat (R2 Abschnitt 6: Nachpruefung innerhalb eines Monats)
# Weitere Orte (Inhaberwunsch 2026-11-30): Fremdwerkstaetten mit eigenem Stundensatz (K1 reparatur.stundensatz_eur),
# Durchlauf, Zielstufe und Wartezeit. Kessel: zwei Hebebuehnen, halbe Durchlaufzeit. Jandt: Reifen sofort.
# Brauch: "Teuer, gut, immer drei Wochen" (welt.json) - Stufe 1, 21 Markttage Wartezeit. Vorschlag (Claude).
FREMDWERKSTAETTEN = {
    "werkstatt_kessel": {"bauteile": ["motor", "getriebe", "fahrwerk", "bremsen", "elektrik", "karosserie"],
                         "satz": "fremd_frei", "durchlauf": 0.5, "ziel": 2, "warten": 0},
    "reifenhaus_jandt": {"bauteile": ["reifen"], "satz": "fremd_frei", "durchlauf": 0.0, "ziel": 2, "warten": 0},
    "lackiererei_brauch": {"bauteile": ["lack", "karosserie"], "satz": "fremd_markengebunden", "durchlauf": 1.0,
                           "ziel": 1, "warten": 21},
}
# Regionalbank Grauthal (K1 finanzierung): Betriebsmittelkredit bis 60 Prozent des Bestandswerts (Briefe als
# Sicherheit), 8,9 Prozent im Jahr, Zinsen je Markttag aufgelaufen und am Ende jedes Marktmonats abgebucht.
BANK_ORT = "regionalbank_grauthal"
# Teilehof Grasnick: "Das Teil kostet ein Zehntel. Ob es haelt, weiss hier niemand." (welt.json). Gebrauchtteil zu
# einem Zehntel des Teilepreises, Einbau in der eigenen Werkstatt; haelt mit 60 Prozent (dann Stufe 2), sonst
# Stufe 3 und eine Notloesung mehr am Fahrzeug. Lack und Reifen gibt es dort nicht. Vorschlag (Claude).
GEBRAUCHTTEIL = {"ort": "teilehof_grasnick", "teileanteil": 0.1, "haelt": 0.6,
                 "bauteile": ["motor", "getriebe", "karosserie", "fahrwerk", "bremsen", "elektrik", "innenraum"]}
# Speditionshof am Hafenbecken: Export/Grosshandel als garantierter Ausgang (K1 grosshandel: 82 Prozent des
# Marktwerts minus 150 EUR, jederzeit verfuegbar).
SPEDITION_ORT = "speditionshof_walbek"
# Marktbeobachtung (Inhaberwunsch 2026-11-30): bei Nordkranz (Kette, Preise gedruckt, drei Prozent unter Inseratsniveau,
# im Preiskampf ab Akt 3 Kleinwagen und Kompakte weitere sechs Prozent darunter - K4a 3.2) und bei Lenkeit (drei
# Segmente, "ehrlicher Vergleichspreis" = Inseratsniveau). Vergleichspreis fuer ein Referenzauto: sechs Jahre,
# 84.000 km, Standardzustand (preissim.Fahrzeug). Vorschlag (Claude).
MARKTORTE = {
    "nordkranz_filiale_walbek": {"segmente": ["kleinwagen", "kompaktklasse", "mittelklasse", "suv_gelaendewagen"],
                                 "faktor": 0.97, "preiskampf": ["kleinwagen", "kompaktklasse"]},
    "autohaus_lenkeit": {"segmente": ["kompaktklasse", "mittelklasse", "obere_mittelklasse"], "faktor": 1.0,
                         "preiskampf": []},
}
PREISKAMPF_FAKTOR = 0.94
# Ruf bei Kaeufern (Kanon reputationsachsen.kaeufer, K2: Antworten mit ruf_kaeufer, Rueckabwicklung "dazu kommen Ruf"):
# Punkte, 0 = neutral. Wirkt als Reputationsfaktor 1 + Punkte/100 auf die Verkaufschance (K1 verkaufswahrscheinlichkeit
# .reputationsfaktor_grenzen 0,85 bis 1,15). Eine aufgedeckte Taeuschung kostet weitere 4 Punkte; je 28 Spieltage
# erholt sich der Ruf um einen Punkt Richtung 0. Vorschlag (Claude) zur Abnahme ak_m1_betrug.
RUF_RUECKABWICKLUNG = -4
RUF_ERHOLUNG_SPIELTAGE = 28


def cent(eur: float) -> int:
    betrag = int(math.floor(abs(eur) * 100.0 + 0.5))
    return -betrag if eur < 0 else betrag


def eur(cent_betrag: int) -> int:
    """Cent -> ganze Euro fuer Ereignisse (halb weg von null)."""
    return K.teile_gerundet(cent_betrag, 100)


def _nummer(kennung: str) -> int:
    return int(kennung[1:])


# So spielt das Spiel (Godot-Szene, Textmodus, Story-Bot): Gespraech, V8-Betrieb, Stellplaetze, Pleite.
SPIELMODUS = {"verkaufsgespraech": "spieler", "fixkosten": True, "wettbewerb": True, "stellplaetze": 7,
              "zahlungsunfaehigkeit": True, "bot_reserve_cent": 800_000, "pruefstufen_getrennt": True,
              "tagesuhr": True, "ruhetag": True, "diagnose": True, "ausbau": True, "immobilien": True,
              "zweigbetriebe": True, "mitarbeiter": True, "verkaufsprodukte": True,
              "inserate": True, "einkauf": True, "kundenwerkstatt": True,
              "rangaufstieg": True, "markenvertrag": True, "saisonplanung": True,
              "rivalen": True, "betrugsmuster": True, "nebenquests": True,
              # Startkapital (AP47): voller Hof braucht rund 60.000 EUR Umlaufvermoegen; Zahl in betriebsfuehrung.json
              "startkasse_cent": AD.lade()["betriebsfuehrung"]["start"]["kasse_eur"] * 100,
              "standortbau": True, "immobilienmarkt": True, "nebenquest_ereignisse": True, "mangelhinweise": True,
              "sammlungen": True, "fahrzeugvielfalt": True, "einkaufsauswahl": True}
# Die Schalter in der Reihenfolge, in der sie dazukamen. SPIELMODUS_Vn ist der Spielmodus vor dem n-ten Schalter;
# Golden-Vektoren und Replays aus dieser Zeit laufen weiter damit und bleiben unveraendert gueltig (in Godot stehen
# dieselben Stande als feste Woerterbuecher).
SCHALTER_FOLGE = ("pruefstufen_getrennt", "tagesuhr", "ruhetag", "diagnose", "ausbau", "immobilien", "zweigbetriebe",
                  "mitarbeiter", "verkaufsprodukte", "inserate", "einkauf",
                  "kundenwerkstatt", "rangaufstieg", "markenvertrag", "saisonplanung", "rivalen", "betrugsmuster",
                  "nebenquests", "startkasse_cent", "standortbau",
                  "immobilienmarkt", "nebenquest_ereignisse", "mangelhinweise", "sammlungen", "fahrzeugvielfalt",
                  "einkaufsauswahl")


def _modus_vor(schalter: str) -> dict:
    spaeter = SCHALTER_FOLGE[SCHALTER_FOLGE.index(schalter):]
    return {k: v for k, v in SPIELMODUS.items() if k not in spaeter}


SPIELMODUS_V1 = _modus_vor("pruefstufen_getrennt")  # bis 2026-11-29
SPIELMODUS_V2 = _modus_vor("tagesuhr")              # bis Mittag 2026-11-30
SPIELMODUS_V3 = _modus_vor("ruhetag")               # Replays mit Tagesuhr, ohne Sonntag
SPIELMODUS_V4 = _modus_vor("diagnose")              # Replay mit Abendberichten
SPIELMODUS_V5 = _modus_vor("ausbau")                # Replays mit Diagnose, Zulassung, Spielfigur
SPIELMODUS_V6 = _modus_vor("immobilien")            # Replay der Bau-Engine
SPIELMODUS_V7 = _modus_vor("zweigbetriebe")         # Replay der Immobilien-Engine
SPIELMODUS_V8 = _modus_vor("mitarbeiter")           # Replay der Zweigbetriebe
SPIELMODUS_V9 = _modus_vor("verkaufsprodukte")      # Replay der Mitarbeiter
SPIELMODUS_V10 = _modus_vor("inserate")             # Replay von Bank und Zusatzprodukten
SPIELMODUS_V11 = _modus_vor("einkauf")              # Replay der Inserate
SPIELMODUS_V12 = _modus_vor("kundenwerkstatt")      # Replay von Einkaeufer und Paketkauf
SPIELMODUS_V13 = _modus_vor("rangaufstieg")         # Replay der Kundenwerkstatt
SPIELMODUS_V14 = _modus_vor("markenvertrag")        # Replay des Haendlerrangs
SPIELMODUS_V15 = _modus_vor("saisonplanung")        # Replay des Markenvertrags
SPIELMODUS_V16 = _modus_vor("rivalen")              # Replay von Saison und Winterlager
SPIELMODUS_V17 = _modus_vor("betrugsmuster")        # Replay der Rivalen
SPIELMODUS_V18 = _modus_vor("nebenquests")          # Replay der Betrugsmuster
SPIELMODUS_V19 = _modus_vor("startkasse_cent")      # Replay der Nebenquests (Startkasse 48.500 EUR aus KONFIG)
SPIELMODUS_V20 = _modus_vor("standortbau")          # vor den eigenen Autohaeusern (AP48)
SPIELMODUS_V21 = _modus_vor("immobilienmarkt")      # Replay der eigenen Autohaeuser
SPIELMODUS_V22 = _modus_vor("nebenquest_ereignisse")  # Replay des Immobilienmarkts (AP50)
SPIELMODUS_V23 = _modus_vor("mangelhinweise")       # Replay der Nebenquest-Ereignisse (AP53)
SPIELMODUS_V24 = _modus_vor("sammlungen")           # Replay der Mangelhinweise (AP54)
SPIELMODUS_V25 = _modus_vor("fahrzeugvielfalt")     # Replay der Sammlungen (AP55): 10 Segmente, 8 Marken
SPIELMODUS_V26 = _modus_vor("einkaufsauswahl")      # Replay der Fahrzeugvielfalt (AP115): alle Angebote, alle Segmente


def kanon_sicht(kanon_roh: dict, konfig: dict) -> dict:
    """Segmente, Marken und Regionen, wie der Regelkern sie sieht (AP115). Eintraege mit "schalter" (Kanon-Vorschlag
    w14_fahrzeugvielfalt) gibt es nur, wenn dieser Schalter an ist; sonst bleibt der Kanon wie vor AP115, auch die
    Zahl der Marken (sie bestimmt die Marke beim Rueckruf im Marktindex). "marken_zusatz" eines neuen Segments haengt
    es an die Segmentliste schon bestehender Marken an."""
    def an(e: dict) -> bool:
        return not e.get("schalter") or bool(konfig.get(e["schalter"], False))
    segmente = {x["id"]: x for x in kanon_roh["segmente"] if an(x)}
    marken = {x["id"]: x for x in kanon_roh["marken"] if an(x)}
    for s in segmente.values():
        for mid in s.get("marken_zusatz", []):
            if mid in marken and s["id"] not in marken[mid]["segmente"]:
                marken[mid] = dict(marken[mid], segmente=list(marken[mid]["segmente"]) + [s["id"]])
    for mid, m in list(marken.items()):
        if any(sg not in segmente for sg in m["segmente"]):
            marken[mid] = dict(m, segmente=[sg for sg in m["segmente"] if sg in segmente])
    return {"segmente": segmente, "marken": marken,
            "regionen": {x["id"]: x for x in kanon_roh["welt"]["regionen"]}}


def modell_sicht(modell: dict, konfig: dict) -> dict:
    """Das Preismodell, wie der Regelkern es sieht (AP115). Mit dem Schalter fahrzeugvielfalt ersetzt
    fahrzeugvielfalt.preisklassenfaktor_stuetzpunkte die alte Liste (gleich bis 120.000 EUR, darueber weniger
    Kaeufer); ohne Schalter ist es dasselbe Objekt wie vorher."""
    if not konfig.get("fahrzeugvielfalt", False):
        return modell
    zusatz = modell["fahrzeugvielfalt"]
    return dict(modell, nachfrage=dict(modell["nachfrage"],
                                       preisklassenfaktor_stuetzpunkte=zusatz["preisklassenfaktor_stuetzpunkte"]))
# Nebenquests (AP41, K4): ein angebotener Auftrag verfaellt nach so vielen Spieltagen, wenn er nicht angenommen wird.
# Vorschlag (Claude); die uebrigen Zahlen (Frist, Praemie, Deckel) stehen je Auftrag in quests.json.
NEBENQUEST_ANGEBOT_SPIELTAGE = 7


class Spiel:
    def __init__(self, seed: str, modell: dict, kanon_roh: dict, konfig: dict | None = None,
                 quests: dict | None = None, verhandlung: dict | None = None):
        self.seed = str(seed)
        self.kanon_roh = kanon_roh
        self.konfig = dict(KONFIG, **(konfig or {}))
        self.modell = modell_sicht(modell, self.konfig)  # AP115: Preisklassen ueber 120.000 EUR nur mit fahrzeugvielfalt
        self.kanon = kanon_sicht(kanon_roh, self.konfig)  # AP115: neue Segmente und Marken nur mit fahrzeugvielfalt
        self.faktor = int(modell["zeit"]["marktzeit_faktor"])
        self.markt = P.Markt(self.seed, self.modell, self.kanon)
        self.protokoll = K.Protokoll(kanon_roh)
        self.markttag = 0
        self.kasse_cent = int(self.konfig["startkasse_cent"])
        self.angebote: list[dict] = []
        self.bestand: list[dict] = []
        self.werkstatt: list[dict] = []
        self.verkauft: list[dict] = []
        self.zaehler = {"angebot": 0, "fahrzeug": 0, "auftrag": 0, "kunde": 0}
        self._tagesbuch = {"einnahmen": 0, "ausgaben": 0}
        # Geschichte (K4): nur mit quests.json; ohne bleibt das Spiel reiner Handel wie bisher.
        self.quests = quests
        self.statistiken = {s["id"]: s for s in kanon_roh.get("statistiken", [])}
        self.entscheidungen: dict[str, str] = {}
        self.gesehen: list[str] = []
        self.kapitel: dict[int, dict] = {}          # Nr. -> {"begonnen": spieltag, "abgeschlossen": spieltag|None}
        self.gutachten: list[dict] = []
        self.taeuschungen = 0
        self.reklamationen: list[dict] = []
        self.verhandlung = verhandlung
        self.gespraeche: list[dict] = []
        self.auktion: dict = {"woche": -1, "lose": []}
        self.zertifikate: list[str] = []
        self.pruefung: dict | None = None  # laufende Zertifizierung {zertifikat, rest}
        self.zaehler.update({"gespraech": 0, "los": 0})
        self.rivale_preiskampf = False
        self.pleite = False
        self.kredit: dict | None = None  # Betriebsmittelkredit der Regionalbank (nur wenn aufgenommen)
        self.haendlerkennzeichen_bis: int | None = None  # letzter Markttag des roten Kennzeichens (AP18)
        self.charakter: dict | None = None  # Spielfigur aus dem Charakter-Editor (AP20), sonst None
        self.ausbau = self._ausbau_neu()  # Bau-Engine (AP26, nur wirksam mit konfig ausbau)
        self.immobilien = self._immobilien_neu()  # Immobilien-Engine (AP28, nur wirksam mit konfig immobilien)
        self.zweig = self._zweig_neu()  # Zweigbetriebe (AP29, nur wirksam mit konfig zweigbetriebe)
        self.personal = self._personal_neu()  # Mitarbeiter (AP30, nur wirksam mit konfig mitarbeiter)
        self.verkaufsplus = self._verkaufsplus_neu()  # Bank und Zusatzprodukte (AP31, konfig verkaufsprodukte)
        self.werbung = {"stufe": 0, "tage": 0, "kosten_cent": 0}  # Werbung (AP32, konfig inserate)
        self.einkauf = self._einkauf_neu()  # Einkaufsauftrag und Pakete (AP33, konfig einkauf)
        self.kundenwerkstatt = self._kundenwerkstatt_neu()  # Kundenauftraege (AP34, konfig kundenwerkstatt)
        self.marke = self._marke_neu()  # Markenvertrag und Neuwagen (AP36, konfig markenvertrag)
        self.rivalen = self._rivalen_neu()  # Rivalen-Autohaeuser (AP38, konfig rivalen)
        self.betrug_folgen: list[dict] = []  # spaete Folgen uebersehener Betrugsmuster (AP39, konfig betrugsmuster)
        self.nebenquests: dict[str, dict] = {}  # Stand der Nebenquests (AP41, konfig nebenquests)
        self._alben: dict | None = None  # AP55: Zwischenspeicher der Albumfelder, aus dem Protokoll abgeleitet
        self.standortbau = self._standortbau_neu()  # eigene Autohaeuser und Standort-Ausbau (AP48)
        self.ruf_kaeufer = 0  # Ruf bei Kaeufern in Punkten (0 = neutral)
        self.uhr_minuten = TAGESUHR["beginn"]  # Tagesuhr (nur wirksam mit konfig tagesuhr)
        self.diagnose = self._diagnose_neu()  # Diagnose-Meisterschaft (nur wirksam mit konfig diagnose)
        self.inspektion: dict | None = None  # daten/inspektion.json (K9), nur fuer die Anzeige-Hilfen
        self._wochenbuch = {"ergebnis": 0, "verkaeufe": 0, "einkaeufe": 0}
        self._quartalsbuch = {"ergebnis": 0, "umsatz": 0}
        if quests:
            self._hof_uebernehmen()
        self._neue_angebote()
        if quests:
            self._pruefe_geschichte()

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

    def _segmentgewichte(self) -> dict | None:
        """AP115: Segmentmix der Angebote aus preismodell.fahrzeugvielfalt (15 Segmente); ohne Schalter die feste
        Tabelle in preissim (10 Segmente, wie vor AP115)."""
        if not self.konfig.get("fahrzeugvielfalt", False):
            return None
        return self.modell["fahrzeugvielfalt"]["segmentgewicht"]

    def einkauf_top_segmente(self) -> list[str]:
        """AP143: die Segmente mit der groessten Markttiefe (preismodell.nachfrage.markttiefe_je_marktmonat), so viele
        wie preismodell.einkaufsauswahl.top_segmente; bei gleicher Tiefe nach Namen."""
        tiefe = self.modell["nachfrage"]["markttiefe_je_marktmonat"]
        segmente = sorted((s for s in self.kanon["segmente"] if s in tiefe), key=lambda s: (-float(tiefe[s]), s))
        return segmente[:int(self.modell["einkaufsauswahl"]["top_segmente"])]

    def _in_einkaufsauswahl(self, a: dict) -> bool:
        """AP143 (Inhaberwunsch V52): ein Marktangebot erscheint nur, wenn es aus einem Top-Segment kommt und die
        Forderung hoechstens preismodell.einkaufsauswahl.hoechstanteil_promille des Marktwerts betraegt."""
        cfg = self.modell["einkaufsauswahl"]
        return (a["fahrzeug"]["segment"] in self.einkauf_top_segmente()
                and a["forderung_cent"] * 1000 <= a["marktwert_cent"] * int(cfg["hoechstanteil_promille"]))

    def fixkosten_je_markttag_cent(self) -> int:
        """preismodell.fixkosten fuer den Haendlerrang, ohne Angestellte (der Inhaber arbeitet allein)."""
        cfg = self.modell["fixkosten"]
        rang = self.konfig["haendlerrang"]
        monat = sum(posten[rang] for name, posten in cfg["betrieb_eur_je_marktmonat"].items()
                    if not name.startswith("_"))
        monat += cfg["inhaberentnahme_eur_je_marktmonat"][rang]
        return cent(monat / self.modell["zeit"]["markttage_je_marktmonat"])

    def _buche(self, betrag_cent: int) -> None:
        self.kasse_cent += betrag_cent
        self._wochenbuch["ergebnis"] += betrag_cent
        self._quartalsbuch["ergebnis"] += betrag_cent
        self._tagesbuch["einnahmen" if betrag_cent > 0 else "ausgaben"] += abs(betrag_cent)

    def _suche(self, liste: list[dict], kennung) -> dict | None:
        return next((e for e in liste if e["id"] == kennung), None)

    # ------------------------------------------------------------------ Angebote
    def _neue_angebote(self) -> list[dict]:
        tag = self._tag()
        # Ein Angebot mit laufendem Pruefauftrag haelt der Verkaeufer bis zum Ergebnis zurueck, und nach dem Ergebnis
        # noch einen Tag, damit der Spieler es lesen und entscheiden kann (nur Spielmodus).
        gehalten = []
        for a in self.angebote:
            if a.get("pruefauftrag") or a.pop("gehalten", False):
                gehalten.append(a)
        self.angebote = gehalten
        neu = []
        if self.ist_ruhetag():
            return neu
        anzahl = int(self.konfig["angebote_je_spieltag"])
        if self.konfig["ruhetag"] and self.ist_ruhetag(self.spieltag - 1):
            anzahl *= 2  # Montag: die Inserate vom Wochenende kommen dazu
        for _ in range(anzahl):
            self.zaehler["angebot"] += 1
            nr = self.zaehler["angebot"]
            f = P.erzeuge_angebot(self.seed, nr, tag, self.konfig["region"], self.modell, self.kanon,
                                   gewichte=self._segmentgewichte())
            if self.konfig.get("diagnose", False) and f.unfall in ("leicht", "mittel", "schwer") and \
                    P._gleichverteilt(self.seed, "unfall_verschwiegen", nr) * UNFALL_ANTEIL_PROZENT \
                    < UNFALL_VERSCHWIEGEN_PROZENT.get(f.einkaufsquelle, 0):
                f.unfall_offengelegt = False  # der Verkaeufer verschweigt ihn (K9 unfall_verschwiegen)
            muster = self._betrug_erzeugen(f, nr) if self.konfig.get("betrugsmuster", False) else ""
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            forderung = cent(self._forderung(f, mw, nr, tag))
            if muster == "fake_inserat_vorkasse":  # K9: weit unter Markt, damit es lockt
                forderung = K.teile_gerundet(cent(mw) * int(BETRUG["regeln"]["fake_forderung_promille"]), 1000)
            a = {"id": f"a{nr}", "fahrzeug": vars(f), "forderung_cent": forderung,
                 "marktwert_cent": cent(mw), "geprueft": False}
            if muster:
                a["betrug"] = muster
            if self.konfig.get("einkaufsauswahl", False) and not self._in_einkaufsauswahl(a):
                continue  # AP143: nur Schnaeppchen aus den Top-Segmenten kommen auf den Markt
            self.angebote.append(a)
            neu.append(self._schreibe("inserat_gesichtet", {
                "angebot": a["id"], "quelle": f.einkaufsquelle, "fahrzeug": a["id"],
                "preisforderung_eur": eur(forderung), "verkaeufertyp": f.einkaufsquelle}))
        return neu

    def stellplatz_grenze(self):
        """Stellplaetze: mit Bau-Engine aus den fertigen Ausbaustufen, sonst aus der Konfiguration; mit
        Immobilien-Engine kommen eigene (nicht verpachtete) und gepachtete Abstellflaechen dazu."""
        grenze = self.ausbau_summe("stellplaetze") if self.konfig.get("ausbau", False) else self.konfig["stellplaetze"]
        if grenze is not None and self.konfig.get("immobilien", False):
            grenze += self.abstellplaetze()
        return grenze

    def am_hof(self) -> int:
        """Autos auf dem Hof (und seinen Abstellflaechen); Autos in einem Zweigbetrieb zaehlen dort (AP29)."""
        return sum(1 for p in self.bestand if not p.get("standort") and not p.get("lager"))

    def hof_voll(self) -> bool:
        grenze = self.stellplatz_grenze()
        return grenze is not None and self.am_hof() >= int(grenze)

    def _schon_weg(self, a: dict) -> bool:
        """Hat ein Mitbewerber das Angebot zuerst gehabt? Kein Wuerfel gegen den Spieler: die Chance haengt
        allein daran, wie weit die Forderung unter der Einkaufsgrenze eines Haendlers liegt (preismodell.wettbewerb)."""
        cfg = self.modell["wettbewerb"]
        mw = a["marktwert_cent"] / 100.0
        if mw <= 0:
            return False
        f = self._fahrzeug(a["fahrzeug"])
        grenze = P.max_einkaufspreis(f, self._tag(), None, "standard", None, "eigene_werkstatt", True, self.markt,
                                     self.seed, self.modell, self.kanon)["max_einkaufspreis_eur"]
        vorteil = max(0.0, (grenze - a["forderung_cent"] / 100.0) / mw)
        p_weg = min(cfg["abgriff_deckel"], cfg["abgriff_je_prozentpunkt_unter_grenze"] * vorteil * 100.0)
        return P._gleichverteilt(self.seed, "wettbewerb", _nummer(a["id"])) < p_weg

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
        if self.pleite:
            return {"ok": False, "grund": "zahlungsunfaehig", "ereignisse": []}
        zeit, weg, angebot = self._zeitbedarf(b)
        if zeit and self.ist_ruhetag():
            return {"ok": False, "grund": "ruhetag", "ereignisse": []}
        if zeit and self.uhr_minuten + zeit > TAGESUHR["feierabend"]:
            return {"ok": False, "grund": "feierabend", "ereignisse": []}
        if art == "pruefen":
            ergebnis = self._pruefen(b)
        elif art == "kaufen":
            ergebnis = self._kaufen(b)
        elif art == "reparieren":
            ergebnis = self._reparieren(b)
        elif art == "inserieren":
            ergebnis = self._inserieren(b)
        elif art == "papiere_pruefen":
            ergebnis = self._papiere_pruefen(b)
        elif art == "gutachten":
            ergebnis = self._gutachten(b)
        elif art == "entscheiden":
            ergebnis = self._entscheiden(b)
        elif art == "szene_gesehen":
            ergebnis = self._szene_gesehen(b)
        elif art == "reklamation_bearbeiten":
            ergebnis = self._reklamation_bearbeiten(b)
        elif art == "gespraech":
            ergebnis = self._gespraech_zug(b)
        elif art == "auktion_betreten":
            ergebnis = self._auktion_betreten(b)
        elif art == "auktion_bieten":
            ergebnis = self._auktion_bieten(b)
        elif art == "zertifizierung":
            ergebnis = self._zertifizierung(b)
        elif art == "ablehnen":
            ergebnis = self._ablehnen(b)
        elif art == "schaetzen":
            ergebnis = self._schaetzen(b)
        elif art == "probefahrt":
            ergebnis = self._probefahrt(b)
        elif art == "pruefauftrag":
            ergebnis = self._pruefauftrag(b)
        elif art == "grundstueck":
            ergebnis = self._grundstueck(b)
        elif art == "ausbauen":
            ergebnis = self._ausbauen(b)
        elif art == "zweigbetrieb":
            ergebnis = self._zweigbetrieb(b)
        elif art == "ueberstellen":
            ergebnis = self._ueberstellen(b)
        elif art == "ausschreiben":
            ergebnis = self._ausschreiben(b)
        elif art == "einstellen":
            ergebnis = self._einstellen(b)
        elif art == "kuendigen":
            ergebnis = self._kuendigen(b)
        elif art == "gehalt_aendern":
            ergebnis = self._gehalt_aendern(b)
        elif art == "bankpartner":
            ergebnis = self._bankpartner(b)
        elif art == "zusatzprodukt":
            ergebnis = self._zusatzprodukt(b)
        elif art == "inserat_gestalten":
            ergebnis = self._inserat_gestalten(b)
        elif art == "werbung":
            ergebnis = self._werbung(b)
        elif art == "einkaufsauftrag":
            ergebnis = self._einkaufsauftrag(b)
        elif art == "paket_kaufen":
            ergebnis = self._paket_kaufen(b)
        elif art == "kundenauftrag":
            ergebnis = self._kundenauftrag(b)
        elif art == "markenvertrag":
            ergebnis = self._markenvertrag(b)
        elif art == "neuwagen_kaufen":
            ergebnis = self._neuwagen_kaufen(b)
        elif art == "einlagern":
            ergebnis = self._einlagern(b)
        elif art == "auslagern":
            ergebnis = self._auslagern(b)
        elif art == "rivalenangebot":
            ergebnis = self._rivalenangebot(b)
        elif art == "nebenquest":
            ergebnis = self._nebenquest(b)
        elif art == "standort_bauen":
            ergebnis = self._standort_bauen(b)
        elif art == "standort_ausbauen":
            ergebnis = self._standort_ausbauen(b)
        elif art == "angebot_besuchen":
            ergebnis = self._angebot_besuchen(b)
        elif art == "spielfigur":
            ergebnis = self._spielfigur(b)
        elif art == "aussehen":
            ergebnis = self._aussehen(b)
        elif art == "haendlerkennzeichen":
            ergebnis = self._haendlerkennzeichen(b)
        elif art == "verschrotten":
            ergebnis = self._verschrotten(b)
        elif art == "pruefschritt":
            ergebnis = self._pruefschritt(b)
        elif art == "pruefroutine":
            ergebnis = self._pruefroutine(b)
        elif art == "hu_vorfuehren":
            ergebnis = self._hu_vorfuehren(b)
        elif art == "aufbereiten":
            ergebnis = self._aufbereiten(b)
        elif art == "fremdreparatur":
            ergebnis = self._fremdreparatur(b)
        elif art == "kredit_aufnehmen":
            ergebnis = self._kredit_aufnehmen(b)
        elif art == "kredit_tilgen":
            ergebnis = self._kredit_tilgen(b)
        elif art == "gebrauchtteil":
            ergebnis = self._gebrauchtteil(b)
        elif art == "an_grosshandel":
            ergebnis = self._an_grosshandel_befehl(b)
        elif art == "markt_beobachten":
            ergebnis = self._markt_beobachten(b)
        elif art == "zeit_vergeht":
            ergebnis = self._zeit_vergeht(b)
        else:
            ergebnis = {"ok": False, "grund": "unbekannter_befehl"}
        if ergebnis.get("ok") and zeit:
            self.uhr_minuten += zeit
            if weg:
                angebot["besucht"] = True
                self._schreibe("besichtigung_vereinbart", {"angebot": angebot["id"],
                                                           "ort": angebot["fahrzeug"]["einkaufsquelle"],
                                                           "tag": self.spieltag, "wegzeit_minuten": weg})
            ergebnis["uhr_minuten"] = self.uhr_minuten
        if ergebnis.get("ok"):
            if self.quests:
                self._pruefe_geschichte()
            ergebnis["ereignisse"] = self.protokoll.ereignisse[vorher:]
        return ergebnis

    def _wegzeit(self, a: dict) -> int:
        """Wegzeit zu einem Angebot (K9 einkaufsquellen.zeitaufwand_minuten, fester Seed je Angebot; 60 Minuten,
        wenn die Inspektionsdaten fehlen)."""
        wegzeit = 60
        nr = _nummer(a["id"])
        for q in (self.inspektion or {}).get("einkaufsquellen", []):
            if q["id"] == a["fahrzeug"]["einkaufsquelle"] and q.get("zeitaufwand_minuten"):
                lo, hi = int(q["zeitaufwand_minuten"][0]), int(q["zeitaufwand_minuten"][1])
                wegzeit = min(hi, lo + int(P._gleichverteilt(self.seed, "wegzeit", nr) * (hi - lo + 1)))
        return wegzeit

    def _zeitbedarf(self, b: dict) -> tuple[int, int, dict | None]:
        """Minuten, die eine Handlung auf der Tagesuhr kostet: (gesamt, davon Weg, Angebot)."""
        if not self.konfig["tagesuhr"]:
            return 0, 0, None
        art = b.get("art")
        zeit = int(TAGESUHR["minuten"].get(art, 0))
        if art == "pruefen" and "fahrzeug" in b:
            return zeit, 0, None  # eigener Hof: kein Weg
        weg, a = 0, None
        if art in MIT_WEG:
            a = self._suche(self.angebote, b.get("angebot"))
            if a is not None and not a.get("besucht"):
                weg = self._wegzeit(a)
        if art == "inserat_gestalten":
            zeit = INSERAT_MINUTEN["grund"] + FOTOS.get(b.get("fotos"), FOTOS["keine"])["minuten"] \
                + (INSERAT_MINUTEN["beschreibung"] if b.get("beschreibung") else 0)
        if art == "ueberstellen" and b.get("selbst"):
            zeit = 0  # die Fahrt hat die Welt schon als zeit_vergeht gebucht
        if art == "probefahrt" and b.get("selbst") is not None:
            zeit = int(self.konfig["probefahrt_minuten"])
        if art == "pruefschritt" and b.get("schritt") in PRUEFSCHRITTE:
            zeit = int(PRUEFSCHRITTE[b["schritt"]]["minuten"])
        elif art == "pruefschritt" and self.konfig.get("betrugsmuster", False) and b.get("schritt") in BETRUG["schritte"]:
            zeit = int(BETRUG["schritte"][b["schritt"]]["minuten"])
            if b["schritt"] in ("inserat_lesen", "nachfrage_telefon"):
                weg = 0  # vom Schreibtisch aus
        if art == "pruefroutine" and b.get("routine") in PRUEFROUTINEN:
            r = PRUEFROUTINEN[b["routine"]]
            zeit = K.teile_gerundet(int(r["minuten"]) * (100 - int(r["zeitgewinn_prozent"])), 100)
        return zeit + weg, weg, a

    def _zeit_vergeht(self, b: dict) -> dict:
        """Zeit, die ausserhalb eines Befehls vergeht (die Fahrt durch die Region). Darf ueber Feierabend gehen."""
        if not self.konfig["tagesuhr"]:
            return {"ok": False, "grund": "ohne_tagesuhr"}
        minuten = int(b.get("minuten", 0))
        if minuten <= 0:
            return {"ok": False, "grund": "minuten_ungueltig"}
        self.uhr_minuten += minuten
        return {"ok": True, "uhr_minuten": self.uhr_minuten}

    # ------------------------------------------------------------------ Abendabschluss (03 Abschnitt 5.3, K3 10.4)
    def _verkauf_am(self, tag: int) -> tuple[int, int]:
        """Rohertrag und Bleibt-uebrig der Verkaeufe eines Spieltags in Cent."""
        nach_id = {x["id"]: x for x in self.verkauft}
        roh = bleibt = 0
        for e in self.protokoll.ereignisse:
            if e["id"] == "fahrzeug_verkauft" and e["tag"] == tag and e["parameter"]["fahrzeug"] in nach_id:
                x = nach_id[e["parameter"]["fahrzeug"]]
                roh += x["rohertrag_cent"]
                bleibt += x["bleibt_uebrig_cent"]
        return roh, bleibt

    # ------------------------------------------------------------------ Erfolgsbuch (K3, AP40)
    def erfolge_ansicht(self, erfolge: dict) -> dict:
        """Welche Erfolge aus K3 (erfolge.json) das Protokoll erfuellt, ausgewertet mit dem Trigger-Grundgeruest (AP4).
        Nur lesen: Erfolge aendern nichts am Spiel (K3 Leitplanke) und werden aus dem Protokoll abgeleitet - nach dem
        Laden ist das Buch also sofort vollstaendig nachgetragen. Erfolge mit einer Statistik, die das Grundgeruest
        nicht rechnet, gelten als nicht auswertbar."""
        stat = {x["id"]: x for x in self.kanon_roh["statistiken"]}
        nicht = set(K.nicht_berechenbar(self.kanon_roh))
        ereignisse = self.protokoll.ereignisse
        erreicht, offen_verborgen, nicht_auswertbar = [], 0, []
        gruppen: dict[str, list[int]] = {g["id"]: [0, 0] for g in erfolge["gruppen"]}
        for e in erfolge["erfolge"]:
            gruppen.setdefault(e["gruppe"], [0, 0])[1] += 1
            if _statistiken_in(e["bedingung"]) & (nicht | (set(_statistiken_in(e["bedingung"])) - set(stat))):
                nicht_auswertbar.append(e["id"])
                continue
            if K.erfuellt(e["bedingung"], ereignisse, stat, self.spieltag):
                erreicht.append(e["id"])
                gruppen[e["gruppe"]][0] += 1
            elif e.get("verborgen"):
                offen_verborgen += 1
        return {"erreicht": erreicht, "gesamt": len(erfolge["erfolge"]), "verborgen_offen": offen_verborgen,
                "nicht_auswertbar": nicht_auswertbar,
                "gruppen": [{"id": g, "erreicht": n[0], "gesamt": n[1]} for g, n in gruppen.items()]}

    def rekorde_ansicht(self, erfolge: dict) -> dict:
        """Bestleistungen und Serien aus K3 (erfolge.json), aus dem Protokoll gerechnet (AUT-7). Nur lesen wie das
        Erfolgsbuch. Bestleistung: Wert der Statistik oder None, solange nichts gezaehlt ist; Serie: laengste Kette.
        Eintraege mit im_buch false und nicht berechenbare Statistiken fehlen."""
        stat = {x["id"]: x for x in self.kanon_roh["statistiken"]}
        nicht = set(K.nicht_berechenbar(self.kanon_roh))
        ereignisse = self.protokoll.ereignisse
        best = []
        for b in erfolge["bestleistungen"]:
            sid = b["statistik"]
            if not b.get("im_buch", True) or sid not in stat or sid in nicht:
                continue
            best.append({"statistik": sid, "einheit": stat[sid].get("einheit", ""),
                         "wert": K.statistik(stat[sid], ereignisse)})
        serien = []
        for r in erfolge["serien"]:
            if r["id"] not in stat or r["id"] in nicht:
                continue
            serien.append({"id": r["id"], "beste": K.statistik(stat[r["id"]], ereignisse) or 0})
        return {"bestleistungen": best, "serien": serien}

    def abendbericht(self, tag: int) -> dict:
        """Die fuenf Zahlen des Abends mit Vergleich, hoechstens eine Ursache, eine Vorschau und ein nahes Ziel.
        Nur lesen; tag ist der Spieltag, der gerade zu Ende ging. Vorschlag (Claude) zu 03 Abschnitt 5.3."""
        roh, bleibt = self._verkauf_am(tag)
        roh_vortag, bleibt_vortag = self._verkauf_am(tag - 1)
        woche = [self._verkauf_am(t) for t in range(max(1, tag - 7), tag)]
        roh_woche = K.teile_gerundet(sum(x[0] for x in woche), len(woche)) if woche else 0
        bleibt_woche = K.teile_gerundet(sum(x[1] for x in woche), len(woche)) if woche else 0
        zugaben = sum(int(e["parameter"]["eigener_aufwand_eur"]) * 100 for e in self.protokoll.ereignisse
                      if e["id"] == "zugestaendnis_gemacht" and e["tag"] == tag)
        grenze = int(self.modell["kennzahlen"]["standzeit_markttage_ziel"][1])
        stand = [self.markttag - p["eingang_markttag"] for p in self.bestand]
        lange = {p["id"] for p in self.bestand if self.markttag - p["eingang_markttag"] > grenze}
        lange_kosten = sum(int(e["parameter"]["betrag_eur"]) * 100 for e in self.protokoll.ereignisse
                           if e["id"] == "standkosten_verbucht" and e["tag"] == tag + 1
                           and e["parameter"]["fahrzeug"] in lange)
        fix = self.fixkosten_je_markttag_cent() * self.faktor * 7 if self.konfig["fixkosten"] else 0
        schaetzungen = [e["parameter"]["abweichung_prozent"] for e in self.protokoll.ereignisse
                        if e["id"] == "wertschaetzung_aufgeloest"]
        if zugaben:
            ursache = {"art": "zugaben", "betrag_cent": zugaben}
        elif lange_kosten:
            ursache = {"art": "langsteher", "anzahl": len(lange), "betrag_cent": lange_kosten}
        else:
            ursache = {}
        morgen = tag + 1
        if self.ist_ruhetag(morgen):
            vorschau = {"art": "ruhetag"}
        elif any(a.get("pruefauftrag") for a in self.angebote):
            vorschau = {"art": "pruefergebnis"}
        elif any(w["rest_markttage"] <= self.faktor for w in self.werkstatt):
            vorschau = {"art": "werkstatt", "anzahl": sum(1 for w in self.werkstatt if w["rest_markttage"] <= self.faktor)}
        elif 4 in self.kapitel and (morgen - 1) % 7 == 0:
            vorschau = {"art": "auktion"}
        else:
            vorschau = {"art": "angebote"}
        vermoegen = self.vermoegen_cent()
        stufen = self.modell["fortschritt_referenz"]["stufen"]
        jetzt = next((i for i, s in enumerate(stufen) if s["id"] == self.konfig["haendlerrang"]), 0)
        ziel = {}
        if jetzt + 1 < len(stufen):
            ziel = {"rang": stufen[jetzt + 1]["id"],
                    "fehlt_cent": max(0, cent(stufen[jetzt]["aufstieg_bei_eigenkapital_eur"]) - vermoegen)}
        return {"tag": tag,
                "rohertrag_cent": roh, "rohertrag_vortag_cent": roh_vortag, "rohertrag_woche_cent": roh_woche,
                "bleibt_cent": bleibt, "bleibt_vortag_cent": bleibt_vortag, "bleibt_woche_cent": bleibt_woche,
                "kasse_in_sieben_cent": self.kasse_cent - fix,
                "standzeit_mittel": K.teile_gerundet(sum(stand), len(stand)) if stand else 0,
                "langsteher": len(lange),
                "schaetzung_prozent": schaetzungen[-1] if schaetzungen else None,
                "schaetzung_vorher_prozent": schaetzungen[-2] if len(schaetzungen) > 1 else None,
                "ursache": ursache, "vorschau": vorschau, "ziel": ziel, "vermoegen_cent": vermoegen,
                "rueckschlag": bleibt < 0}

    def ist_ruhetag(self, spieltag: int | None = None) -> bool:
        """Sonntag (jeder siebte Spieltag; Spieltag 1 ist ein Montag) mit eingeschaltetem Ruhetag."""
        n = self.spieltag if spieltag is None else spieltag
        return bool(self.konfig["ruhetag"]) and n % 7 == 0

    def feierabend(self) -> bool:
        return bool(self.konfig["tagesuhr"]) and self.uhr_minuten >= TAGESUHR["feierabend"]

    def _pruefen(self, b: dict) -> dict:
        if "fahrzeug" in b:
            p = self._suche(self.bestand, b.get("fahrzeug"))
            if p is None:
                return {"ok": False, "grund": "fahrzeug_unbekannt"}
            if p.get("geprueft"):
                return {"ok": False, "grund": "schon_geprueft"}
            p["geprueft"] = True
            befunde = [bt for bt in P.STANDARDZUSTAND if p["fahrzeug"]["zustand"].get(bt, 2) >= 3]
            self._schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": p["id"], "befunde": befunde,
                                                           "dauer_minuten": self.konfig["sichtpruefung_minuten"]})
            return {"ok": True, "befunde": befunde}
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        if self._fake_vor_ort(a, "sichtpruefung"):
            return {"ok": True, "befunde": [], "hinweise": [], "zurueckgezogen": True}
        kosten = cent(self.modell["einkauf"]["pruefstufen"]["sichtpruefung"]["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if kosten:
            self._buche(-kosten)
        schon = bool(a.get("geprueft"))
        a["geprueft"] = True
        deckt = list(P.STANDARDZUSTAND)
        if self.konfig["pruefstufen_getrennt"]:
            deckt = SICHT_DECKT
            a["geprueft_bauteile"] = self._vereinige(a.get("geprueft_bauteile", []), deckt)
        befunde = [bt for bt in P.STANDARDZUSTAND if bt in deckt and a["fahrzeug"]["zustand"].get(bt, 2) >= 3]
        self._schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde,
                                                       "dauer_minuten": self.konfig["sichtpruefung_minuten"]})
        hinweise = []
        if self.konfig.get("diagnose", False):
            if not schon:
                self.diagnose["besichtigungen"] += 1
            hinweise = self._hinweise_suchen(a, "sichtpruefung")
        self._mangelhinweise_suchen(a, "sichtpruefung")
        return {"ok": True, "befunde": befunde, "hinweise": hinweise}

    @staticmethod
    def _vereinige(alt: list, neu: list) -> list[str]:
        """Baugruppen in der festen Reihenfolge von STANDARDZUSTAND, ohne Doppelte."""
        return [bt for bt in P.STANDARDZUSTAND if bt in alt or bt in neu]

    def geprueft_bauteile(self, a: dict) -> list[str]:
        """Welche Baugruppen eines Angebots geprueft sind (Anzeige: geprueft ohne Befund, Befund, offen)."""
        if not self.konfig["pruefstufen_getrennt"]:
            return list(P.STANDARDZUSTAND) if a.get("geprueft") else []
        return list(a.get("geprueft_bauteile", []))

    def pruefstufe(self, a: dict) -> str:
        """Die hoechste erreichte Pruefstufe eines Angebots ('keine', wenn nichts geprueft ist)."""
        stufe = "keine"
        for st in PRUEFSTUFEN_FOLGE:
            if (st == "sichtpruefung" and a.get("geprueft")) or (st == "probefahrt" and a.get("probefahrt")) \
                    or st in a.get("pruefstufen", []):
                stufe = st
        return stufe

    def _pruefauftrag(self, b: dict) -> dict:
        """Technikpruefung, Vollcheck oder Gutachten an einem Angebot (K9 Abschnitt 9, K1 einkauf.pruefstufen):
        bezahlt wird sofort, das Ergebnis kommt nach der Wartezeit in Marktzeit; so lange haelt der Verkaeufer das
        Auto zurueck (es bleibt ueber den Tageswechsel in der Liste). Kauft oder verwirft der Spieler vorher, ist
        das Geld ausgegeben. Vorschlag (Claude)."""
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        if self._fake_vor_ort(a, "pruefauftrag"):
            return {"ok": True, "zurueckgezogen": True}
        if not self.konfig["pruefstufen_getrennt"]:
            return {"ok": False, "grund": "pruefauftrag_nicht_vorgesehen"}
        stufe = b.get("stufe")
        if stufe not in PRUEFAUFTRAG:
            return {"ok": False, "grund": "stufe_unbekannt"}
        if a.get("pruefauftrag"):
            return {"ok": False, "grund": "pruefung_laeuft"}
        if stufe in a.get("pruefstufen", []):
            return {"ok": False, "grund": "schon_geprueft"}
        if a["fahrzeug"]["einkaufsquelle"] in OHNE_WERKSTATT:
            return {"ok": False, "grund": "kein_zugriff"}
        st = self.modell["einkauf"]["pruefstufen"][stufe]
        kosten = cent(st["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        dauer = max(1, int(st["dauer_markttage"]))
        a["pruefauftrag"] = {"stufe": stufe, "rest": dauer, "kosten_cent": kosten}
        if stufe == "gutachten":
            self._schreibe("gutachten_beauftragt", {"fahrzeug": a["id"], "gutachter": "ilka_marosch",
                                                    "kosten_eur": eur(kosten), "dauer_tage": dauer})
        return {"ok": True, "kosten_cent": kosten, "markttage": dauer}

    def _pruefauftrag_fertig(self, a: dict) -> None:
        auftrag = a.pop("pruefauftrag")
        stufe = auftrag["stufe"]
        nr = _nummer(a["id"])
        f = a["fahrzeug"]
        deckt = [bt for bt, treffer in PRUEFAUFTRAG[stufe]["treffer"].items()
                 if P._gleichverteilt(self.seed, stufe, nr, bt) * 100 < self._mit_bonus(treffer)]
        a["pruefstufen"] = list(a.get("pruefstufen", [])) + [stufe]
        a["gehalten"] = True
        a["geprueft_bauteile"] = self._vereinige(a.get("geprueft_bauteile", []), deckt)
        befunde = [bt for bt in P.STANDARDZUSTAND if bt in deckt and f["zustand"].get(bt, 2) >= 3]
        a.setdefault("befunde_auftrag", {})[stufe] = befunde
        kosten = eur(auftrag["kosten_cent"])
        minuten = PRUEFAUFTRAG[stufe]["minuten"]
        if stufe == "technikpruefung":
            self._schreibe("technikpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde,
                                                             "kosten_eur": kosten, "dauer_minuten": minuten})
        elif stufe == "vollcheck":
            self._schreibe("vollcheck_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde, "kosten_eur": kosten,
                                                       "dauer_minuten": minuten, "pruefpunkte": VOLLCHECK_PRUEFPUNKTE})
        else:
            # Die Gutachterin sieht auch, was keine Baugruppe ist: Unfall und Tachostand (K9 gutachten deckt_auf).
            maengel = list(befunde)
            if f.get("unfall", "keine") != "keine":
                maengel.append("unfall_" + f["unfall"])
            if f.get("tacho_manipuliert"):
                maengel.append("tachomanipulation")
            a["gutachten"] = {"zustandsnote": max(f["zustand"].values()), "maengel": maengel}
            self._schreibe("gutachten_erhalten", {"fahrzeug": a["id"], "zustandsnote": max(f["zustand"].values()),
                                                  "maengel": maengel, "merkantiler_minderwert_eur": 0})

    def hu_faellig(self, f: dict) -> bool:
        intervall = int(self.modell["hu"]["intervall_monate"]) * int(self.modell["zeit"]["markttage_je_marktmonat"])
        drei_monate = 3 * int(self.modell["zeit"]["markttage_je_marktmonat"])
        return (not f.get("hu_gueltig", True)) or bool(f.get("hu_ueberfaellig")) \
            or int(f.get("hu_markttage_seit", 0)) >= intervall - drei_monate

    def _blockiert(self, p: dict) -> str:
        if any(w["fahrzeug"] == p["id"] for w in self.werkstatt) or p.get("aufbereitung_auftrag"):
            return "in_arbeit"
        if p.get("gespraech"):
            return "im_gespraech"
        return ""

    def _hu_vorfuehren(self, b: dict) -> dict:
        """Hauptuntersuchung an der Pruefstelle Grauthal (K1 hu): der Spieler faehrt das Auto selbst hin. Gebuehr
        163 EUR, Nachpruefung innerhalb eines Marktmonats 20 EUR. Ob sie besteht, haengt an der schlechtesten
        technischen Baugruppe (K1 durchfallquote_nach_zustandsstufe), gezogen aus festem Seed je Fahrzeug und
        Versuch. Bestanden: HU frisch (hebt den Marktwert). Durchgefallen: die Maengel stehen im Ergebnis. Die
        Kosten zaehlen zu den Aufwendungen des Fahrzeugs. Vorschlag (Claude)."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        f = p["fahrzeug"]
        if not self.hu_faellig(f):
            return {"ok": False, "grund": "hu_nicht_faellig"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        cfg = self.modell["hu"]
        nach = int(p.get("hu_nachpruefung_bis", -1)) >= self.markttag
        kosten = cent(cfg["nachpruefung_eur"] if nach else cfg["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        p["hu_versuche"] = int(p.get("hu_versuche", 0)) + 1
        technik = self.modell["zustand"]["technikbauteile"]
        stufe = max(int(f["zustand"].get(bt, 2)) for bt in technik)
        quote = float(cfg["durchfallquote_nach_zustandsstufe"][str(stufe)])
        bestanden = P._gleichverteilt(self.seed, "hu", p["id"], p["hu_versuche"]) >= quote
        maengel = [] if bestanden else [bt for bt in technik if int(f["zustand"].get(bt, 2)) >= 3]
        if bestanden:
            f["hu_gueltig"], f["hu_ueberfaellig"], f["hu_markttage_seit"] = True, False, 0
            p.pop("hu_nachpruefung_bis", None)
        else:
            p["hu_nachpruefung_bis"] = self.markttag + NACHPRUEFUNG_FRIST_MARKTTAGE
        self._schreibe("hu_vorgefuehrt", {"fahrzeug": p["id"], "ort": HU_ORT, "kosten_eur": eur(kosten)})
        if self.konfig.get("nebenquest_ereignisse", False):  # AP53: Ergebnis als eigenes Ereignis (Kanon)
            self._schreibe("hu_ergebnis", {"fahrzeug": p["id"], "bestanden": bestanden, "maengel": maengel,
                                           "nachpruefung_faellig": not bestanden,
                                           "km_stand_erfasst": int(f.get("km", 0))})
        return {"ok": True, "bestanden": bestanden, "maengel": maengel, "kosten_cent": kosten,
                "nachpruefung": nach}

    def _aufbereiten(self, b: dict) -> dict:
        """Aufbereitung in Walbek (K1 aufbereitung): der Spieler bringt das Auto selbst hin. Kosten je Umfang mal
        Segmentfaktor, Dauer in Marktzeit; so lange steht das Auto dort und wird nicht verkauft. Danach sind die
        Optikstufen gehoben (nie die Technik). Vorschlag (Claude)."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        cfg = self.modell["aufbereitung"]
        umfang = b.get("umfang")
        if umfang not in cfg["umfang"] or umfang == "keine":
            return {"ok": False, "grund": "umfang_unbekannt"}
        if p.get("standort"):
            return {"ok": False, "grund": "nicht_am_hof"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        f = p["fahrzeug"]
        kosten = cent(cfg["umfang"][umfang]["kosten_eur"] * cfg["segment_kostenfaktor"][f["segment"]])
        wer = AUFBEREITUNG_ORT
        if b.get("im_haus"):  # Aufbereiter im eigenen Betrieb (AP30): nur Material
            wer = self._freier_aufbereiter()
            if wer in ("nicht_vorgesehen", "kein_aufbereiter", "kein_arbeitsplatz", "aufbereiter_belegt"):
                return {"ok": False, "grund": wer}
            kosten = K.teile_gerundet(kosten * PERSONAL["material_prozent"], 100)
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        dauer = max(1, int(cfg["umfang"][umfang]["dauer_markttage"]))
        p["aufbereitung_auftrag"] = {"umfang": umfang, "rest": dauer, "kosten_cent": kosten, "dauer": dauer,
                                     "wert_vorher_cent": cent(P.marktwert(self._fahrzeug(f), self._tag(), self.markt,
                                                                          modell=self.modell,
                                                                          kanon=self.kanon)["marktwert_eur"])}
        if wer != AUFBEREITUNG_ORT:
            p["aufbereitung_auftrag"]["mitarbeiter"] = wer
        self._schreibe("aufbereitung_begonnen", {"fahrzeug": p["id"], "umfang": umfang, "mitarbeiter": wer})
        return {"ok": True, "kosten_cent": kosten, "markttage": dauer}

    def fremdreparatur_angebot(self, fid: str, ort: str, bauteil: str) -> dict | None:
        """Was eine Fremdwerkstatt fuer eine Baugruppe verlangt und wie lange es dauert (nur lesen)."""
        p = self._suche(self.bestand, fid)
        cfg = FREMDWERKSTAETTEN.get(ort)
        if p is None or cfg is None or bauteil not in cfg["bauteile"]:
            return None
        r = P.reparaturkosten(self._fahrzeug(p["fahrzeug"]), bauteil, "standard", cfg["satz"], None, self.modell,
                              self.kanon)
        markttage = int(cfg["warten"]) + (math.ceil(r["dauer_markttage"] * cfg["durchlauf"]) if cfg["durchlauf"] else 0)
        return {"kosten_cent": cent(r["gesamt_eur"]), "markttage": markttage, "stunden": max(1, math.ceil(r["stunden"])),
                "ziel": int(cfg["ziel"])}

    def _fremdreparatur(self, b: dict) -> dict:
        """Reparatur in einer Fremdwerkstatt, zu der der Spieler das Auto selbst faehrt (Werkstatt Kessel,
        Reifenhaus Jandt, Lackiererei Brauch). Bezahlt wird sofort; ohne Wartezeit ist das Auto gleich fertig."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        ort, bauteil = b.get("werkstatt"), b.get("bauteil")
        if ort not in FREMDWERKSTAETTEN:
            return {"ok": False, "grund": "werkstatt_unbekannt"}
        if bauteil not in FREMDWERKSTAETTEN[ort]["bauteile"]:
            return {"ok": False, "grund": "bauteil_nicht_hier"}
        ziel = int(FREMDWERKSTAETTEN[ort]["ziel"])
        if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= ziel:
            return {"ok": False, "grund": "nicht_noetig"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        a = self.fremdreparatur_angebot(p["id"], ort, bauteil)
        if a["kosten_cent"] > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-a["kosten_cent"])
        p["reparatur_cent"] += a["kosten_cent"]
        self.zaehler["auftrag"] += 1
        wid = f"w{self.zaehler['auftrag']}"
        w = {"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": a["kosten_cent"],
             "rest_markttage": a["markttage"], "stunden": a["stunden"], "werkstatt": ort, "ziel": ziel}
        self._schreibe("fremdwerkstatt_beauftragt", {"auftrag": wid, "werkstatt": ort, "kosten_eur": eur(a["kosten_cent"]),
                                                    "dauer_tage": -(-a["markttage"] // self.faktor)})
        if a["markttage"] <= 0:
            self._werkstatt_fertig(w)
        else:
            self.werkstatt.append(w)
        return {"ok": True, "auftrag": wid, "kosten_cent": a["kosten_cent"], "markttage": a["markttage"]}

    def gebrauchtteil_angebot(self, fid: str, bauteil: str) -> dict | None:
        p = self._suche(self.bestand, fid)
        if p is None or bauteil not in GEBRAUCHTTEIL["bauteile"]:
            return None
        r = P.reparaturkosten(self._fahrzeug(p["fahrzeug"]), bauteil, "standard", "eigene_werkstatt", None, self.modell,
                              self.kanon)
        return {"kosten_cent": cent(r["teile_eur"] * GEBRAUCHTTEIL["teileanteil"] + r["arbeit_eur"]),
                "teile_cent": cent(r["teile_eur"] * GEBRAUCHTTEIL["teileanteil"]),
                "markttage": max(1, math.ceil(r["dauer_markttage"])), "stunden": max(1, math.ceil(r["stunden"]))}

    def _gebrauchtteil(self, b: dict) -> dict:
        """Gebrauchtteil vom Teilehof Grasnick, eingebaut in der eigenen Werkstatt. Ob es haelt, entscheidet sich
        beim Einbau (fester Seed je Auftrag)."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        bauteil = b.get("bauteil")
        if bauteil not in GEBRAUCHTTEIL["bauteile"]:
            return {"ok": False, "grund": "bauteil_nicht_hier"}
        if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= 2:
            return {"ok": False, "grund": "nicht_noetig"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        a = self.gebrauchtteil_angebot(p["id"], bauteil)
        if a["kosten_cent"] > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-a["kosten_cent"])
        p["reparatur_cent"] += a["kosten_cent"]
        self.zaehler["auftrag"] += 1
        wid = f"w{self.zaehler['auftrag']}"
        self.werkstatt.append({"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": a["kosten_cent"],
                               "rest_markttage": a["markttage"], "stunden": a["stunden"], "qualitaet": "gebrauchtteil"})
        self._schreibe("teil_bestellt", {"teil": "gebrauchtteil_" + bauteil, "bauteil": bauteil,
                                         "kosten_eur": eur(a["teile_cent"]), "lieferzeit_tage": 0,
                                         "herkunft": GEBRAUCHTTEIL["ort"]})
        self._schreibe("werkstattauftrag_erstellt", {
            "auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil, "qualitaetsstufe": "gebrauchtteil",
            "kosten_geplant_eur": eur(a["kosten_cent"]), "dauer_geplant_stunden": a["stunden"]})
        self._werkstatt_begonnen(wid)
        return {"ok": True, "auftrag": wid, "kosten_cent": a["kosten_cent"], "markttage": a["markttage"]}

    def marktbericht(self, ort: str) -> list[dict] | None:
        """Was man bei Nordkranz oder Lenkeit sieht (nur lesen): je Segment Marktindex in Hundertsteln, die
        benannten Ursachen und der Preis, zu dem dort ein Referenzauto steht."""
        cfg = MARKTORTE.get(ort)
        if cfg is None:
            return None
        tag = self._tag()
        aus = []
        for seg in cfg["segmente"]:
            idx = self.markt.index(seg, self.markttag)
            ref = P.Fahrzeug(segment=seg)
            preis = P.marktwert(ref, tag, self.markt, modell=self.modell, kanon=self.kanon)["inseratsniveau_eur"]
            faktor = cfg["faktor"] * (PREISKAMPF_FAKTOR if self.rivale_preiskampf and seg in cfg["preiskampf"] else 1.0)
            aus.append({"segment": seg, "index_hundertstel": int(math.floor(idx["wert"] * 100 + 0.5)),
                        "ursachen": list(idx["ursachen"]), "preis_cent": cent(preis * faktor)})
        return aus

    def _markt_beobachten(self, b: dict) -> dict:
        bericht = self.marktbericht(b.get("ort", ""))
        if bericht is None:
            return {"ok": False, "grund": "ort_unbekannt"}
        self._schreibe("marktbericht_gelesen", {"tag": self.spieltag, "segmente": [x["segment"] for x in bericht]})
        return {"ok": True, "bericht": bericht}

    def grosshandel_gebot_cent(self, fid: str) -> int:
        p = self._suche(self.bestand, fid)
        if p is None:
            return 0
        gh = self.modell["grosshandel"]
        mw = P.marktwert(self._fahrzeug(p["fahrzeug"]), self._tag(), self.markt, modell=self.modell,
                         kanon=self.kanon)["marktwert_eur"]
        return cent(max(0.0, mw * gh["gebot_anteil_am_marktwert"] - gh["abzug_fix_eur"]))

    def _an_grosshandel_befehl(self, b: dict) -> dict:
        """Abgabe an Export/Grosshandel am Speditionshof (K1 grosshandel): sofort Geld, sicher unter Marktwert."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        erloes = self.grosshandel_gebot_cent(p["id"])
        self._an_grosshandel(p)
        return {"ok": True, "erloes_cent": erloes}

    def _werkstatt_fertig(self, w: dict) -> None:
        p = self._suche(self.bestand, w["fahrzeug"])
        ziel = int(w.get("ziel", self.modell["reparatur"]["zielstufe_nach_reparatur"]))
        m = self._mitarbeiter(w.get("mitarbeiter"))
        if m is not None:
            ziel = self._mechaniker_fertig(w, m, p, ziel)
            if ziel < 0:
                return  # Nacharbeit: der Auftrag bleibt in der Werkstatt
        notloesung = w.get("qualitaet") == "notloesung"
        if w.get("qualitaet") == "gebrauchtteil":
            haelt = P._gleichverteilt(self.seed, "gebrauchtteil", w["id"]) < GEBRAUCHTTEIL["haelt"]
            notloesung = not haelt
        if notloesung:  # K10: haelt, aber nicht lange - Stufe 3 und eine Notloesung mehr am Fahrzeug
            ziel = 3
            p["fahrzeug"]["notloesungen"] = int(p["fahrzeug"].get("notloesungen", 0)) + 1
        p["fahrzeug"]["zustand"][w["bauteil"]] = ziel
        if w in self.werkstatt:
            self.werkstatt.remove(w)
        self._schreibe("werkstattauftrag_abgeschlossen", {
            "auftrag": w["id"], "fahrzeug": w["fahrzeug"], "kosten_eur": eur(w["kosten_cent"]),
            "dauer_stunden": w["stunden"], "zustand_nachher": ziel, "nacharbeit_noetig": notloesung})

    # ------------------------------------------------------------------ Immobilien-Engine (AP28)
    @staticmethod
    def _immobilien_neu() -> dict:
        return {"besitz": {}, "pacht": [], "hof_wert_cent": cent(AUSBAU["grundstueck_qm"] // 10 * HOF_EUR_QM)}

    def _grst(self) -> dict:
        """Grundstuecke im Spiel: die vier aus AP28, mit Schalter immobilienmarkt dazu die vom Markt (AP50), jedes ab
        seinem Spieltag; eines, das man schon besitzt oder pachtet, bleibt immer in der Liste."""
        if not self.konfig.get("immobilienmarkt", False):
            return GRUNDSTUECKE
        aus = dict(GRUNDSTUECKE)
        for gid, g in GRUNDSTUECKE_MARKT.items():
            if self.spieltag >= g["ab_spieltag"] or gid in self.immobilien["besitz"] or gid in self.immobilien["pacht"]:
                aus[gid] = g
        return aus

    def grundstueck_neuwert_cent(self, gid: str) -> int:
        g = self._grst()[gid]
        return cent(g["qm"] * g["eur_qm"] + g["gebaeude_eur"])

    def grundstueck_wert_cent(self, gid: str) -> int:
        b = self.immobilien["besitz"].get(gid)
        return b["wert_cent"] if b else self.grundstueck_neuwert_cent(gid)

    def grundbesitz_cent(self) -> int:
        return self.immobilien["hof_wert_cent"] + sum(b["wert_cent"] for b in self.immobilien["besitz"].values())

    def abstellplaetze(self) -> int:
        """Stellplaetze ausserhalb des Hofs: eigene, nicht verpachtete und gepachtete Flaechen."""
        n = 0
        for gid, g in self._grst().items():
            b = self.immobilien["besitz"].get(gid)
            if self.grundstueck_bebaut(gid):
                continue  # darauf steht jetzt ein eigener Standort mit eigenen Plaetzen (AP48)
            if (b and not b["verpachtet"]) or gid in self.immobilien["pacht"]:
                n += g["plaetze"]
        return n

    def pacht_monat_cent(self, gid: str, promille: int) -> int:
        return K.teile_gerundet(self.grundstueck_wert_cent(gid) * promille, 1000 * 12)

    def grundstueck_status(self, gid: str) -> str:
        b = self.immobilien["besitz"].get(gid)
        if b:
            return "verpachtet" if b["verpachtet"] else "eigen"
        return "gepachtet" if gid in self.immobilien["pacht"] else "frei"

    def _grundstueck(self, b: dict) -> dict:
        """Kaufen, verkaufen, pachten, Pacht beenden, verpachten oder Verpachtung beenden (AP28)."""
        if not self.konfig.get("immobilien", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        gid, aktion = b.get("grundstueck"), b.get("aktion")
        if gid not in self._grst():
            return {"ok": False, "grund": "grundstueck_unbekannt"}
        status = self.grundstueck_status(gid)
        im = self.immobilien
        if aktion == "kaufen":
            if status != "frei":
                return {"ok": False, "grund": "nicht_frei"}
            preis = self.grundstueck_neuwert_cent(gid)
            kosten = preis + K.teile_gerundet(preis * IMMO["kauf_nebenkosten_promille"], 1000)
            if kosten > self.kasse_cent:
                return {"ok": False, "grund": "liquiditaet"}
            self._buche(-kosten)
            im["besitz"][gid] = {"wert_cent": preis, "kaufpreis_cent": kosten, "verpachtet": False}
            qm = sum(self._grst()[x]["qm"] for x in im["besitz"]) + AUSBAU["grundstueck_qm"] // 10
            self._schreibe("grundstueck_zugekauft", {"flaeche_qm": self._grst()[gid]["qm"], "kosten_eur": eur(kosten),
                                                     "dauer_tage": 0, "neue_gesamtflaeche_qm": qm})
            return {"ok": True, "kosten_cent": kosten}
        if aktion in ("verkaufen", "verpachten") and self.grundstueck_bebaut(gid):
            return {"ok": False, "grund": "bebaut"}
        if aktion == "verkaufen":
            if status not in ("eigen", "verpachtet"):
                return {"ok": False, "grund": "nicht_eigen"}
            if self.hof_voll_ohne(gid):
                return {"ok": False, "grund": "abstellflaeche_belegt"}
            wert = im["besitz"][gid]["wert_cent"]
            erloes = wert - K.teile_gerundet(wert * IMMO["verkauf_promille"], 1000)
            self._buche(erloes)
            gewinn = erloes - im["besitz"].pop(gid)["kaufpreis_cent"]
            self._schreibe("grundstueck_verkauft", {"grundstueck": gid, "erloes_eur": eur(erloes), "gewinn_eur": eur(gewinn)})
            return {"ok": True, "erloes_cent": erloes}
        if aktion == "pachten":
            if status != "frei":
                return {"ok": False, "grund": "nicht_frei"}
            im["pacht"].append(gid)
            self._schreibe("pacht_vereinbart", {"grundstueck": gid, "richtung": "gepachtet",
                                                "monatlich_eur": eur(self.pacht_monat_cent(gid, IMMO["pacht_promille_jahr"]))})
            return {"ok": True}
        if aktion == "pacht_beenden":
            if status != "gepachtet":
                return {"ok": False, "grund": "nicht_gepachtet"}
            if self.hof_voll_ohne(gid):
                return {"ok": False, "grund": "abstellflaeche_belegt"}
            im["pacht"].remove(gid)
            self._schreibe("pacht_beendet", {"grundstueck": gid, "richtung": "gepachtet"})
            return {"ok": True}
        if aktion in ("verpachten", "verpachtung_beenden"):
            if status != ("eigen" if aktion == "verpachten" else "verpachtet"):
                return {"ok": False, "grund": "nicht_moeglich"}
            if aktion == "verpachten" and self.hof_voll_ohne(gid):
                return {"ok": False, "grund": "abstellflaeche_belegt"}
            im["besitz"][gid]["verpachtet"] = aktion == "verpachten"
            if aktion == "verpachten":
                self._schreibe("pacht_vereinbart", {"grundstueck": gid, "richtung": "verpachtet",
                                                    "monatlich_eur": eur(self.pacht_monat_cent(gid, IMMO["verpachtung_promille_jahr"]))})
            else:
                self._schreibe("pacht_beendet", {"grundstueck": gid, "richtung": "verpachtet"})
            return {"ok": True}
        return {"ok": False, "grund": "aktion_unbekannt"}

    def hof_voll_ohne(self, gid: str) -> bool:
        """Stuenden ohne die Abstellflaeche dieses Grundstuecks mehr Autos da, als Plaetze bleiben?"""
        grenze = self.stellplatz_grenze()
        weg = self._grst()[gid]["plaetze"] if self.grundstueck_status(gid) in ("eigen", "gepachtet") else 0
        return grenze is not None and self.am_hof() > grenze - weg

    def _immobilien_tag(self) -> None:
        im = self.immobilien
        monat = int(self.modell["zeit"]["markttage_je_marktmonat"])
        jahr = int(self.modell["zeit"]["markttage_je_marktjahr"])
        if self.markttag % monat == 0 and (im["pacht"] or any(b["verpachtet"] for b in im["besitz"].values())):
            zahlung = sum(self.pacht_monat_cent(g, IMMO["pacht_promille_jahr"]) for g in im["pacht"])
            einnahme = sum(self.pacht_monat_cent(g, IMMO["verpachtung_promille_jahr"])
                           for g, b in im["besitz"].items() if b["verpachtet"])
            self._buche(einnahme - zahlung)
            self._schreibe("pacht_abgerechnet", {"zahlung_eur": eur(zahlung), "einnahme_eur": eur(einnahme)})
        if self.markttag % jahr == 0:
            nr = self.markttag // jahr
            steuer = K.teile_gerundet(self.grundbesitz_cent() * IMMO["grundsteuer_promille_jahr"], 1000)
            self._buche(-steuer)
            self._schreibe("grundsteuer_gezahlt", {"betrag_eur": eur(steuer), "grundstuecke": len(im["besitz"]) + 1})
            lo, hi = IMMO["streuung_promille"]
            for gid in ["hof_dornegg"] + sorted(im["besitz"]):
                aenderung = IMMO["wert_promille_jahr"] + lo + int(P._gleichverteilt(self.seed, "boden", gid, nr) * (hi - lo + 1))
                if gid == "hof_dornegg":
                    im["hof_wert_cent"] = K.teile_gerundet(im["hof_wert_cent"] * (1000 + aenderung), 1000)
                    wert = im["hof_wert_cent"]
                else:
                    im["besitz"][gid]["wert_cent"] = K.teile_gerundet(im["besitz"][gid]["wert_cent"] * (1000 + aenderung), 1000)
                    wert = im["besitz"][gid]["wert_cent"]
                self._schreibe("grundstueck_bewertet", {"grundstueck": gid, "wert_eur": eur(wert),
                                                        "veraenderung_promille": aenderung})

    def immobilien_ansicht(self) -> dict:
        """Fuer das Immobilien-Fenster: je Grundstueck Status, Wert, Kaufpreis mit Nebenkosten, Pacht, Plaetze."""
        aus = {}
        for gid, g in self._grst().items():
            preis = self.grundstueck_neuwert_cent(gid)
            aus[gid] = {"status": self.grundstueck_status(gid), "wert_cent": self.grundstueck_wert_cent(gid),
                        "kaufpreis_cent": preis + K.teile_gerundet(preis * IMMO["kauf_nebenkosten_promille"], 1000),
                        "pacht_cent": self.pacht_monat_cent(gid, IMMO["pacht_promille_jahr"]),
                        "verpachtung_cent": self.pacht_monat_cent(gid, IMMO["verpachtung_promille_jahr"]),
                        "plaetze": g["plaetze"], "qm": g["qm"], "nutzung": g["nutzung"]}
        return {"grundstuecke": aus, "hof_wert_cent": self.immobilien["hof_wert_cent"],
                "grundbesitz_cent": self.grundbesitz_cent(), "abstellplaetze": self.abstellplaetze(),
                "beleihung_cent": K.teile_gerundet(self.grundbesitz_cent() * IMMO["beleihung_promille"], 1000)}

    # ------------------------------------------------------------------ Bau-Engine (AP26)
    @staticmethod
    def _ausbau_neu() -> dict:
        return {"fertig": ["start_geerbter_hof"], "baustellen": [], "grundstueck_qm10": AUSBAU["grundstueck_qm"]}

    def ausbau_summe(self, wirkung: str) -> int:
        return sum(AUSBAU["stufen"][s]["wirkung"][wirkung] for s in self.ausbau["fertig"])

    def freie_flaeche_qm10(self) -> int:
        """Grundstueck minus Grundflaeche der stehenden Gebaeude minus belegte Aussenflaeche (K10 ausbaustaende).
        Laufende Baustellen belegen ihre Flaeche schon."""
        belegt = list(self.ausbau["fertig"]) + [b["stufe"] for b in self.ausbau["baustellen"]]
        gebaeude = sum(g["flaeche_qm"] for g in AUSBAU["gebaeude"].values() if g["ab_stufe"] in belegt)
        aussen = sum(AUSBAU["stufen"][s]["aussen_qm"] for s in belegt)
        return self.ausbau["grundstueck_qm10"] - gebaeude - aussen

    def flaechenbedarf_qm10(self, stufe: str) -> int:
        d = AUSBAU["stufen"][stufe]
        neu = sum(g["flaeche_qm"] for g in AUSBAU["gebaeude"].values() if g["ab_stufe"] == stufe)
        return d["aussen_qm"] + neu - 10 * d["wirkung"]["grundstueck_qm"]

    def ausbau_status(self, stufe: str) -> str:
        """fertig, im_bau, moeglich oder der Grund, warum nicht (voraussetzung, baustellen_voll, kein_platz,
        liquiditaet). Nur lesen."""
        if stufe in self.ausbau["fertig"]:
            return "fertig"
        if any(b["stufe"] == stufe for b in self.ausbau["baustellen"]):
            return "im_bau"
        d = AUSBAU["stufen"][stufe]
        if any(v not in self.ausbau["fertig"] for v in d["voraussetzung"]):
            return "voraussetzung"
        if len(self.ausbau["baustellen"]) >= BAUSTELLEN_MAX:
            return "baustellen_voll"
        if self.flaechenbedarf_qm10(stufe) > self.freie_flaeche_qm10():
            return "kein_platz"
        if cent(d["kosten_eur"]) > self.kasse_cent:
            return "liquiditaet"
        return "moeglich"

    def _ausbauen(self, b: dict) -> dict:
        """Eine Ausbaustufe beauftragen (K10): bezahlt wird sofort, fertig ist sie nach ihrer Bauzeit in Spieltagen."""
        if not self.konfig.get("ausbau", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        stufe = b.get("stufe")
        if stufe not in AUSBAU["stufen"]:
            return {"ok": False, "grund": "stufe_unbekannt"}
        status = self.ausbau_status(stufe)
        if status == "kein_platz":
            self._schreibe("flaeche_erschoepft", {"freie_flaeche_qm": self.freie_flaeche_qm10() // 10,
                                                  "gewuenschte_stufe": stufe,
                                                  "alternativen": ["nachbargrundstueck_gekauft"]})
        if status != "moeglich":
            return {"ok": False, "grund": "schon_gebaut" if status in ("fertig", "im_bau") else status}
        d = AUSBAU["stufen"][stufe]
        kosten = cent(d["kosten_eur"])
        self._buche(-kosten)
        self.ausbau["baustellen"].append({"stufe": stufe, "rest_tage": max(1, d["dauer_tage"]), "kosten_cent": kosten})
        self._schreibe("ausbau_geplant", {"stufe": stufe, "kosten_eur": eur(kosten), "dauer_tage": d["dauer_tage"],
                                          "flaeche_qm": self.flaechenbedarf_qm10(stufe) // 10,
                                          "freie_flaeche_qm": self.freie_flaeche_qm10() // 10})
        return {"ok": True, "kosten_cent": kosten, "tage": max(1, d["dauer_tage"])}

    def _ausbau_tag(self) -> None:
        """Ein Spieltag Bauzeit fuer jede Baustelle, in Auftragsreihenfolge; fertige wirken ab sofort."""
        for b in list(self.ausbau["baustellen"]):
            b["rest_tage"] -= 1
            if b["rest_tage"] > 0:
                continue
            self.ausbau["baustellen"].remove(b)
            stufe = b["stufe"]
            self.ausbau["fertig"].append(stufe)
            d = AUSBAU["stufen"][stufe]
            self.ausbau["grundstueck_qm10"] += 10 * d["wirkung"]["grundstueck_qm"]
            if d["wirkung"]["grundstueck_qm"] and self.konfig.get("immobilien", False):
                self.immobilien["hof_wert_cent"] += cent(d["wirkung"]["grundstueck_qm"] * HOF_EUR_QM)
                self._schreibe("grundstueck_zugekauft", {
                    "flaeche_qm": d["wirkung"]["grundstueck_qm"], "kosten_eur": eur(b["kosten_cent"]),
                    "dauer_tage": d["dauer_tage"], "neue_gesamtflaeche_qm": self.ausbau["grundstueck_qm10"] // 10})
            grund = self.ausbau["grundstueck_qm10"]
            self._schreibe("ausbau_abgeschlossen", {
                "stufe": stufe, "kosten_eur": eur(b["kosten_cent"]), "dauer_tage": d["dauer_tage"],
                "belegte_flaeche_prozent": K.teile_gerundet((grund - self.freie_flaeche_qm10()) * 100, grund)})
            if d["wirkung"]["stellplaetze"] > 0:
                self._schreibe("stellplatz_gebaut", {"anzahl": d["wirkung"]["stellplaetze"],
                                                     "kosten_eur": eur(b["kosten_cent"]), "dauer_tage": d["dauer_tage"]})
            if d["wirkung"]["hebebuehnen"] > 0:
                self._schreibe("hebebuehne_gebaut", {"anzahl": d["wirkung"]["hebebuehnen"],
                                                     "kosten_eur": eur(b["kosten_cent"]), "dauer_tage": d["dauer_tage"]})

    def ausbau_ansicht(self) -> dict:
        """Fuer das Ausbau-Fenster: je Stufe der Status, dazu Flaeche, Stellplaetze, Hebebuehnen. Nur lesen."""
        return {"stufen": {s: self.ausbau_status(s) for s in AUSBAU["stufen"]},
                "baustellen": [dict(b) for b in self.ausbau["baustellen"]],
                "freie_flaeche_qm": self.freie_flaeche_qm10() // 10, "grundstueck_qm": self.ausbau["grundstueck_qm10"] // 10,
                "stellplaetze": self.ausbau_summe("stellplaetze"), "hebebuehnen": self.ausbau_summe("hebebuehnen"),
                "kundenstrom_prozent": self.ausbau_summe("kundenstrom_prozent")}

    # ------------------------------------------------------------------ Eigene Autohaeuser und Standort-Ausbau (AP48)
    @staticmethod
    def _standortbau_neu() -> dict:
        return {"eigen": {}, "stufen": {}, "im_bau": []}

    def grundstueck_bebaut(self, gid: str) -> bool:
        if not self.konfig.get("standortbau", False):
            return False
        sid = "eigen_" + gid
        return sid in self.standortbau["eigen"] or any(b["standort"] == sid for b in self.standortbau["im_bau"])

    def _standort(self, sid: str) -> dict:
        """Daten eines Standorts: K10-Zweigbetrieb oder eigenes Autohaus, dazu die fertigen Ausbaustufen."""
        if sid in STANDORTE:
            d = STANDORTE[sid]
        else:
            e = self.standortbau["eigen"][sid]
            d = {"stellplaetze": e["plaetze"], "nachfrage_promille": e["nachfrage_promille"],
                 "stellplatzkosten_zehntel": e["stellplatzkosten_zehntel"], "schwerpunkt": [], "region": e["region"]}
        fertig = self.standortbau["stufen"].get(sid, []) if self.konfig.get("standortbau", False) else []
        if fertig:
            d = dict(d)
            for st in fertig:
                d["stellplaetze"] = d["stellplaetze"] + STANDORTBAU["stufen"][st]["plaetze"]
                d["nachfrage_promille"] = d["nachfrage_promille"] + STANDORTBAU["stufen"][st]["nachfrage_promille"]
        return d

    def bauangebot(self, gid: str, typ: str) -> dict:
        """Was ein Bautyp auf diesem Grundstueck kostet und bringt (nur lesen; Fenster und Befehl rechnen gleich)."""
        g, t = self._grst()[gid], STANDORTBAU["bautypen"][typ]
        fix = cent(t["kosten_fix_eur"])
        if g["nutzung"] == "halle" and typ == "autohaus":
            fix -= K.teile_gerundet(fix * STANDORTBAU["umbau_halle_rabatt_promille"], 1000)
        region = GRUNDSTUECK_REGION[gid]
        return {"kosten_cent": fix + cent(g["qm"] * t["kosten_je_qm_eur"]), "dauer_tage": t["dauer_tage"],
                "plaetze": min(t["plaetze_max"], g["qm"] // t["qm_je_platz"]), "region": region,
                "nachfrage_promille": K.teile_gerundet(t["nachfrage_promille"]
                                                       * STANDORTBAU["region_nachfrage_promille"][region], 1000),
                "erlaubt": g["nutzung"] in t["nutzungen"]}

    def _standort_bauen(self, b: dict) -> dict:
        """Auf eigenem, nicht verpachtetem Grundstueck einen Verkaufsplatz oder ein Autohaus bauen."""
        if not self.konfig.get("standortbau", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        gid, typ = b.get("grundstueck"), b.get("typ")
        if gid not in self._grst():
            return {"ok": False, "grund": "grundstueck_unbekannt"}
        if typ not in STANDORTBAU["bautypen"]:
            return {"ok": False, "grund": "typ_unbekannt"}
        if self.grundstueck_status(gid) != "eigen":
            return {"ok": False, "grund": "nicht_eigen"}
        if self.grundstueck_bebaut(gid):
            return {"ok": False, "grund": "bebaut"}
        a = self.bauangebot(gid, typ)
        if not a["erlaubt"]:
            return {"ok": False, "grund": "nutzung_passt_nicht"}
        if a["kosten_cent"] > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-a["kosten_cent"])
        sid = "eigen_" + gid
        self.standortbau["im_bau"].append({"standort": sid, "grundstueck": gid, "typ": typ, "stufe": "",
                                           "rest_tage": max(1, a["dauer_tage"]), "kosten_cent": a["kosten_cent"]})
        self._schreibe("ausbau_geplant", {"stufe": typ, "kosten_eur": eur(a["kosten_cent"]), "dauer_tage": a["dauer_tage"],
                                          "flaeche_qm": self._grst()[gid]["qm"], "freie_flaeche_qm": 0})
        return {"ok": True, "standort": sid, "kosten_cent": a["kosten_cent"], "tage": max(1, a["dauer_tage"])}

    def standort_stufe_status(self, sid: str, stufe: str) -> str:
        if stufe in self.standortbau["stufen"].get(sid, []):
            return "fertig"
        if any(b["standort"] == sid for b in self.standortbau["im_bau"]):
            return "baustelle_laeuft"
        st = STANDORTBAU["stufen"][stufe]
        if any(v not in self.standortbau["stufen"].get(sid, []) for v in st["voraussetzung"]):
            return "voraussetzung"
        if cent(st["kosten_eur"]) > self.kasse_cent:
            return "liquiditaet"
        return "moeglich"

    def _standort_ausbauen(self, b: dict) -> dict:
        """Eine Ausbaustufe an einem offenen Standort (Zweigbetrieb oder eigenes Autohaus)."""
        if not self.konfig.get("standortbau", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        sid, stufe = b.get("standort"), b.get("stufe")
        if sid not in self.zweig["offen"]:
            return {"ok": False, "grund": "standort_unbekannt"}
        if stufe not in STANDORTBAU["stufen"]:
            return {"ok": False, "grund": "stufe_unbekannt"}
        status = self.standort_stufe_status(sid, stufe)
        if status != "moeglich":
            return {"ok": False, "grund": "schon_gebaut" if status == "fertig" else status}
        st = STANDORTBAU["stufen"][stufe]
        kosten = cent(st["kosten_eur"])
        self._buche(-kosten)
        self.standortbau["im_bau"].append({"standort": sid, "grundstueck": "", "typ": "", "stufe": stufe,
                                           "rest_tage": max(1, st["dauer_tage"]), "kosten_cent": kosten})
        self._schreibe("ausbau_geplant", {"stufe": stufe, "kosten_eur": eur(kosten), "dauer_tage": st["dauer_tage"],
                                          "flaeche_qm": 0, "freie_flaeche_qm": 0})
        return {"ok": True, "kosten_cent": kosten, "tage": max(1, st["dauer_tage"])}

    def _standortbau_tag(self) -> None:
        for b in list(self.standortbau["im_bau"]):
            b["rest_tage"] -= 1
            if b["rest_tage"] > 0:
                continue
            self.standortbau["im_bau"].remove(b)
            sid = b["standort"]
            if b["stufe"]:
                self.standortbau["stufen"].setdefault(sid, []).append(b["stufe"])
                self._schreibe("ausbau_abgeschlossen", {"stufe": b["stufe"], "kosten_eur": eur(b["kosten_cent"]),
                                                        "dauer_tage": STANDORTBAU["stufen"][b["stufe"]]["dauer_tage"],
                                                        "sichtbare_veraenderung": sid, "belegte_flaeche_prozent": 0})
                continue
            a = self.bauangebot(b["grundstueck"], b["typ"])
            t = STANDORTBAU["bautypen"][b["typ"]]
            self.standortbau["eigen"][sid] = {"grundstueck": b["grundstueck"], "typ": b["typ"], "plaetze": a["plaetze"],
                                              "nachfrage_promille": a["nachfrage_promille"],
                                              "stellplatzkosten_zehntel": t["stellplatzkosten_zehntel"],
                                              "region": a["region"], "eroeffnet": self.spieltag}
            self.zweig["offen"].append(sid)
            if self.konfig.get("mitarbeiter", False):
                self._hofleitung_einsetzen(sid)
            self._schreibe("zweigbetrieb_eroeffnet", {"ort": sid, "region": a["region"], "kosten_eur": eur(b["kosten_cent"]),
                                                      "hofleitung": "hofleitung"})

    def standortbau_ansicht(self) -> dict:
        """Fuer das Fenster Bauen: eigene Grundstuecke mit den Bautypen, offene Standorte mit Stufen, Baustellen."""
        bauland = []
        for gid in self._grst():
            if self.grundstueck_status(gid) != "eigen" or self.grundstueck_bebaut(gid):
                continue
            bauland.append({"grundstueck": gid, "typen": {t: self.bauangebot(gid, t) for t in STANDORTBAU["bautypen"]}})
        standorte = []
        for sid in self.zweig["offen"]:
            d = self._standort(sid)
            standorte.append({"standort": sid, "stellplaetze": d["stellplaetze"], "belegt": self.belegt(sid),
                              "nachfrage_promille": d["nachfrage_promille"], "region": d["region"],
                              "eigen": sid in self.standortbau["eigen"],
                              "stufen": {st: self.standort_stufe_status(sid, st) for st in STANDORTBAU["stufen"]}})
        return {"bauland": bauland, "standorte": standorte,
                "im_bau": [{k: x[k] for k in ("standort", "typ", "stufe", "rest_tage")} for x in self.standortbau["im_bau"]]}

    # ------------------------------------------------------------------ Zweigbetriebe (AP29)
    @staticmethod
    def _zweig_neu() -> dict:
        return {"offen": [], "im_bau": []}

    def _standort_satz(self, p: dict, satz: int) -> int:
        """Standkosten je Markttag im Zweigbetrieb: nach dessen Stellplatzkosten im Verhaeltnis zum Hof."""
        if not p.get("standort"):
            return satz
        return K.teile_gerundet(satz * self._standort(p["standort"])["stellplatzkosten_zehntel"], HOF_STELLPLATZKOSTEN_ZEHNTEL)

    def belegt(self, standort: str) -> int:
        return sum(1 for p in self.bestand if p.get("standort") == standort)

    def zweig_status(self, sid: str) -> str:
        """offen, im_bau, moeglich oder der Grund, warum nicht (voraussetzung, baustelle_laeuft, liquiditaet)."""
        z = self.zweig
        if sid in z["offen"]:
            return "offen"
        if any(b["standort"] == sid for b in z["im_bau"]):
            return "im_bau"
        d = STANDORTE[sid]
        if self.konfig.get("rangaufstieg", False) and self.rang_index() + 1 < d["ab_stufe"]:
            return "rang_zu_niedrig"
        if any(v not in self.ausbau["fertig"] and v not in z["offen"] for v in d["voraussetzung"]):
            return "voraussetzung"
        if z["im_bau"]:
            return "baustelle_laeuft"
        if cent(d["kosten_eur"]) > self.kasse_cent:
            return "liquiditaet"
        return "moeglich"

    def _zweigbetrieb(self, b: dict) -> dict:
        """Einen Zweigbetrieb bauen lassen (K10 standorte): bezahlt wird sofort, eroeffnet nach der Bauzeit."""
        if not self.konfig.get("zweigbetriebe", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        sid = b.get("standort")
        if sid not in STANDORTE:
            return {"ok": False, "grund": "standort_unbekannt"}
        status = self.zweig_status(sid)
        if status != "moeglich":
            return {"ok": False, "grund": "schon_gebaut" if status in ("offen", "im_bau") else status}
        d = STANDORTE[sid]
        kosten = cent(d["kosten_eur"])
        self._buche(-kosten)
        self.zweig["im_bau"].append({"standort": sid, "rest_tage": max(1, d["dauer_tage"]), "kosten_cent": kosten})
        self._schreibe("ausbau_geplant", {"stufe": sid, "kosten_eur": eur(kosten), "dauer_tage": d["dauer_tage"],
                                          "flaeche_qm": 0, "freie_flaeche_qm": self.freie_flaeche_qm10() // 10})
        return {"ok": True, "kosten_cent": kosten, "tage": max(1, d["dauer_tage"])}

    def _zweig_tag(self) -> None:
        for b in list(self.zweig["im_bau"]):
            b["rest_tage"] -= 1
            if b["rest_tage"] > 0:
                continue
            self.zweig["im_bau"].remove(b)
            self.zweig["offen"].append(b["standort"])
            if self.konfig.get("mitarbeiter", False):
                self._hofleitung_einsetzen(b["standort"])
            self._schreibe("zweigbetrieb_eroeffnet", {"ort": b["standort"], "region": STANDORTE[b["standort"]]["region"],
                                                      "kosten_eur": eur(b["kosten_cent"]), "hofleitung": "hofleitung"})

    def _zweig_monat(self) -> None:
        monat = int(self.modell["zeit"]["markttage_je_marktmonat"])
        if self.markttag % monat != 0 or not self.zweig["offen"]:
            return
        kosten = cent(HOFLEITUNG_EUR_MONAT) * len(self.zweig["offen"])
        self._buche(-kosten)
        self._schreibe("zweigbetrieb_abgerechnet", {"standorte": len(self.zweig["offen"]), "kosten_eur": eur(kosten),
                                                    "fahrzeuge": sum(1 for p in self.bestand if p.get("standort"))})

    def _ueberstellen(self, b: dict) -> dict:
        """Ein Auto zwischen Hof und Zweigbetrieb umstellen. selbst: der Spieler ist es in der Welt selbst gefahren."""
        if not self.konfig.get("zweigbetriebe", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        ziel = b.get("standort")
        if ziel != "hof" and ziel not in self.zweig["offen"]:
            return {"ok": False, "grund": "standort_unbekannt"}
        von = p.get("standort") or "hof"
        if von == ziel:
            return {"ok": False, "grund": "schon_dort"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        if ziel == "hof" and self.hof_voll():
            return {"ok": False, "grund": "hof_voll"}
        if ziel != "hof" and self.belegt(ziel) >= self._standort(ziel)["stellplaetze"]:
            return {"ok": False, "grund": "standort_voll"}
        kosten = 0 if b.get("selbst") or self.haendlerkennzeichen_gilt() else cent(UEBERFUEHRUNG_EUR)
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten  # zaehlt zu den Aufwendungen des Fahrzeugs wie HU und Aufbereitung
        if ziel == "hof":
            del p["standort"]
        else:
            p["standort"] = ziel
        self._schreibe("fahrzeug_ueberstellt", {"fahrzeug": p["id"], "von": von, "nach": ziel, "kosten_eur": eur(kosten)})
        return {"ok": True, "kosten_cent": kosten}

    def zweig_ansicht(self) -> dict:
        """Fuer das Zweigbetrieb-Fenster: je Standort Status, Plaetze, Belegung, Nachfrage, Kosten. Nur lesen."""
        aus = {}
        for sid, d in STANDORTE.items():
            bau = next((x for x in self.zweig["im_bau"] if x["standort"] == sid), None)
            aus[sid] = {"status": self.zweig_status(sid), "stellplaetze": d["stellplaetze"], "belegt": self.belegt(sid),
                        "nachfrage_promille": d["nachfrage_promille"], "schwerpunkt": list(d["schwerpunkt"]),
                        "stellplatzkosten_zehntel": d["stellplatzkosten_zehntel"], "kosten_cent": cent(d["kosten_eur"]),
                        "dauer_tage": d["dauer_tage"], "voraussetzung": list(d["voraussetzung"]),
                        "rest_tage": bau["rest_tage"] if bau else 0}
        return {"standorte": aus, "hofleitung_cent": cent(HOFLEITUNG_EUR_MONAT) * len(self.zweig["offen"]),
                "am_hof": self.am_hof()}

    # ------------------------------------------------------------------ Haendlerrang als Fortschritt (AP35)
    def vermoegen_cent(self) -> int:
        """Eigenkapital wie im Abendbericht: Kasse minus Kredit plus Marktwert des Bestands."""
        tagwert = self._tag()
        return self.kasse_cent - self.kreditschuld_cent() + sum(
            cent(P.marktwert(self._fahrzeug(p["fahrzeug"]), tagwert, self.markt, modell=self.modell,
                             kanon=self.kanon)["marktwert_eur"]) for p in self.bestand)

    def rang_index(self) -> int:
        stufen = self.modell["fortschritt_referenz"]["stufen"]
        return next((i for i, s in enumerate(stufen) if s["id"] == self.konfig["haendlerrang"]), 0)

    def rang_frei(self, freischaltung: str) -> bool:
        """Ist eine Freischaltung aus daten/fortschritt.json schon erreicht? Ohne Rang-Engine immer."""
        if not self.konfig.get("rangaufstieg", False):
            return True
        stufen = self.modell["fortschritt_referenz"]["stufen"]
        ziel = FORTSCHRITT["freischaltungen"][freischaltung]
        return self.rang_index() >= next(i for i, s in enumerate(stufen) if s["id"] == ziel)

    def rang_ansicht(self) -> dict:
        """Jetziger Rang, naechster Rang und jeder Nachweis mit Ist, Soll und erfuellt. Nur lesen."""
        stufen = self.modell["fortschritt_referenz"]["stufen"]
        i = self.rang_index()
        aus = {"rang": stufen[i]["id"], "naechster": "", "nachweise": []}
        if i + 1 >= len(stufen):
            return aus
        jetzt, ziel = stufen[i], stufen[i + 1]
        aus["naechster"] = ziel["id"]
        nachweise = [("eigenkapital_cent", self.vermoegen_cent(), cent(jetzt["aufstieg_bei_eigenkapital_eur"])),
                     ("verkaeufe", len(self.verkauft), FORTSCHRITT["verkaeufe"][ziel["id"]]),
                     ("ruf", self.ruf_kaeufer, FORTSCHRITT["ruf_min"])]
        if self.konfig.get("ausbau", False):
            nachweise.append(("stellplaetze", int(self.stellplatz_grenze()), int(ziel["stellplaetze"])))
            nachweise.append(("hebebuehnen", self.ausbau_summe("hebebuehnen"), int(ziel["hebebuehnen"])))
        if self.konfig.get("mitarbeiter", False):
            leute = sum(1 for m in self.personal["stellen"] if m["rolle"] != "hofleitung")
            nachweise.append(("personal", leute, len(jetzt["mitarbeiter"])))
        if self.konfig.get("zweigbetriebe", False):
            nachweise.append(("standorte", 1 + len(self.zweig["offen"]), int(jetzt["standorte"])))
        if self.konfig.get("markenvertrag", False) and ziel["id"] == "vertragspartner":
            nachweise.append(("markenvertrag", 1 if self.marke["vertrag"] else 0, 1))
        aus["nachweise"] = [{"id": n, "ist": ist, "soll": soll, "erfuellt": ist >= soll} for n, ist, soll in nachweise]
        return aus

    def _rang_pruefen(self) -> None:
        """Je Spieltag: sind alle Nachweise fuer den naechsten Rang erfuellt, steigt der Betrieb auf. Der Rang
        gilt dann fuer Fixkosten, Kundenstrom und Wettbewerb (K1) und schaltet frei, was an ihm haengt."""
        a = self.rang_ansicht()
        if not a["naechster"] or not all(n["erfuellt"] for n in a["nachweise"]):
            return
        neu = a["naechster"]
        self.konfig["haendlerrang"] = neu
        stufe = self.rang_index() + 1
        oeffnet = sorted([k for k, v in FORTSCHRITT["freischaltungen"].items() if v == neu]
                         + [sid for sid, d in STANDORTE.items() if d["ab_stufe"] == stufe])
        self._schreibe("haendlerrang_erreicht", {"rang": neu, "nachweise": [n["id"] for n in a["nachweise"]],
                                                 "oeffnet": oeffnet, "tag": self.spieltag})


    # ------------------------------------------------------------------ Rivalen-Autohaeuser (AP38)
    @staticmethod
    def _rivalen_neu() -> dict:
        return {"aktion_bis": {}, "pause_bis": {}, "weggekauft": {}, "angebote": [], "angeboten": [], "zaehler": 0}

    @staticmethod
    def _rivale(rid: str) -> dict:
        return next(r for r in RIVALEN["rivalen"] if r["id"] == rid)

    def _rivalen_tag(self) -> None:
        """Je Spieltag: montags kauft jeder Rivale ein echtes Schnaeppchen weg, Preisaktion als Antwort auf gute
        Verkaeufe des Spielers in seinen Segmenten, Ankaufangebote fuer Langsteher."""
        rv = self.rivalen
        montag = self.ist_ruhetag(self.spieltag - 1) and not self.ist_ruhetag()
        for r in RIVALEN["rivalen"]:
            rid = r["id"]
            if montag:
                beste = None
                for a in sorted(self.angebote, key=lambda x: _nummer(x["id"])):
                    if a["fahrzeug"]["segment"] not in r["segmente"] or a.get("pruefauftrag") or a.get("besucht") \
                            or a.get("betrug") in ("fake_inserat_vorkasse", "papiere_gefaelscht"):
                        continue
                    if a["forderung_cent"] * 1000 > a["marktwert_cent"] * (1000 - r["einkauf_marge_promille"]):
                        continue
                    if beste is None or a["forderung_cent"] * beste["marktwert_cent"] < beste["forderung_cent"] * a["marktwert_cent"]:
                        beste = a
                if beste is not None:
                    self.angebote.remove(beste)
                    rv["weggekauft"][rid] = rv["weggekauft"].get(rid, 0) + 1
                    self._schreibe("rivale_aufgetreten", {"person": r["person"] or rid, "anlass": "weggekauft",
                                                          "fahrzeug": beste["id"], "wirkung": "angebot_weg"})
            fenster = r["preisaktion_fenster_spieltage"] * self.faktor
            verkauft = sum(1 for (seg, _reg), tage in sorted(self.markt.eigene_verkaeufe.items()) if seg in r["segmente"]
                           for t in tage if t > self.markttag - fenster)
            if verkauft >= r["preisaktion_ab_verkaeufen"] and self.markttag >= rv["pause_bis"].get(rid, 0):
                ende = self.markttag + r["preisaktion_spieltage"] * self.faktor
                rv["aktion_bis"][rid] = ende
                rv["pause_bis"][rid] = ende + r["pause_spieltage"] * self.faktor
                self._schreibe("rivale_aufgetreten", {"person": r["person"] or rid, "anlass": "preisaktion", "fahrzeug": "",
                                                      "wirkung": "nachfrage_minus"})
        rv["angebote"] = [x for x in rv["angebote"] if x["bis_markttag"] >= self.markttag]
        ank = RIVALEN["ankauf"]
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p["id"] in rv["angeboten"] or p.get("standort") or p.get("lager") or self._blockiert(p) \
                    or self.markttag - p["eingang_markttag"] < ank["ab_standzeit_markttage"]:
                continue
            r = next((r for r in RIVALEN["rivalen"] if p["fahrzeug"]["segment"] in r["segmente"]), None)
            if r is None:
                continue
            rv["zaehler"] += 1
            preis = K.teile_gerundet(self.grosshandel_gebot_cent(p["id"]) * ank["aufschlag_auf_grosshandel_promille"], 1000)
            rv["angebote"].append({"id": f"v{rv['zaehler']}", "rivale": r["id"], "fahrzeug": p["id"], "preis_cent": preis,
                                   "bis_markttag": self.markttag + ank["gilt_spieltage"] * self.faktor})
            rv["angeboten"].append(p["id"])
            self._schreibe("rivalenangebot_erhalten", {"person": r["person"] or r["id"], "art": "ankauf",
                                                       "betrag_eur": eur(preis), "bedingungen": [p["id"]]})

    def rivalen_promille(self, segment: str) -> int:
        """Wirkung laufender Preisaktionen auf die eigene Kundschaft in einem Segment (1000 = keine)."""
        wert = 1000
        for r in RIVALEN["rivalen"]:
            if segment in r["segmente"] and self.markttag < self.rivalen["aktion_bis"].get(r["id"], 0):
                wert = wert * r["preisaktion_promille"] // 1000
        return wert

    def _rivalenangebot(self, b: dict) -> dict:
        if not self.konfig.get("rivalen", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        rv = self.rivalen
        x = self._suche(rv["angebote"], b.get("angebot"))
        if x is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        rv["angebote"].remove(x)
        r = self._rivale(x["rivale"])
        p = self._suche(self.bestand, x["fahrzeug"])
        if not b.get("annehmen", True):
            self._schreibe("rivalenangebot_abgelehnt", {"person": r["person"] or r["id"], "fahrzeug": x["fahrzeug"]})
            return {"ok": True}
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        self._buche(x["preis_cent"])
        self.bestand.remove(p)
        self._schreibe("rivalenankauf_angenommen", {"person": r["person"] or r["id"], "fahrzeug": p["id"],
                                                    "erloes_eur": eur(x["preis_cent"]),
                                                    "verlust_eur": eur(p["ek_cent"] + p["reparatur_cent"] - x["preis_cent"])})
        return {"ok": True, "erloes_cent": x["preis_cent"]}

    def rivalen_ansicht(self) -> dict:
        rv = self.rivalen
        rivalen = []
        for r in RIVALEN["rivalen"]:
            bis = rv["aktion_bis"].get(r["id"], 0)
            rivalen.append({"id": r["id"], "name": r["name"], "person": r["person"], "segmente": list(r["segmente"]),
                            "aktion_bis_tag": bis // self.faktor + 1 if self.markttag < bis else 0,
                            "weggekauft": rv["weggekauft"].get(r["id"], 0)})
        return {"rivalen": rivalen, "angebote": [dict(x) for x in rv["angebote"]]}


    # ------------------------------------------------------------------ Saison und Marktwellen (AP37)
    def lagerplaetze(self) -> int:
        return int(self.modell["winterlager"]["plaetze_je_rang"][self.konfig["haendlerrang"]])

    def _einlagern(self, b: dict) -> dict:
        """Winterlager (K1 winterlager): abgemeldet, nicht inseriert, ausserhalb des Hofs; Kosten in Spielzeit."""
        if not self.konfig.get("saisonplanung", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        if p.get("lager"):
            return {"ok": False, "grund": "schon_eingelagert"}
        if p.get("standort"):
            return {"ok": False, "grund": "nicht_am_hof"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        if sum(1 for q in self.bestand if q.get("lager")) >= self.lagerplaetze():
            return {"ok": False, "grund": "lager_voll"}
        kosten = cent(self.modell["winterlager"]["ein_und_auslagern_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        p["inserat_cent"] = None
        p["lager"] = {"seit_spieltag": self.spieltag, "kosten_cent": 0}
        self._schreibe("fahrzeug_eingelagert", {"fahrzeug": p["id"], "einkaufspreis_eur": eur(p["ek_cent"]),
                                                "geplante_spieltage": int(self.modell["winterlager"]["mindestdauer_spieltage"])})
        if self.konfig.get("nebenquest_ereignisse", False):
            self._schreibe("fahrzeug_umgestellt", {"fahrzeug": p["id"], "von_ort": "hof", "nach_ort": "winterlager"})
        return {"ok": True, "kosten_cent": kosten}

    def _auslagern(self, b: dict) -> dict:
        if not self.konfig.get("saisonplanung", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None or not p.get("lager"):
            return {"ok": False, "grund": "nicht_eingelagert"}
        if self.spieltag - p["lager"]["seit_spieltag"] < int(self.modell["winterlager"]["mindestdauer_spieltage"]):
            return {"ok": False, "grund": "mindestdauer"}
        if self.hof_voll():
            return {"ok": False, "grund": "hof_voll"}
        lager = p.pop("lager")
        self._schreibe("fahrzeug_ausgelagert", {"fahrzeug": p["id"], "spieltage_im_lager": self.spieltag - lager["seit_spieltag"],
                                                "lagerkosten_eur": eur(lager["kosten_cent"])})
        if self.konfig.get("nebenquest_ereignisse", False):
            self._schreibe("fahrzeug_umgestellt", {"fahrzeug": p["id"], "von_ort": "winterlager", "nach_ort": "hof"})
        return {"ok": True}

    def _lager_tag(self) -> None:
        """Je Spieltag: Lagerplatz und Zins auf den Einkaufspreis (K1 winterlager, Spielzeit)."""
        cfg = self.modell["winterlager"]
        summe, anzahl = 0, 0
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if not p.get("lager"):
                continue
            satz = cent(cfg["lagerplatz_eur_je_spieltag"]) + K.teile_gerundet(
                p["ek_cent"] * int(round(cfg["zins_jahr_auf_einkaufspreis"] * 1000)),
                1000 * int(self.modell["zeit"]["spieltage_je_jahr"]))
            self._buche(-satz)
            p["standkosten_cent"] += satz
            p["lager"]["kosten_cent"] += satz
            summe += satz
            anzahl += 1
        if anzahl:
            self._schreibe("lagerkosten_verbucht", {"fahrzeuge": anzahl, "betrag_eur": eur(summe)})

    def _marktwellen_tag(self) -> None:
        """Neue und auslaufende Marktursachen als Meldung (die Preiswirkung rechnet der Markt ohnehin, K1 marktindex)."""
        heute = {(u["id"], u["start"]) for u in self.markt.aktive_ursachen(self.markttag)}
        gestern = {(u["id"], u["start"]) for u in self.markt.aktive_ursachen(self.markttag - self.faktor)}
        for uid, start in sorted(heute - gestern):
            u = next(x for x in self.markt.aktive_ursachen(self.markttag) if x["id"] == uid and x["start"] == start)
            self._schreibe("marktlage_geaendert", {"ursache": uid, "beginn": True, "betrifft": sorted(u["wirkung"]),
                                                   "bis_tag": u["ende"] // self.faktor + 1})
        for uid, start in sorted(gestern - heute):
            self._schreibe("marktlage_geaendert", {"ursache": uid, "beginn": False, "betrifft": [], "bis_tag": 0})

    def marktkalender(self) -> dict:
        """Saisonfaktor je Segment fuer die naechsten zwoelf Monate und der heutige Marktindex mit Ursachen, in Promille
        (gerundet, weil cos je Plattform in der letzten Stelle abweicht). Nur lesen."""
        tag = self._tag()
        monate = [(tag.monat - 1 + i) % 12 + 1 for i in range(12)]
        segmente = {}
        for seg in sorted(self.kanon["segmente"]):
            segmente[seg] = {"saison_promille": [math.floor(P.saisonfaktor(seg, m, self.modell) * 1000 + 0.5) for m in monate],
                             "index_promille": math.floor(self.markt.index(seg, self.markttag)["wert"] * 1000 + 0.5)}
        ursachen = [{"id": u["id"], "betrifft": sorted(u["wirkung"]), "bis_tag": u["ende"] // self.faktor + 1}
                    for u in self.markt.aktive_ursachen(self.markttag)]
        lager = [{"id": p["id"], "seit_tag": p["lager"]["seit_spieltag"]} for p in sorted(self.bestand, key=lambda x: _nummer(x["id"]))
                 if p.get("lager")]
        return {"monate": monate, "segmente": segmente, "ursachen": ursachen, "lager": lager,
                "lagerplaetze": self.lagerplaetze()}


    # ------------------------------------------------------------------ Markenvertrag (AP36)
    @staticmethod
    def _marke_neu() -> dict:
        return {"vertrag": "", "seit": 0, "kontingent": [], "zaehler": 0, "verkauft_je_marke": {}, "quartal_verkauft": 0,
                "quartal_umsatz_cent": 0, "abmahnungen": 0, "bonus_cent": 0}

    def markenvertrag_status(self, marke: str) -> str:
        """moeglich oder der Grund, warum nicht (rang_zu_niedrig, zu_wenig_markenverkaeufe, schon_vertrag, liquiditaet)."""
        mv = self.marke
        if mv["vertrag"]:
            return "vertrag" if mv["vertrag"] == marke else "schon_vertrag"
        if not self.rang_frei("markenvertrag"):
            return "rang_zu_niedrig"
        if mv["verkauft_je_marke"].get(marke, 0) < MARKENVERTRAG["markenverkaeufe_min"]:
            return "zu_wenig_markenverkaeufe"
        if cent(MARKENVERTRAG["einstieg_eur"]) > self.kasse_cent:
            return "liquiditaet"
        return "moeglich"

    def _markenvertrag(self, b: dict) -> dict:
        if not self.konfig.get("markenvertrag", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        marke = b.get("marke")
        if marke not in self.kanon["marken"]:
            return {"ok": False, "grund": "marke_unbekannt"}
        if b.get("kuendigen"):
            if self.marke["vertrag"] != marke:
                return {"ok": False, "grund": "kein_vertrag"}
            self._marke_beenden("inhaber")
            return {"ok": True}
        status = self.markenvertrag_status(marke)
        if status != "moeglich":
            return {"ok": False, "grund": status}
        kosten = cent(MARKENVERTRAG["einstieg_eur"])
        self._buche(-kosten)
        mv = self.marke
        mv.update(vertrag=marke, seit=self.markttag, quartal_verkauft=0, quartal_umsatz_cent=0, abmahnungen=0)
        self._schreibe("markenvertrag_geschlossen", {"marke": marke, "kosten_eur": eur(kosten),
                                                     "quartalsziel": MARKENVERTRAG["quartalsziel"]})
        self._kontingent_zuteilen()
        return {"ok": True, "kosten_cent": kosten}

    def _marke_beenden(self, grund: str) -> None:
        mv = self.marke
        self._schreibe("markenvertrag_beendet", {"marke": mv["vertrag"], "grund": grund})
        mv.update(vertrag="", kontingent=[], quartal_verkauft=0, quartal_umsatz_cent=0, abmahnungen=0)

    def _kontingent_zuteilen(self) -> None:
        """Neuwagen-Kontingent des Marktmonats: Tageszulassungen der Marke zum Haendlerpreis (Marktwert minus Rabatt)."""
        mv = self.marke
        tag = self._tag()
        segmente = self.kanon["marken"][mv["vertrag"]]["segmente"]
        mv["kontingent"] = []
        for i in range(MARKENVERTRAG["kontingent_je_marktmonat"]):
            mv["zaehler"] += 1
            nid = f"n{mv['zaehler']}"
            nr = MARKENVERTRAG["nummer"] + mv["zaehler"]
            seg = segmente[int(K.zufall(self.seed, "neuwagen", nid, self.markttag, 0) * len(segmente))]
            f = P.erzeuge_angebot(self.seed + "|neuwagen", nr, tag, self.konfig["region"], self.modell, self.kanon,
                                  segment=seg)
            f.marke, f.alter_jahre, f.km, f.vorbesitzer, f.hu_gueltig, f.scheckheft = mv["vertrag"], 0.1, 20, 0, True, True
            f.zustand = {bt: 1 for bt in P.STANDARDZUSTAND}
            f.unfall, f.unfall_reparaturkosten_eur, f.historienluecken = "keine", 0.0, 0
            f.tacho_manipuliert, f.km_echt, f.wasserschaden, f.einkaufsquelle = False, None, False, "haendlerkollege"
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            preis = K.teile_gerundet(cent(mw) * (1000 - MARKENVERTRAG["haendlerrabatt_promille"]), 1000)
            mv["kontingent"].append({"id": nid, "fahrzeug": vars(f), "preis_cent": preis, "marktwert_cent": cent(mw)})
        self._schreibe("neuwagen_zugeteilt", {"marke": mv["vertrag"], "anzahl": len(mv["kontingent"]),
                                              "preise_eur": [eur(x["preis_cent"]) for x in mv["kontingent"]]})

    def _neuwagen_kaufen(self, b: dict) -> dict:
        if not self.konfig.get("markenvertrag", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        x = self._suche(self.marke["kontingent"], b.get("auto"))
        if x is None:
            return {"ok": False, "grund": "auto_unbekannt"}
        if x["preis_cent"] > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if self.hof_voll():
            return {"ok": False, "grund": "hof_voll"}
        self._buche(-x["preis_cent"])
        self.marke["kontingent"].remove(x)
        self._wochenbuch["einkaeufe"] += 1
        self.zaehler["fahrzeug"] += 1
        fid = f"f{self.zaehler['fahrzeug']}"
        f = dict(x["fahrzeug"], einkaufspreis_eur=x["preis_cent"] / 100.0, kanaele=list(self.konfig["kanaele"]),
                 fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
        self._ohne_inserat(f)
        self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": x["preis_cent"], "reparatur_cent": 0,
                             "standkosten_cent": 0, "eingang_markttag": self.markttag, "inserat_cent": None,
                             "angebot": x["id"], "_woche": 0, "neuwagen": True})
        self.markt.melde_kauf(f["segment"], self.markttag)
        self._schreibe("neuwagen_uebernommen", {"fahrzeug": fid, "marke": f["marke"], "preis_eur": eur(x["preis_cent"])})
        return {"ok": True, "fahrzeug": fid}

    def _marke_verkauf(self, p: dict, f: P.Fahrzeug, vk: int) -> None:
        mv = self.marke
        mv["verkauft_je_marke"][f.marke] = mv["verkauft_je_marke"].get(f.marke, 0) + 1
        if mv["vertrag"] and p.get("neuwagen") and f.marke == mv["vertrag"]:
            mv["quartal_verkauft"] += 1
            mv["quartal_umsatz_cent"] += vk

    def _marke_tag(self) -> None:
        """Je Marktmonat CI-Gebuehr und neues Kontingent; je Marktquartal Zielabrechnung mit Bonus oder Abmahnung."""
        mv = self.marke
        if not mv["vertrag"]:
            return
        monat = int(self.modell["zeit"]["markttage_je_marktmonat"])
        if self.markttag % monat != 0 or self.markttag == mv["seit"]:
            return
        gebuehr = cent(MARKENVERTRAG["ci_gebuehr_eur_monat"])
        self._buche(-gebuehr)
        self._schreibe("markengebuehr_gezahlt", {"marke": mv["vertrag"], "betrag_eur": eur(gebuehr)})
        if self.markttag % (monat * MARKENVERTRAG["quartal_marktmonate"]) == 0:
            if mv["quartal_verkauft"] >= MARKENVERTRAG["quartalsziel"]:
                bonus = K.teile_gerundet(mv["quartal_umsatz_cent"] * MARKENVERTRAG["bonus_promille"], 1000)
                self._buche(bonus)
                mv["bonus_cent"] += bonus
                mv["abmahnungen"] = 0
                self._schreibe("markenbonus_abgerechnet", {"marke": mv["vertrag"], "verkauft": mv["quartal_verkauft"],
                                                           "ziel": MARKENVERTRAG["quartalsziel"], "bonus_eur": eur(bonus)})
            else:
                mv["abmahnungen"] += 1
                self._schreibe("markenziel_verfehlt", {"marke": mv["vertrag"], "verkauft": mv["quartal_verkauft"],
                                                       "ziel": MARKENVERTRAG["quartalsziel"],
                                                       "abmahnungen": mv["abmahnungen"]})
            mv["quartal_verkauft"], mv["quartal_umsatz_cent"] = 0, 0
            if mv["abmahnungen"] >= MARKENVERTRAG["abmahnungen_bis_ende"]:
                self._marke_beenden("ziel_verfehlt")
                return
        self._kontingent_zuteilen()

    def marke_ansicht(self) -> dict:
        mv = self.marke
        marken = {m: {"status": self.markenvertrag_status(m), "verkauft": mv["verkauft_je_marke"].get(m, 0)}
                  for m in sorted(self.kanon["marken"])}
        return {"vertrag": mv["vertrag"], "marken": marken, "quartal_verkauft": mv["quartal_verkauft"],
                "quartalsziel": MARKENVERTRAG["quartalsziel"], "abmahnungen": mv["abmahnungen"], "bonus_cent": mv["bonus_cent"],
                "kontingent": [{"id": x["id"], "segment": x["fahrzeug"]["segment"], "marke": x["fahrzeug"]["marke"],
                                "alter_jahre": x["fahrzeug"]["alter_jahre"], "km": x["fahrzeug"]["km"],
                                "preis_cent": x["preis_cent"], "marktwert_cent": x["marktwert_cent"]} for x in mv["kontingent"]]}


    # ------------------------------------------------------------------ Kundenwerkstatt (AP34)
    @staticmethod
    def _kundenwerkstatt_neu() -> dict:
        return {"anfragen": [], "laufend": [], "zaehler": 0, "erloes_cent": 0, "erledigt": 0, "verspaetet": 0}

    def _kundenanfragen_tag(self) -> None:
        """Je Spieltag fragen Kunden Arbeiten an; mit mehr Hebebuehnen mehr. Unbeantwortete verfallen am naechsten Tag."""
        kw = self.kundenwerkstatt
        kw["anfragen"] = []
        if self.ist_ruhetag():
            return
        buehnen = self.ausbau_summe("hebebuehnen") if self.konfig.get("ausbau", False) else 1
        anzahl = int(K.zufall(self.seed, "kundenanfrage", "anzahl", self.markttag, 0) * (1 + 2 * buehnen))
        db = int(self.modell["servicegeschaeft"]["deckungsbeitrag_je_hebebuehne_je_markttag_eur"])
        lo, hi = KUNDENWERKSTATT["streuung_prozent"]
        for i in range(anzahl):
            kw["zaehler"] += 1
            cid = f"c{kw['zaehler']}"
            wahl = int(K.zufall(self.seed, "kundenanfrage", cid, self.markttag, 1) * len(KUNDENARBEITEN))
            arbeit = KUNDENARBEITEN[wahl]
            tage = KUNDENARBEIT_TAGE[arbeit]
            prozent = lo + int(K.zufall(self.seed, "kundenanfrage", cid, self.markttag, 2) * (hi - lo + 1))
            erloes = K.teile_gerundet(cent(db * tage) * prozent, 100)
            kw["anfragen"].append({"id": cid, "arbeit": arbeit, "markttage": tage, "erloes_cent": erloes,
                                   "frist_markttage": tage + KUNDENWERKSTATT["puffer_markttage"]})
            self._schreibe("kundenauftrag_angefragt", {"auftrag": cid, "arbeit": arbeit, "markttage": tage,
                                                       "erloes_eur": eur(erloes)})

    def _kundenauftrag(self, b: dict) -> dict:
        if not self.konfig.get("kundenwerkstatt", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        kw = self.kundenwerkstatt
        x = self._suche(kw["anfragen"], b.get("auftrag"))
        if x is None:
            return {"ok": False, "grund": "auftrag_unbekannt"}
        kw["anfragen"].remove(x)
        if not b.get("annehmen", True):
            self._schreibe("kundenauftrag_abgelehnt", {"auftrag": x["id"], "arbeit": x["arbeit"]})
            return {"ok": True}
        w = {"id": x["id"], "arbeit": x["arbeit"], "rest_markttage": x["markttage"], "erloes_cent": x["erloes_cent"],
             "frist_markttag": self.markttag + x["frist_markttage"]}
        kw["laufend"].append(w)
        self._schreibe("kundenauftrag_angenommen", {"auftrag": x["id"], "arbeit": x["arbeit"],
                                                    "frist_tag": w["frist_markttag"] // self.faktor + 1})
        return {"ok": True, "frist_markttag": w["frist_markttag"]}

    def _kundenauftrag_fertig(self, w: dict) -> None:
        kw = self.kundenwerkstatt
        m = self._mitarbeiter(w.get("mitarbeiter"))
        leute = self.stellen("werkstattmeister")
        meister = leute[0] if leute else None
        ergebnis = "erledigt"
        if m is not None and not w.get("nachgearbeitet") and self._fehler("nacharbeit_noetig", m, w["id"]):
            m["nacharbeit"] += 1
            kosten = cent(self._spanne("nacharbeit_noetig", "kosten_eur", w["id"]))
            self._buche(-kosten)
            if meister is not None:  # die Freigabe faellt durch, nachgearbeitet wird vor der Abholung
                w["rest_markttage"] = self._spanne("nacharbeit_noetig", "zusatztage", w["id"])
                w["nachgearbeitet"] = True
                self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "kundenauftrag",
                                                      "folge": "nacharbeit", "kosten_eur": eur(kosten)})
                self._vorgang(meister, "qualitaetsfreigabe", w["id"], w["arbeit"], "zurueckgewiesen")
                self._vorgang(m, "kundenauftrag", w["id"], w["arbeit"], "nacharbeit")
                return
            self._ruf_aendern(-1, "kundenauftrag_reklamiert", "mitarbeiter_fehler")
            self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "kundenauftrag",
                                                  "folge": "kunde_kommt_zurueck", "kosten_eur": eur(kosten)})
            ergebnis = "mangelhaft"
        erloes = w["erloes_cent"]
        puenktlich = self.markttag <= w["frist_markttag"]
        if not puenktlich:
            erloes = K.teile_gerundet(erloes * KUNDENWERKSTATT["verspaetung_promille"], 1000)
            kw["verspaetet"] += 1
            self._ruf_aendern(-1, "kundenauftrag_verspaetet", "kundenauftrag_abgeschlossen")
        self._buche(erloes)
        kw["erloes_cent"] += erloes
        kw["erledigt"] += 1
        kw["laufend"].remove(w)
        self._schreibe("kundenauftrag_abgeschlossen", {"auftrag": w["id"], "arbeit": w["arbeit"], "erloes_eur": eur(erloes),
                                                       "puenktlich": puenktlich})
        if m is not None:
            if meister is not None and ergebnis == "erledigt":
                self._vorgang(meister, "qualitaetsfreigabe", w["id"], w["arbeit"], "freigegeben")
            self._vorgang(m, "kundenauftrag", w["id"], w["arbeit"], ergebnis)

    def kundenwerkstatt_ansicht(self) -> dict:
        kw = self.kundenwerkstatt
        return {"anfragen": [dict(x) for x in kw["anfragen"]],
                "laufend": [{"id": w["id"], "arbeit": w["arbeit"], "rest_markttage": w["rest_markttage"],
                             "erloes_cent": w["erloes_cent"], "frist_markttag": w["frist_markttag"],
                             "mitarbeiter": w.get("mitarbeiter", "inhaber")} for w in kw["laufend"]],
                "erloes_cent": kw["erloes_cent"], "erledigt": kw["erledigt"], "verspaetet": kw["verspaetet"]}


    # ------------------------------------------------------------------ Einkaeufer und Paketkauf (AP33)
    @staticmethod
    def _einkauf_neu() -> dict:
        return {"auftrag": None, "pakete": [], "zaehler": 0}

    def _einkaufsauftrag(self, b: dict) -> dict:
        """Vorgaben fuer den Einkaeufer (K10: kauft nur bis zum gesetzten Limit). Ohne segmente: alle Segmente."""
        if not self.konfig.get("einkauf", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        if b.get("aus"):
            self.einkauf["auftrag"] = None
            self._schreibe("einkaufsauftrag_erteilt", {"segmente": [], "max_preis_eur": 0, "max_km": 0, "reserve_eur": 0})
            return {"ok": True}
        segmente = list(b.get("segmente", []))
        if any(sg not in self.kanon["segmente"] for sg in segmente):
            return {"ok": False, "grund": "segment_unbekannt"}
        max_preis, max_km = int(b.get("max_preis_eur", 0)), int(b.get("max_km", 0))
        reserve = int(b.get("reserve_eur", EINKAUF["reserve_eur"]))
        if max_preis <= 0 or max_km <= 0 or reserve < 0:
            return {"ok": False, "grund": "vorgabe_ungueltig"}
        self.einkauf["auftrag"] = {"segmente": segmente, "max_preis_eur": max_preis, "max_km": max_km,
                                   "reserve_eur": reserve}
        self._schreibe("einkaufsauftrag_erteilt", {"segmente": segmente, "max_preis_eur": max_preis, "max_km": max_km,
                                                   "reserve_eur": reserve})
        return {"ok": True}

    def _einkaeufer_tag(self) -> None:
        """Der Einkaeufer sieht die Angebote des Tages an und kauft nach dem Auftrag, wie ein ehrlicher Haendler:
        Sichtpruefung, Top-down-Grenze (K1), Wettbewerb wie fuer den Spieler. Fehler nach K10 zu_teuer_eingekauft."""
        auftrag = self.einkauf["auftrag"]
        leute = self.stellen("einkaeufer")
        if auftrag is None or not leute or self.ist_ruhetag():
            return
        m = leute[0]
        if self.in_einarbeitung(m) and self.spieltag % 2 == 1:
            return
        tag = self._tag()
        gekauft = 0
        for a in sorted(self.angebote, key=lambda x: _nummer(x["id"])):
            if gekauft >= 1 + self.stufe(m) // 2:
                break
            f = a["fahrzeug"]
            if (auftrag["segmente"] and f["segment"] not in auftrag["segmente"]) or f["km"] > auftrag["max_km"] \
                    or a["forderung_cent"] > cent(auftrag["max_preis_eur"]) or a.get("pruefauftrag"):
                continue
            if self.hof_voll() or self.kasse_cent - a["forderung_cent"] < cent(auftrag["reserve_eur"]):
                break
            if not a["geprueft"]:
                self._pruefen({"angebot": a["id"]})
            if any(a["fahrzeug"]["zustand"].get(bt, 2) >= 4 for bt in a.get("geprueft_bauteile", [])):
                continue  # sichtbarer schwerer Schaden: laesst er stehen
            grenze = P.max_einkaufspreis(self._fahrzeug(f), tag, None, "keine", None, "eigene_werkstatt", True, self.markt,
                                         self.seed, self.modell, self.kanon)["max_einkaufspreis_eur"]
            if a["forderung_cent"] > cent(grenze):
                continue
            r = self._kaufen({"angebot": a["id"], "preis_cent": a["forderung_cent"]})
            if not r.get("ok") or not r.get("gekauft", True):
                continue
            gekauft += 1
            p = self.bestand[-1]
            ergebnis = "gekauft"
            if self._fehler("zu_teuer_eingekauft", m, p["id"]):
                mehr = cent(self._spanne("zu_teuer_eingekauft", "kosten_eur", p["id"]))
                self._buche(-mehr)
                p["ek_cent"] += mehr
                m["nacharbeit"] += 1
                ergebnis = "zu_teuer"
                self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "ankauf", "folge": "zu_teuer",
                                                      "kosten_eur": eur(mehr)})
            self._vorgang(m, "ankauf", p["id"], f["segment"], ergebnis)

    def _pakete_tag(self) -> None:
        """Montags bietet die Leasinggesellschaft ein Paket Rueckläufer an: 3 bis 5 junge Autos, nur zusammen, 8 Prozent
        unter der Summe der Einzelforderungen; es gilt bis zum naechsten Montag."""
        ek = self.einkauf
        ek["pakete"] = [x for x in ek["pakete"] if x["bis_markttag"] > self.markttag]
        if not self.ist_ruhetag(self.spieltag - 1) or self.ist_ruhetag():
            return
        ek["zaehler"] += 1
        pid = f"p{ek['zaehler']}"
        tag = self._tag()
        anzahl = EINKAUF["paket_min"] + int(K.zufall(self.seed, "paket", pid, self.markttag, 0)
                                            * (EINKAUF["paket_max"] - EINKAUF["paket_min"] + 1))
        autos, summe = [], 0
        for i in range(anzahl):
            nr = EINKAUF["paket_nummer"] + ek["zaehler"] * 10 + i
            f = P.erzeuge_angebot(self.seed + "|paket", nr, tag, self.konfig["region"], self.modell, self.kanon,
                                   gewichte=self._segmentgewichte())
            alter = 2.0 + int(K.zufall(self.seed, "paket_alter", pid, self.markttag, i) * 200) / 100.0
            f.einkaufsquelle, f.alter_jahre, f.vorbesitzer, f.scheckheft, f.hu_gueltig = \
                "leasingrueckgabe", alter, 1, True, True
            f.km = int(self.modell["kilometer"]["normlaufleistung_je_jahr"] * alter)
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            forderung = cent(self._forderung(f, mw, nr, tag))
            summe += forderung
            autos.append({"fahrzeug": vars(f), "forderung_cent": forderung, "marktwert_cent": cent(mw)})
        preis = K.teile_gerundet(summe * (1000 - EINKAUF["paket_rabatt_promille"]), 1000)
        ek["pakete"].append({"id": pid, "autos": autos, "preis_cent": preis, "summe_cent": summe,
                             "bis_markttag": self.markttag + 7 * self.faktor})
        self._schreibe("paket_angeboten", {"paket": pid, "fahrzeuge": anzahl, "preis_eur": eur(preis),
                                           "quelle": "leasingrueckgabe"})

    def _paket_kaufen(self, b: dict) -> dict:
        if not self.konfig.get("einkauf", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        x = self._suche(self.einkauf["pakete"], b.get("paket"))
        if x is None:
            return {"ok": False, "grund": "paket_unbekannt"}
        if not self.rang_frei("leasingpakete"):
            return {"ok": False, "grund": "rang_zu_niedrig"}
        if x["preis_cent"] > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        grenze = self.stellplatz_grenze()
        if grenze is not None and self.am_hof() + len(x["autos"]) > int(grenze):
            return {"ok": False, "grund": "hof_voll"}
        self._buche(-x["preis_cent"])
        self.einkauf["pakete"].remove(x)
        rest, ids = x["preis_cent"], []
        for i, auto in enumerate(x["autos"]):
            anteil = rest if i == len(x["autos"]) - 1 else K.teile_gerundet(x["preis_cent"] * auto["forderung_cent"],
                                                                           x["summe_cent"])
            rest -= anteil
            self._wochenbuch["einkaeufe"] += 1
            self.zaehler["fahrzeug"] += 1
            fid = f"f{self.zaehler['fahrzeug']}"
            f = dict(auto["fahrzeug"], einkaufspreis_eur=anteil / 100.0, kanaele=list(self.konfig["kanaele"]),
                     fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
            self._ohne_inserat(f)
            self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": anteil, "reparatur_cent": 0, "standkosten_cent": 0,
                                 "eingang_markttag": self.markttag, "inserat_cent": None, "angebot": x["id"], "_woche": 0})
            self.markt.melde_kauf(f["segment"], self.markttag)
            ids.append(fid)
        self._schreibe("paket_gekauft", {"paket": x["id"], "fahrzeuge": ids, "preis_eur": eur(x["preis_cent"])})
        return {"ok": True, "fahrzeuge": ids}

    def einkauf_ansicht(self) -> dict:
        pakete = []
        for x in self.einkauf["pakete"]:
            pakete.append({"id": x["id"], "preis_cent": x["preis_cent"], "summe_cent": x["summe_cent"],
                           "marktwert_cent": sum(a["marktwert_cent"] for a in x["autos"]), "bis_markttag": x["bis_markttag"],
                           "autos": [{"segment": a["fahrzeug"]["segment"], "marke": a["fahrzeug"]["marke"],
                                      "alter_jahre": a["fahrzeug"]["alter_jahre"], "km": a["fahrzeug"]["km"],
                                      "forderung_cent": a["forderung_cent"]} for a in x["autos"]]})
        return {"auftrag": self.einkauf["auftrag"], "pakete": pakete, "einkaeufer": len(self.stellen("einkaeufer"))}


    # ------------------------------------------------------------------ Inserate und Werbung (AP32)
    def _ohne_inserat(self, f: dict) -> None:
        """Ein neu gekauftes Auto steht erst nur auf dem Hof, ohne Fotos und Beschreibung."""
        if self.konfig.get("inserate", False):
            f["kanaele"], f["fotos"], f["beschreibung_vollstaendig"] = ["hof"], 0, False

    def _inserat_gestalten(self, b: dict) -> dict:
        if not self.konfig.get("inserate", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        kanaele = list(b.get("kanaele", ["hof"]))
        if "hof" not in kanaele or any(k not in INSERAT_KANAELE for k in kanaele) or len(set(kanaele)) != len(kanaele):
            return {"ok": False, "grund": "kanaele_ungueltig"}
        fotos = b.get("fotos", "keine")
        if fotos not in FOTOS:
            return {"ok": False, "grund": "fotos_unbekannt"}
        if fotos == "profi" and self.konfig.get("ausbau", False) and "fotoplatz" not in self.ausbau["fertig"]:
            return {"ok": False, "grund": "kein_fotoplatz"}
        f = p["fahrzeug"]
        vorher = self.fotostufe(p)
        kanaele = [k for k in INSERAT_KANAELE if k in kanaele]
        f["kanaele"], f["fotos"] = kanaele, FOTOS[fotos]["anzahl"]
        f["beschreibung_vollstaendig"] = bool(b.get("beschreibung", False))
        if vorher != fotos:
            self._schreibe("fotos_erstellt", {"fahrzeug": p["id"], "anzahl": FOTOS[fotos]["anzahl"], "qualitaet": fotos})
        p["fotos"] = fotos
        self._schreibe("inserat_gestaltet", {"fahrzeug": p["id"], "kanaele": kanaele, "fotos": fotos,
                                             "beschreibung": f["beschreibung_vollstaendig"]})
        return {"ok": True, "sichtbarkeit_promille": self.sichtbarkeit_promille(p)}

    @staticmethod
    def fotostufe(p: dict) -> str:
        """Gesetzte Fotostufe, sonst aus der Zahl der Fotos (geerbte und alte Autos)."""
        anzahl = p["fahrzeug"]["fotos"]
        return p.get("fotos", "keine" if anzahl == 0 else ("handy" if anzahl < 10 else "sorgfaeltig"))

    def sichtbarkeit_promille(self, p: dict) -> int:
        """Inseratsqualitaet wie K1 (Referenzinserat 1000), mit Profi-Fotos; zur Anzeige."""
        sicht = self.modell["verkaufswahrscheinlichkeit"]["sichtbarkeit"]
        f = p["fahrzeug"]
        wert = min(sicht["summe_deckel"], sum(sicht["kanal"].get(k, 0.0) for k in f["kanaele"]))
        if f["fotos"] >= sicht["fotos_gut_ab_anzahl"]:
            wert *= sicht["faktor_fotos_gut"]
        elif f["fotos"] > 0:
            wert *= sicht["faktor_wenige_fotos"]
        else:
            wert *= sicht["faktor_ohne_fotos"]
        if not f["beschreibung_vollstaendig"]:
            wert *= sicht["faktor_beschreibung_unvollstaendig"]
        if p.get("fotos") == "profi":
            wert *= PROFI_PROMILLE / 1000.0
        return math.floor(wert * 1000 + 0.5)  # gleich in Godot (floori), kein Bankrunden

    def _werbung(self, b: dict) -> dict:
        if not self.konfig.get("inserate", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        stufe = b.get("stufe")
        if stufe not in range(len(WERBUNG)):
            return {"ok": False, "grund": "stufe_unbekannt"}
        if stufe == self.werbung["stufe"]:
            return {"ok": False, "grund": "unveraendert"}
        self._werbung_abrechnen()
        self.werbung["stufe"] = stufe
        self._schreibe("werbung_geaendert", {"stufe": stufe, "kosten_eur_je_monat": WERBUNG[stufe]["kosten_eur"]})
        return {"ok": True}

    def _werbung_abrechnen(self) -> None:
        w = self.werbung
        if w["tage"] and w["stufe"]:
            monat = int(self.modell["zeit"]["markttage_je_marktmonat"])
            kosten = K.teile_gerundet(cent(WERBUNG[w["stufe"]]["kosten_eur"]) * w["tage"], monat)
            self._buche(-kosten)
            w["kosten_cent"] += kosten
            self._schreibe("werbung_abgerechnet", {"stufe": w["stufe"], "markttage": w["tage"], "betrag_eur": eur(kosten)})
        w["tage"] = 0

    def _inserate_tag(self) -> None:
        if self.werbung["stufe"]:
            self.werbung["tage"] += 1
        if self.markttag % int(self.modell["zeit"]["markttage_je_marktmonat"]) != 0:
            return
        self._werbung_abrechnen()
        gebuehren = self.modell["nebenkosten"]["inseratsgebuehr_eur_je_marktmonat"]
        summe, anzahl = 0, 0
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p["inserat_cent"] is None:
                continue
            betrag = sum(cent(gebuehren.get(k, 0)) for k in p["fahrzeug"]["kanaele"])
            if betrag:
                summe += betrag
                anzahl += 1
        if summe:
            self._buche(-summe)
            self._schreibe("inseratsgebuehren_gezahlt", {"fahrzeuge": anzahl, "betrag_eur": eur(summe)})

    def inserate_ansicht(self) -> dict:
        autos = []
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            autos.append({"id": p["id"], "kanaele": list(p["fahrzeug"]["kanaele"]), "fotos": self.fotostufe(p),
                          "beschreibung": p["fahrzeug"]["beschreibung_vollstaendig"],
                          "sichtbarkeit_promille": self.sichtbarkeit_promille(p),
                          "inseriert": p["inserat_cent"] is not None})
        return {"autos": autos, "werbung": self.werbung["stufe"], "werbung_kosten_cent": self.werbung["kosten_cent"]}

    # ------------------------------------------------------------------ Bank und Zusatzprodukte (AP31)
    @staticmethod
    def _verkaufsplus_neu() -> dict:
        return {"bank": False, "produkte": [], "erloes_cent": 0, "vermittelt": 0, "zusatz": 0}

    def produkt_daten(self, produkt: str) -> dict:
        """Erloesspanne, Aufwand und Abschlussquote in Promille; die Garantie kommt aus K1."""
        if produkt == "garantie":
            g = self.modell["gewaehrleistung"]["garantieprodukt"]
            return {"erloes_eur": tuple(int(x) for x in g["erloes_eur"]), "monate": (),
                    "aufwand_promille": int(round(g["eigener_aufwand_anteil"] * 1000)),
                    "quote_promille": int(round(g["abschlussquote"] * 1000))}
        return ZUSATZ[produkt]

    def _bankpartner(self, b: dict) -> dict:
        if not self.konfig.get("verkaufsprodukte", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        if self.verkaufsplus["bank"]:
            return {"ok": False, "grund": "schon_partner"}
        if len(self.verkauft) < BANK["mindest_verkaeufe"]:
            return {"ok": False, "grund": "zu_wenig_umsatz"}
        self.verkaufsplus["bank"] = True
        self._schreibe("bankpartner_vereinbart", {"bank": BANK["ort"], "verkaeufe": len(self.verkauft)})
        return {"ok": True}

    def _zusatzprodukt(self, b: dict) -> dict:
        if not self.konfig.get("verkaufsprodukte", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        produkt = b.get("produkt")
        if produkt not in PRODUKTE:
            return {"ok": False, "grund": "produkt_unbekannt"}
        an = bool(b.get("an", True))
        liste = self.verkaufsplus["produkte"]
        if (produkt in liste) == an:
            return {"ok": False, "grund": "unveraendert"}
        if an:
            liste.append(produkt)
        else:
            liste.remove(produkt)
        self._schreibe("verkaufsangebot_geaendert", {"produkt": produkt, "an": an})
        return {"ok": True}

    def _verkaufsplus_abschluss(self, p: dict, f: P.Fahrzeug, kid: str, tag: P.Tag) -> None:
        """Nach dem Kaufvertrag: Finanzierung oder Leasing ueber die Bank, dann die angebotenen Zusatzprodukte."""
        vp = self.verkaufsplus
        if vp["bank"]:
            fin = self.modell["finanzierung"]
            if K.zufall(self.seed, "finanzierung", kid, self.markttag, 0) < fin["vermittlungsquote"]:
                lo, hi = int(fin["vermittlungsprovision_eur"][0]), int(fin["vermittlungsprovision_eur"][1])
                provision = cent(lo + int(K.zufall(self.seed, "finanzierung", kid, self.markttag, 1) * (hi - lo + 1)))
                laufzeit = BANK["laufzeiten"][int(K.zufall(self.seed, "finanzierung", kid, self.markttag, 2) * 3)]
                self._buche(provision)
                vp["erloes_cent"] += provision
                vp["vermittelt"] += 1
                if f.alter_jahre <= BANK["leasing_hoechstalter"] \
                        and K.zufall(self.seed, "finanzierung", kid, self.markttag, 3) * 1000 < BANK["leasing_promille"]:
                    self._schreibe("leasing_vermittelt", {"fahrzeug": p["id"], "kunde": kid, "laufzeit_monate": laufzeit,
                                                          "provision_eur": eur(provision)})
                else:
                    self._schreibe("finanzierung_vermittelt", {"fahrzeug": p["id"], "kunde": kid,
                                                               "laufzeit_monate": laufzeit, "provision_eur": eur(provision),
                                                               "schlussrate_eur": 0})
        for i, produkt in enumerate(PRODUKTE):
            if produkt not in vp["produkte"]:
                continue
            d = self.produkt_daten(produkt)
            if d["monate"] and tag.monat not in d["monate"]:
                continue
            if K.zufall(self.seed, "zusatz", kid, self.markttag, 2 * i) * 1000 >= d["quote_promille"]:
                continue
            lo, hi = d["erloes_eur"]
            erloes = cent(lo + int(K.zufall(self.seed, "zusatz", kid, self.markttag, 2 * i + 1) * (hi - lo + 1)))
            aufwand = K.teile_gerundet(erloes * d["aufwand_promille"], 1000)
            self._buche(erloes - aufwand)
            vp["erloes_cent"] += erloes - aufwand
            vp["zusatz"] += 1
            self._schreibe("zusatzprodukt_verkauft", {"fahrzeug": p["id"], "kunde": kid, "produkt": produkt,
                                                      "erloes_eur": eur(erloes), "eigener_aufwand_eur": eur(aufwand)})

    def verkaufsplus_ansicht(self) -> dict:
        produkte = {}
        for produkt in PRODUKTE:
            d = self.produkt_daten(produkt)
            produkte[produkt] = {"an": produkt in self.verkaufsplus["produkte"], "erloes_eur": list(d["erloes_eur"]),
                                 "aufwand_promille": d["aufwand_promille"], "quote_promille": d["quote_promille"],
                                 "monate": list(d["monate"])}
        return {"bank": self.verkaufsplus["bank"], "verkaeufe": len(self.verkauft),
                "mindest_verkaeufe": BANK["mindest_verkaeufe"], "produkte": produkte,
                "erloes_cent": self.verkaufsplus["erloes_cent"], "vermittelt": self.verkaufsplus["vermittelt"],
                "zusatz": self.verkaufsplus["zusatz"]}

    # ------------------------------------------------------------------ Mitarbeiter (AP30)
    @staticmethod
    def _personal_neu() -> dict:
        return {"stellen": [], "bewerber": [], "zaehler": 0, "pfusch": 0, "jonas": False}

    def _mitarbeiter(self, mid) -> dict | None:
        if not mid or not self.konfig.get("mitarbeiter", False):
            return None
        return self._suche(self.personal["stellen"], mid)

    def in_einarbeitung(self, m: dict) -> bool:
        return self.markttag - m["seit"] < ROLLEN[m["rolle"]]["einarbeitung_markttage"]

    @staticmethod
    def stufe(m: dict) -> int:
        """Fertigkeitsstufe aus der Arbeitshistorie (K10 lernkurve): Schwelle, Nacharbeitsquote, Vielfalt."""
        st = 1
        vielfalt = len(m["vielfalt"]) + m["vielfalt_alt"]
        for i in range(1, 5):
            if m["vorgaenge"] >= LERNEN["schwelle"][i] and vielfalt >= LERNEN["vielfalt_min"][i] \
                    and m["nacharbeit"] * 1000 <= LERNEN["nacharbeit_max_promille"][i] * m["vorgaenge"]:
                st = i + 1
            else:
                break
        return st

    def stellen(self, rolle: str) -> list[dict]:
        return [m for m in self.personal["stellen"] if m["rolle"] == rolle]

    def verkaeufer_promille(self) -> int:
        """K1: jeder Verkaeufer hebt die Verkaufschance am Hof um 25 Prozent, zusammen hoechstens 50; in der
        Einarbeitung zur Haelfte."""
        summe = 0
        for m in self.stellen("verkaeufer"):
            summe += PERSONAL["verkaeufer_promille"] // (2 if self.in_einarbeitung(m) else 1)
        return min(summe, PERSONAL["verkaeufer_deckel_promille"])

    def _fehler(self, art: str, m: dict, anlass: str) -> bool:
        """Fehler nach K10 fehlerarten: Wahrscheinlichkeit je Stufe, mal Stimmung, in der Einarbeitung doppelt."""
        schwelle = FEHLER[art]["promille"][self.stufe(m) - 1] * STIMMUNG_FEHLER_PROZENT[m["stimmung"] - 1] \
            * (2 if self.in_einarbeitung(m) else 1)
        return K.zufall(self.seed, "mitarbeiterfehler", anlass, self.markttag, 0) * 100000 < schwelle

    def _spanne(self, art: str, feld: str, anlass: str) -> int:
        lo, hi = FEHLER[art][feld]
        return lo + int(K.zufall(self.seed, "fehler_" + feld, anlass, self.markttag, 0) * (hi - lo + 1))

    def _vorgang(self, m: dict, vorgang: str, fahrzeug: str, vielfalt: str, ergebnis: str) -> None:
        """Arbeitsvorgang verbuchen (K10): hoechstens einer je Fahrzeug und Bauteil, sechs je Markttag."""
        if m["tag"][0] != self.markttag:
            m["tag"] = [self.markttag, 0]
        schluessel = fahrzeug + "|" + vielfalt
        zaehlt = schluessel not in m["erledigt"] and m["tag"][1] < 6
        if zaehlt:
            m["tag"][1] += 1
            m["vorgaenge"] += 1
            m["erledigt"].append(schluessel)
            if vielfalt not in m["vielfalt"]:
                m["vielfalt"].append(vielfalt)
        self._schreibe("arbeitsvorgang_verbucht", {"mitarbeiter": m["id"], "vorgang": vorgang, "fahrzeug": fahrzeug,
                                                   "ergebnis": ergebnis, "zaehlt_fuer_fertigkeit": zaehlt})

    def _werkstatt_mit_personal(self, buehnen) -> None:
        """Je Arbeiter ein Auftrag: der Inhaber und jeder Mechaniker, hoechstens so viele wie Hebebuehnen. Ein
        Auftrag behaelt seinen Mechaniker; in der Einarbeitung kommt er nur jeden zweiten Markttag voran."""
        arbeiter = ["inhaber"] + [m["id"] for m in self.stellen("mechaniker")]
        grenze = len(arbeiter) if buehnen is None else min(buehnen, len(arbeiter))
        frei = list(arbeiter)
        liste = sorted(self.werkstatt, key=lambda x: _nummer(x["id"]))
        if self.konfig.get("kundenwerkstatt", False):  # Kundenauftraege haben einen Termin und gehen vor (AP34)
            liste = sorted(self.kundenwerkstatt["laufend"], key=lambda x: _nummer(x["id"])) + liste
        for n, w in enumerate(liste):
            if n >= grenze:
                break
            wer = w.get("mitarbeiter", "inhaber")
            if wer not in frei:
                wer = frei[0]
            frei.remove(wer)
            if wer != w.get("mitarbeiter", "inhaber"):
                if wer == "inhaber":
                    del w["mitarbeiter"]
                else:
                    w["mitarbeiter"] = wer
                    kunde = "fahrzeug" not in w
                    self._schreibe("aufgabe_zugewiesen", {"mitarbeiter": wer,
                                                          "aufgabe": "kundenauftrag" if kunde else "reparatur",
                                                          "fahrzeug": w["id"] if kunde else w["fahrzeug"],
                                                          "tag": self.spieltag})
            m = self._mitarbeiter(w.get("mitarbeiter"))
            if m is not None and self.in_einarbeitung(m) and self.markttag % 2 == 1:
                continue
            w["rest_markttage"] -= 1
            if w["rest_markttage"] <= 0:
                if w["id"].startswith("c"):
                    self._kundenauftrag_fertig(w)
                else:
                    self._werkstatt_fertig(w)
        # freie Mechaniker arbeiten Kundenauftraege ab (K10 Werkstattbeitrag): hoechstens kostendeckend, nie Gewinn;
        # mit der echten Kundenwerkstatt (AP34) entfaellt diese Pauschale
        for wer in ([] if self.konfig.get("kundenwerkstatt", False) else frei):
            m = self._mitarbeiter(wer)
            if m is not None and not self.in_einarbeitung(m):
                gehalt = min(m["gehalt_eur"], ROLLEN["mechaniker"]["gehalt_eur"])
                m["kunden_cent"] += K.teile_gerundet(cent(gehalt) * (100 + PERSONAL["aufschlag_prozent"]),
                                                     100 * int(self.modell["zeit"]["markttage_je_marktmonat"]))
                m["kunden_tage"] += 1

    def _mechaniker_fertig(self, w: dict, m: dict, p: dict, ziel: int) -> int:
        """Freigabe eines Mechaniker-Auftrags. Gibt die Zielstufe zurueck oder -1, wenn der Werkstattmeister
        Nacharbeit anordnet."""
        leute = self.stellen("werkstattmeister")
        meister = leute[0] if leute else None
        bauteil = w["bauteil"]
        if not w.get("nachgearbeitet") and self._fehler("nacharbeit_noetig", m, w["id"]):
            m["nacharbeit"] += 1
            if meister is not None:  # die Qualitaetsfreigabe faellt durch: Nacharbeit vor dem Kunden
                kosten = cent(self._spanne("nacharbeit_noetig", "kosten_eur", w["id"]))
                tage = self._spanne("nacharbeit_noetig", "zusatztage", w["id"])
                self._buche(-kosten)
                p["reparatur_cent"] += kosten
                w["rest_markttage"] = tage
                w["nachgearbeitet"] = True
                self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "reparatur",
                                                      "folge": "nacharbeit", "kosten_eur": eur(kosten)})
                self._vorgang(meister, "qualitaetsfreigabe", p["id"], bauteil, "zurueckgewiesen")
                self._vorgang(m, "reparatur", p["id"], bauteil, "nacharbeit")
                return -1
            # ohne Meister faellt es erst dem Kunden auf: das Bauteil bleibt auf Stufe 3
            self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "reparatur",
                                                  "folge": "unbemerkt", "kosten_eur": eur(0)})
            self._vorgang(m, "reparatur", p["id"], bauteil, "mangelhaft")
            return max(ziel, 3)
        if meister is not None:
            self._vorgang(meister, "qualitaetsfreigabe", p["id"], bauteil, "freigegeben")
        self._vorgang(m, "reparatur", p["id"], bauteil, "erledigt")
        return ziel

    def _freier_aufbereiter(self) -> str:
        if not self.konfig.get("mitarbeiter", False):
            return "nicht_vorgesehen"
        leute = self.stellen("aufbereiter")
        if not leute:
            return "kein_aufbereiter"
        if self.konfig.get("ausbau", False) and "waschplatz_befestigt" not in self.ausbau["fertig"]:
            return "kein_arbeitsplatz"
        belegt = [q["aufbereitung_auftrag"].get("mitarbeiter", "") for q in self.bestand if q.get("aufbereitung_auftrag")]
        for m in leute:
            if m["id"] not in belegt:
                return m["id"]
        return "aufbereiter_belegt"

    def _aufbereiter_fertig(self, m: dict, p: dict, auftrag: dict) -> None:
        anlass = p["id"] + "|" + auftrag["umfang"]
        ergebnis = "erledigt"
        if self._fehler("politur_durchgeschliffen", m, anlass):
            kosten = cent(self._spanne("politur_durchgeschliffen", "kosten_eur", anlass))
            self._buche(-kosten)
            p["reparatur_cent"] += kosten
            m["nacharbeit"] += 1
            ergebnis = "nacharbeit"
            self._schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "aufbereitung",
                                                  "folge": "lack_nachbessern", "kosten_eur": eur(kosten)})
        self._vorgang(m, "aufbereitung", p["id"], p["fahrzeug"]["segment"], ergebnis)

    def _provision(self, p: dict, f: P.Fahrzeug, rohertrag: int) -> None:
        """K1: 10 Prozent vom Rohertrag, mindestens 100 EUR, an den Verkaeufer mit den wenigsten Vorgaengen."""
        m = None
        for x in self.stellen("verkaeufer"):
            if m is None or x["vorgaenge"] < m["vorgaenge"]:
                m = x
        if m is None:
            return
        m["provision_cent"] += max(cent(PERSONAL["provision_min_eur"]),
                                   K.teile_gerundet(max(0, rohertrag) * PERSONAL["provision_prozent"], 100))
        self._vorgang(m, "verkauf", p["id"], f.segment, "verkauft")

    def _neuer_mitarbeiter(self, rolle: str, name: str, gehalt_eur: int, vorgaenge: int = 0, nacharbeit: int = 0,
                           vielfalt_alt: int = 0) -> dict:
        self.personal["zaehler"] += 1
        m = {"id": f"m{self.personal['zaehler']}", "rolle": rolle, "name": name, "gehalt_eur": gehalt_eur,
             "seit": self.markttag, "vorgaenge": vorgaenge, "nacharbeit": nacharbeit, "vielfalt_alt": vielfalt_alt,
             "vielfalt": [], "erledigt": [], "tag": [self.markttag, 0], "stimmung": 3, "tage": 0, "provision_cent": 0,
             "kuendigungsbereit_seit": None, "letzter_markttag": None, "kunden_cent": 0, "kunden_tage": 0}
        self.personal["stellen"].append(m)
        self._schreibe("mitarbeiter_eingestellt", {"mitarbeiter": m["id"], "rolle": rolle, "gehalt_eur": gehalt_eur,
                                                   "tag": self.spieltag})
        return m

    def _hofleitung_einsetzen(self, standort: str) -> None:
        z = K.zufall(self.seed, "hofleitung", standort, self.markttag, 0)
        name = VORNAMEN[int(z * len(VORNAMEN))] + " " + NACHNAMEN[int(z * 1000) % len(NACHNAMEN)]
        m = self._neuer_mitarbeiter("hofleitung", name, ROLLEN["hofleitung"]["gehalt_eur"], 200, 8, 6)
        m["standort"] = standort

    def _ausschreiben(self, b: dict) -> dict:
        """Stelle im Anzeiger ausschreiben (K10 bewerbungsgespraech): 1 bis 3 Bewerber, unter dem Band hoechstens einer."""
        if not self.konfig.get("mitarbeiter", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        rolle = b.get("rolle")
        if rolle not in EINSTELLBAR or (rolle == "einkaeufer" and not self.konfig.get("einkauf", False)):
            return {"ok": False, "grund": "rolle_unbekannt"}
        if not self.rang_frei("festanstellung"):
            return {"ok": False, "grund": "rang_zu_niedrig"}
        pe = self.personal
        if any(x["rolle"] == rolle for x in pe["bewerber"]):
            return {"ok": False, "grund": "schon_ausgeschrieben"}
        kosten = cent(PERSONAL["anzeige_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        r = ROLLEN[rolle]
        angebot = int(b.get("gehalt_eur", r["gehalt_eur"]))
        lo, hi = r["spanne_eur"]
        self._buche(-kosten)
        self._schreibe("stelle_ausgeschrieben", {"rolle": rolle, "gehalt_angebot_eur": angebot, "tag": self.spieltag})
        anzahl = 1 if angebot < lo else 1 + int(K.zufall(self.seed, "bewerber", rolle, self.markttag, 0) * 3)
        neu = []
        for i in range(anzahl):
            pe["zaehler"] += 1
            bid = f"b{pe['zaehler']}"
            z = [K.zufall(self.seed, "bewerber", bid, self.markttag, k) for k in range(5)]
            name = VORNAMEN[int(z[0] * len(VORNAMEN))] + " " + NACHNAMEN[int(z[1] * len(NACHNAMEN))]
            erfahrung = int(z[2] * 16)
            if rolle == "aufbereiter" and not pe["jonas"]:  # Kanon: Jonas Wiegand, spaeter Aufbereiter
                pe["jonas"], name, erfahrung = True, "Jonas Wiegand", 1
            vorgaenge = min(199, erfahrung * 15)
            nacharbeit = vorgaenge * (20 + int(z[3] * 120)) // 1000
            x = {"id": bid, "rolle": rolle, "name": name, "erfahrung_jahre": erfahrung, "vorgaenge": vorgaenge,
                 "nacharbeit": nacharbeit, "vielfalt_alt": min(8, erfahrung // 2 + 1), "vielfalt": [],
                 "angebot_eur": angebot, "bis_markttag": self.markttag + PERSONAL["bewerber_markttage"]}
            st = self.stufe(x)
            x["wunsch_eur"] = (lo + (hi - lo) * (st - 1) // 4 + int(z[4] * 200) + 25) // 50 * 50
            pe["bewerber"].append(x)
            neu.append(bid)
            self._schreibe("bewerbung_erhalten", {"bewerber": bid, "rolle": rolle, "erfahrung_jahre": erfahrung,
                                                  "gehaltswunsch_eur": x["wunsch_eur"],
                                                  "arbeitshistorie": [f"vorgaenge_{vorgaenge}", f"nacharbeit_{nacharbeit}"]})
        return {"ok": True, "kosten_cent": kosten, "bewerber": neu}

    def _einstellen(self, b: dict) -> dict:
        if not self.konfig.get("mitarbeiter", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        x = self._suche(self.personal["bewerber"], b.get("bewerber"))
        if x is None:
            return {"ok": False, "grund": "bewerber_unbekannt"}
        if not self.rang_frei("festanstellung"):
            return {"ok": False, "grund": "rang_zu_niedrig"}
        gehalt = int(b.get("gehalt_eur", max(x["wunsch_eur"], x["angebot_eur"])))
        if gehalt < x["wunsch_eur"]:
            return {"ok": False, "grund": "angebot_zu_niedrig"}
        rolle = x["rolle"]
        if len(self.stellen(rolle)) >= PERSONAL["max"].get(rolle, 99):
            return {"ok": False, "grund": "stelle_besetzt"}
        ausbau = self.konfig.get("ausbau", False)
        if rolle == "mechaniker" and ausbau and len(self.stellen("mechaniker")) >= self.ausbau_summe("hebebuehnen") - 1:
            return {"ok": False, "grund": "kein_arbeitsplatz"}  # der Inhaber arbeitet selbst an einer Hebebuehne
        if rolle == "aufbereiter" and ausbau and "waschplatz_befestigt" not in self.ausbau["fertig"]:
            return {"ok": False, "grund": "kein_arbeitsplatz"}
        self.personal["bewerber"].remove(x)
        m = self._neuer_mitarbeiter(rolle, x["name"], gehalt, x["vorgaenge"], x["nacharbeit"], x["vielfalt_alt"])
        return {"ok": True, "mitarbeiter": m["id"]}

    def _kuendigen(self, b: dict) -> dict:
        m = self._mitarbeiter(b.get("mitarbeiter"))
        if m is None:
            return {"ok": False, "grund": "mitarbeiter_unbekannt"}
        if m["rolle"] == "hofleitung":
            return {"ok": False, "grund": "unverzichtbar"}
        if m["letzter_markttag"] is not None:
            return {"ok": False, "grund": "schon_gekuendigt"}
        m["letzter_markttag"] = self.markttag + PERSONAL["kuendigungsfrist_markttage"]
        self._schreibe("mitarbeiter_gekuendigt", {"mitarbeiter": m["id"], "von": "inhaber", "grund": "inhaber_entscheidung",
                                                  "letzter_tag": m["letzter_markttag"] // self.faktor + 1})
        return {"ok": True, "letzter_markttag": m["letzter_markttag"]}

    def _gehalt_aendern(self, b: dict) -> dict:
        m = self._mitarbeiter(b.get("mitarbeiter"))
        if m is None:
            return {"ok": False, "grund": "mitarbeiter_unbekannt"}
        neu = int(b.get("gehalt_eur", 0))
        if neu <= 0:
            return {"ok": False, "grund": "betrag_ungueltig"}
        alt = m["gehalt_eur"]
        m["gehalt_eur"] = neu
        self._schreibe("gehalt_verhandelt", {"mitarbeiter": m["id"], "alt_eur": alt, "gefordert_eur": neu, "neu_eur": neu,
                                             "ergebnis": "erhoeht" if neu > alt else ("gesenkt" if neu < alt else "gleich")})
        return {"ok": True}

    def _lohn(self, m: dict) -> None:
        """Lohnabrechnung (K1): Fixum anteilig nach Markttagen, Arbeitgeberaufschlag, Provision."""
        monat = int(self.modell["zeit"]["markttage_je_marktmonat"])
        if m["kunden_cent"]:
            self._buche(m["kunden_cent"])
            self._schreibe("kundenwerkstatt_abgerechnet", {"mitarbeiter": m["id"], "markttage": m["kunden_tage"],
                                                           "erloes_eur": eur(m["kunden_cent"])})
            m["kunden_cent"], m["kunden_tage"] = 0, 0
        if m["tage"] == 0 and m["provision_cent"] == 0:
            return
        fixum = K.teile_gerundet(cent(m["gehalt_eur"]) * m["tage"], monat)
        aufschlag = K.teile_gerundet(fixum * PERSONAL["aufschlag_prozent"], 100)
        provision = m["provision_cent"]
        self._buche(-(fixum + aufschlag + provision))
        self._schreibe("lohn_gezahlt", {"mitarbeiter": m["id"], "fixum_eur": eur(fixum), "provision_eur": eur(provision),
                                        "arbeitgeberaufschlag_eur": eur(aufschlag),
                                        "monat": "monat_%d" % ((self.markttag - 1) // monat + 1)})
        m["tage"], m["provision_cent"] = 0, 0

    def _mitarbeiter_stimmung(self, m: dict) -> None:
        lo, hi = ROLLEN[m["rolle"]]["spanne_eur"]
        teile = [("gehalt_im_markt", -2 if m["gehalt_eur"] < lo else (1 if m["gehalt_eur"] > hi else 0)),
                 ("pausenraum_vorhanden", 1 if "sozialraum" in self.ausbau["fertig"] else 0),
                 ("pfusch_angeordnet", -2 if self.personal["pfusch"] > 0
                  and m["rolle"] in ("mechaniker", "werkstattmeister") else 0)]
        summe = 3
        ursache = "zeit"
        for u, w in teile:
            summe += w
            if w != 0 and ursache == "zeit":
                ursache = u
        neu = max(1, min(5, summe))
        if neu != m["stimmung"]:
            self._schreibe("mitarbeiterstimmung_geaendert", {"mitarbeiter": m["id"], "von": STIMMUNGEN[m["stimmung"] - 1],
                                                             "nach": STIMMUNGEN[neu - 1], "ursache": ursache})
            m["stimmung"] = neu
        if neu > 1:
            m["kuendigungsbereit_seit"] = None
        elif m["kuendigungsbereit_seit"] is None:
            m["kuendigungsbereit_seit"] = self.markttag
        elif self.markttag - m["kuendigungsbereit_seit"] >= PERSONAL["kuendigungsfrist_markttage"] \
                and m["letzter_markttag"] is None and m["rolle"] != "hofleitung":
            m["letzter_markttag"] = self.markttag + PERSONAL["kuendigungsfrist_markttage"]
            self._schreibe("mitarbeiter_gekuendigt", {"mitarbeiter": m["id"], "von": "mitarbeiter",
                                                      "grund": "kuendigungsbereit",
                                                      "letzter_tag": m["letzter_markttag"] // self.faktor + 1})

    def _personal_tag(self) -> None:
        pe = self.personal
        pe["bewerber"] = [x for x in pe["bewerber"] if x["bis_markttag"] >= self.markttag]
        for m in list(pe["stellen"]):
            m["tage"] += 1
            einarbeitung = ROLLEN[m["rolle"]]["einarbeitung_markttage"]
            if self.markttag - m["seit"] == einarbeitung:
                self._schreibe("mitarbeiter_eingearbeitet", {"mitarbeiter": m["id"],
                                                             "dauer_tage": -(-einarbeitung // self.faktor)})
            if m["letzter_markttag"] is not None and self.markttag >= m["letzter_markttag"]:
                self._lohn(m)
                pe["stellen"].remove(m)
                for w in self.werkstatt + self.kundenwerkstatt["laufend"]:
                    if w.get("mitarbeiter") == m["id"]:
                        del w["mitarbeiter"]
        if self.markttag % int(self.modell["zeit"]["markttage_je_marktmonat"]) == 0:
            for m in pe["stellen"]:
                self._lohn(m)
                self._mitarbeiter_stimmung(m)
            pe["pfusch"] = 0

    def personal_ansicht(self) -> dict:
        """Fuer das Personal-Fenster: Mitarbeiter mit Stufe, Stimmung, Einarbeitung; Bewerber mit Lebenslauf."""
        leute = []
        lohn = 0
        for m in self.personal["stellen"]:
            lohn += K.teile_gerundet(cent(m["gehalt_eur"]) * (100 + PERSONAL["aufschlag_prozent"]), 100)
            leute.append({"id": m["id"], "rolle": m["rolle"], "name": m["name"], "gehalt_eur": m["gehalt_eur"],
                          "stufe": self.stufe(m), "stimmung": STIMMUNGEN[m["stimmung"] - 1], "vorgaenge": m["vorgaenge"],
                          "nacharbeit": m["nacharbeit"], "einarbeitung": self.in_einarbeitung(m),
                          "letzter_markttag": m["letzter_markttag"], "standort": m.get("standort", ""),
                          "spanne_eur": list(ROLLEN[m["rolle"]]["spanne_eur"])})
        bewerber = []
        for x in self.personal["bewerber"]:
            bewerber.append({"id": x["id"], "rolle": x["rolle"], "name": x["name"], "erfahrung_jahre": x["erfahrung_jahre"],
                             "vorgaenge": x["vorgaenge"], "nacharbeit": x["nacharbeit"], "stufe": self.stufe(x),
                             "wunsch_eur": x["wunsch_eur"], "bis_markttag": x["bis_markttag"]})
        return {"mitarbeiter": leute, "bewerber": bewerber, "verkaeufer_promille": self.verkaeufer_promille(),
                "lohn_monat_cent": lohn}

    # ------------------------------------------------------------------ Zum Verkaeufer fahren (AP22)
    def _angebot_besuchen(self, b: dict) -> dict:
        """Die Spielfigur ist in der Welt selbst zum Verkaeufer gefahren (AP22). Die Fahrzeit hat die Welt schon
        als zeit_vergeht gebucht; hier wird nur festgehalten, dass das Angebot besucht ist (keine Wegzeit mehr)."""
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        if a.get("besucht"):
            return {"ok": False, "grund": "schon_besucht"}
        minuten = int(b.get("wegzeit_minuten", 0))
        if minuten < 0:
            return {"ok": False, "grund": "minuten_ungueltig"}
        if self._fake_vor_ort(a, "besichtigung"):
            return {"ok": True, "zurueckgezogen": True}
        a["besucht"] = True
        self._schreibe("besichtigung_vereinbart", {"angebot": a["id"], "ort": a["fahrzeug"]["einkaufsquelle"],
                                                   "tag": self.spieltag, "wegzeit_minuten": minuten})
        return {"ok": True}

    # ------------------------------------------------------------------ Spielfigur (AP20)
    def _spielfigur(self, b: dict) -> dict:
        """Die Spielfigur aus dem Charakter-Editor, einmal vor dem ersten Markttag. Name und Aussehen sind nur
        Anzeige; die Herkunft wirkt sofort (HERKUENFTE)."""
        if self.charakter is not None or self.markttag != 0:
            return {"ok": False, "grund": "schon_festgelegt"}
        vorname, nachname = str(b.get("vorname", "")).strip(), str(b.get("nachname", "")).strip()
        if not 1 <= len(vorname) <= 30 or not 1 <= len(nachname) <= 30:
            return {"ok": False, "grund": "name_ungueltig"}
        if b.get("anrede") not in ANREDEN or b.get("herkunft") not in HERKUENFTE or b.get("startauto") not in STARTAUTOS:
            return {"ok": False, "grund": "auswahl_ungueltig"}
        aussehen = aussehen_pruefen(b.get("aussehen", {}))
        if aussehen is None:
            return {"ok": False, "grund": "aussehen_ungueltig"}
        wirkung = HERKUENFTE[b["herkunft"]]
        if "diagnose_stufe" in wirkung:
            self.diagnose["stufe"] = max(int(self.diagnose["stufe"]), wirkung["diagnose_stufe"])
        if "ruf_kaeufer" in wirkung:
            self.ruf_kaeufer += wirkung["ruf_kaeufer"]
        if "erspartes_cent" in wirkung:
            self.kasse_cent += wirkung["erspartes_cent"]  # Startkapital, kein Ertrag
        self.charakter = {"vorname": vorname, "nachname": nachname, "anrede": b["anrede"],
                          "aussehen": aussehen,
                          "herkunft": b["herkunft"], "startauto": b["startauto"],
                          "lack": str(b.get("lack", "silber"))}
        self._schreibe("spielfigur_festgelegt", {"herkunft": b["herkunft"], "startauto": b["startauto"]})
        return {"ok": True}

    def _aussehen(self, b: dict) -> dict:
        """Aussehen der Spielfigur spaeter aendern (AP175): nur Darstellung, keine Wirkung, kein Ereignis."""
        if self.charakter is None:
            return {"ok": False, "grund": "keine_figur"}
        aussehen = aussehen_pruefen(b.get("aussehen"))
        if aussehen is None:
            return {"ok": False, "grund": "aussehen_ungueltig"}
        self.charakter = dict(self.charakter, aussehen=aussehen)
        return {"ok": True}

    # ------------------------------------------------------------------ Zulassungsstelle und Schrottplatz (AP18)
    def haendlerkennzeichen_gilt(self) -> bool:
        return self.haendlerkennzeichen_bis is not None and self.markttag <= self.haendlerkennzeichen_bis

    def _haendlerkennzeichen(self, b: dict) -> dict:
        """Rotes Haendlerkennzeichen an der Zulassungsstelle: fuer zwoelf Marktmonate keine Kurzzeitkennzeichen."""
        if self.haendlerkennzeichen_gilt():
            return {"ok": False, "grund": "schon_vorhanden"}
        kosten = cent(HAENDLERKENNZEICHEN["gebuehr_eur"] + HAENDLERKENNZEICHEN["versicherung_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        dauer = int(HAENDLERKENNZEICHEN["marktmonate"]) * int(self.modell["zeit"]["markttage_je_marktmonat"])
        self.haendlerkennzeichen_bis = self.markttag + dauer - 1
        self._schreibe("haendlerkennzeichen_erteilt", {
            "ort": ZULASSUNG_ORT, "kosten_eur": eur(kosten),
            "gueltig_bis_tag": self.haendlerkennzeichen_bis // self.faktor + 1})
        return {"ok": True, "kosten_cent": kosten, "gueltig_bis_markttag": self.haendlerkennzeichen_bis}

    def schrott_gebot_cent(self, fid: str) -> int:
        """Was der Schrottplatz fuer ein Fahrzeug zahlt: der Schrottwert aus K1 (nur lesen)."""
        p = self._suche(self.bestand, fid)
        return cent(P.marktwert(self._fahrzeug(p["fahrzeug"]), self._tag(), self.markt, modell=self.modell,
                                kanon=self.kanon)["schrottwert_eur"])

    def _verschrotten(self, b: dict) -> dict:
        """Ein Fahrzeug zum Schrottwert an den Schrottplatz Immen; es verlaesst den Bestand."""
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        sperre = self._blockiert(p)
        if sperre:
            return {"ok": False, "grund": sperre}
        erloes = self.schrott_gebot_cent(p["id"])
        self._buche(erloes)
        self.bestand.remove(p)
        self._schreibe("fahrzeug_verschrottet", {
            "fahrzeug": p["id"], "ort": SCHROTT_ORT, "erloes_eur": eur(erloes),
            "standtage": (self.markttag - p["eingang_markttag"] + self.faktor - 1) // self.faktor,
            "verlust_eur": eur(p["ek_cent"] + p["reparatur_cent"] - erloes)})
        return {"ok": True, "erloes_cent": erloes}

    # ------------------------------------------------------------------ Regionalbank
    def kreditlinie_cent(self) -> int:
        """60 Prozent des Marktwerts aller Fahrzeuge im Bestand (K1 finanzierung.kreditlinie_anteil_bestandswert)."""
        tag = self._tag()
        wert = sum(cent(P.marktwert(self._fahrzeug(p["fahrzeug"]), tag, self.markt, modell=self.modell,
                                    kanon=self.kanon)["marktwert_eur"]) for p in self.bestand)
        linie = K.teile_gerundet(wert * int(round(self.modell["finanzierung"]["kreditlinie_anteil_bestandswert"] * 1000)),
                                 1000)
        if self.konfig.get("immobilien", False):  # Grundschuld auf eigene Grundstuecke (AP28)
            linie += K.teile_gerundet(self.grundbesitz_cent() * IMMO["beleihung_promille"], 1000)
        return linie

    def kreditschuld_cent(self) -> int:
        return int(self.kredit["schuld_cent"]) if self.kredit else 0

    def _zinssatz_promille(self) -> int:
        return int(round(self.modell["finanzierung"]["betriebsmittelkredit_zins_jahr"] * 1000))

    def _kredit_aufnehmen(self, b: dict) -> dict:
        betrag = int(b.get("betrag_cent", 0))
        if betrag <= 0:
            return {"ok": False, "grund": "betrag_ungueltig"}
        self._schreibe("kredit_angefragt", {"betrag_eur": eur(betrag), "laufzeit_monate": 12, "zweck": "betriebsmittel",
                                            "berater": "sibel_arlan"})
        if self.kreditschuld_cent() + betrag > self.kreditlinie_cent():
            self._schreibe("kredit_abgelehnt", {"betrag_eur": eur(betrag), "grund": "sicherheit_reicht_nicht"})
            return {"ok": True, "gewaehrt": False, "grund": "sicherheit_reicht_nicht"}
        if self.kredit is None:
            self.zaehler["kredit"] = int(self.zaehler.get("kredit", 0)) + 1
            self.kredit = {"id": f"k{self.zaehler['kredit']}", "schuld_cent": 0, "zins_offen_cent": 0,
                           "zinsen_gezahlt_cent": 0}
        self.kredit["schuld_cent"] += betrag
        self._buche(betrag)
        self._schreibe("kredit_gewaehrt", {"kredit": self.kredit["id"], "betrag_eur": eur(betrag),
                                           "zinssatz_prozent": self._zinssatz_promille() * 10, "rate_eur": 0,
                                           "laufzeit_monate": 12, "sicherheit": "fahrzeugbriefe"})
        return {"ok": True, "gewaehrt": True, "schuld_cent": self.kredit["schuld_cent"]}

    def _kredit_tilgen(self, b: dict) -> dict:
        if self.kredit is None:
            return {"ok": False, "grund": "kein_kredit"}
        betrag = min(int(b.get("betrag_cent", 0)), self.kredit["schuld_cent"])
        if betrag <= 0:
            return {"ok": False, "grund": "betrag_ungueltig"}
        rest = self.kredit["schuld_cent"] - betrag
        faellig = betrag + (self.kredit["zins_offen_cent"] if rest == 0 else 0)
        if faellig > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-faellig)
        self.kredit["schuld_cent"] = rest
        if rest == 0:
            self.kredit["zinsen_gezahlt_cent"] += self.kredit["zins_offen_cent"]
            self._schreibe("kredit_abgeloest", {"kredit": self.kredit["id"],
                                                "gezahlte_zinsen_eur": eur(self.kredit["zinsen_gezahlt_cent"]),
                                                "tag": self.spieltag})
            self.kredit = None
        return {"ok": True, "schuld_cent": rest, "gezahlt_cent": faellig}

    def _kredit_zinsen(self) -> int:
        """Ein Markttag: Zinsen auflaufen lassen, am Ende des Marktmonats abbuchen. Gibt die Abbuchung zurueck."""
        if self.kredit is None:
            return 0
        jahr = int(self.modell["zeit"]["markttage_je_marktjahr"])
        self.kredit["zins_offen_cent"] += K.teile_gerundet(self.kredit["schuld_cent"] * self._zinssatz_promille(),
                                                           1000 * jahr)
        if self.markttag % int(self.modell["zeit"]["markttage_je_marktmonat"]) != 0:
            return 0
        zins = self.kredit["zins_offen_cent"]
        self._buche(-zins)
        self.kredit["zinsen_gezahlt_cent"] += zins
        self.kredit["zins_offen_cent"] = 0
        self._schreibe("kreditrate_gezahlt", {"kredit": self.kredit["id"], "rate_eur": eur(zins),
                                              "zinsanteil_eur": eur(zins), "restschuld_eur": eur(self.kredit["schuld_cent"])})
        return zins

    def _aufbereitung_fertig(self, p: dict) -> None:
        auftrag = p.pop("aufbereitung_auftrag")
        cfg = self.modell["aufbereitung"]
        umfang = auftrag["umfang"]
        f = p["fahrzeug"]
        m = self._mitarbeiter(auftrag.get("mitarbeiter"))
        if m is not None:
            self._aufbereiter_fertig(m, p, auftrag)
        for bt in cfg["umfang"][umfang]["hebt_optikstufen"]:
            alt = int(f["zustand"].get(bt, 2))
            f["zustand"][bt] = max(int(cfg["beste_erreichbare_stufe"][umfang]), alt - int(cfg["stufen_hebung"][umfang]))
        f["aufbereitung"] = umfang
        nachher = cent(P.marktwert(self._fahrzeug(f), self._tag(), self.markt, modell=self.modell,
                                   kanon=self.kanon)["marktwert_eur"])
        vorher = int(auftrag["wert_vorher_cent"])
        self._schreibe("aufbereitung_abgeschlossen", {
            "fahrzeug": p["id"], "kosten_eur": eur(auftrag["kosten_cent"]),
            "dauer_tage": -(-int(auftrag["dauer"]) // self.faktor),
            "preiswirkung_prozent": K.teile_gerundet((nachher - vorher) * 10000, vorher) if vorher else 0})

    def _probefahrt(self, b: dict) -> dict:
        """Probefahrt als Pruefstufe (K9 pruefschritte kaltstart und probefahrt). Ohne 'selbst' die Hausrunde mit
        dem Verkaeufer: jede Baugruppe der Stufe ist mit ihrer Trefferwahrscheinlichkeit geprueft (fester Seed je
        Angebot und Baugruppe), der Rest bleibt sichtbar offen. Mit 'selbst' (die Fahrt in der Welt) ist genau das
        geprueft, was der Spieler wirklich getestet hat, dazu die Elektrik beim Anlassen. Ohne gueltige HU kostet
        sie ein Kurzzeitkennzeichen (K1 nebenkosten). Vorschlag (Claude)."""
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        if self._fake_vor_ort(a, "probefahrt"):
            return {"ok": True, "zurueckgezogen": True}
        if not self.konfig["pruefstufen_getrennt"]:
            return {"ok": False, "grund": "probefahrt_nicht_vorgesehen"}
        if a.get("probefahrt"):
            return {"ok": False, "grund": "schon_probegefahren"}
        if a["fahrzeug"]["einkaufsquelle"] in OHNE_PROBEFAHRT:
            return {"ok": False, "grund": "keine_probefahrt"}
        selbst = b.get("selbst")
        if selbst is not None and (not isinstance(selbst, list) or any(x not in PROBEFAHRT_TREFFER for x in selbst)):
            return {"ok": False, "grund": "bauteil_unbekannt"}
        kosten = 0 if a["fahrzeug"].get("hu_gueltig", True) or self.haendlerkennzeichen_gilt() \
            else cent(self.modell["nebenkosten"]["kurzzeitkennzeichen_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if kosten:
            self._buche(-kosten)
        nr = _nummer(a["id"])
        if selbst is None:
            deckt = [bt for bt, treffer in PROBEFAHRT_TREFFER.items()
                     if P._gleichverteilt(self.seed, "probefahrt", nr, bt) * 100 < self._mit_bonus(treffer)]
        else:
            deckt = list(selbst) + ["elektrik"]
        a["probefahrt"] = True
        a["geprueft_bauteile"] = self._vereinige(a.get("geprueft_bauteile", []), deckt)
        befunde = [bt for bt in P.STANDARDZUSTAND if bt in deckt and a["fahrzeug"]["zustand"].get(bt, 2) >= 3]
        self._schreibe("probefahrt_durchgefuehrt", {"fahrzeug": a["id"], "mit": "spieler" if selbst is not None
                                                    else "verkaeufer", "zweck": "eigene_pruefung",
                                                    "auffaelligkeiten": befunde})
        for schritt in ("kaltstart", "probefahrt"):  # K9: die Probefahrt beginnt mit dem Kaltstart
            self._mangelhinweise_suchen(a, schritt)
        return {"ok": True, "befunde": befunde, "geprueft": self._vereinige([], deckt), "kosten_cent": kosten}

    # ------------------------------------------------------------------ Diagnose-Meisterschaft (K9, AP17)
    @staticmethod
    def _diagnose_neu() -> dict:
        return {"stufe": 1, "besichtigungen": 0, "kaeufe": 0, "fenster": [], "serie": 0}

    def _mit_bonus(self, treffer: int) -> int:
        """Trefferwahrscheinlichkeit plus Diagnosebonus, hoechstens 97 (nichts ist sicher)."""
        bonus = DIAGNOSEBONUS[int(self.diagnose["stufe"]) - 1] if self.konfig.get("diagnose", False) else 0
        return min(97, int(treffer) + bonus) if bonus else int(treffer)

    @staticmethod
    def betrug_offen(f: dict) -> list[str]:
        """Betrugsmuster, die am Fahrzeug stecken und noch nicht aufgedeckt sind (feste Reihenfolge)."""
        muster = []
        if f.get("tacho_manipuliert") and not f.get("tacho_nachgewiesen"):
            muster.append("tachomanipulation")
        if f.get("unfall", "keine") != "keine" and not f.get("unfall_offengelegt", True):
            muster.append("unfall_verschwiegen")
        return muster

    def mangelarten(self, a: dict) -> list[dict]:
        """AP54: welche Mangelart aus K9 hinter jeder mangelhaften Baugruppe (Stufe 3 oder schlechter) steckt, fest
        je Angebot und Baugruppe gewuerfelt. Nur lesen; leer ohne den Schalter mangelhinweise. Die Preiswirkung bleibt
        die der Zustandsstufe - die Mangelart erklaert, was der Spieler findet. Vorschlag (Claude)."""
        if not self.konfig.get("mangelhinweise", False):
            return []
        nr, aus = _nummer(a["id"]), []
        for bt in P.STANDARDZUSTAND:
            arten = MANGELARTEN.get(bt, [])
            if not arten or int(a["fahrzeug"]["zustand"].get(bt, 2)) < 3:
                continue
            i = min(len(arten) - 1, int(P._gleichverteilt(self.seed, "mangelart", nr, bt) * len(arten)))
            aus.append(dict(arten[i], bauteil=bt))
        return aus

    def _mangelhinweise_suchen(self, a: dict, schritt: str) -> None:
        """AP54: Hinweise der Mangelarten (K9 mangelarten.hinweise) wie die Betrugshinweise: jeder mit seiner
        Erkennbarkeit plus Diagnosebonus. Der erste gefundene Hinweis eines Mangels schreibt mangel_entdeckt."""
        nr = _nummer(a["id"])
        for m in self.mangelarten(a):
            for i, (s, erkennbar, _art) in enumerate(m["hinweise"]):
                hid = f"{m['id']}_{i + 1}"
                if s != schritt or hid in a.get("mangelhinweise", []):
                    continue
                if P._gleichverteilt(self.seed, "mangelhinweis", nr, hid) * 100 < self._mit_bonus(erkennbar):
                    erster = not any(h.startswith(m["id"] + "_") for h in a.get("mangelhinweise", []))
                    a.setdefault("mangelhinweise", []).append(hid)
                    if erster:
                        self._schreibe("mangel_entdeckt", {"fahrzeug": a["id"], "bauteil": m["bauteil"],
                                                           "mangel": m["mangel"], "schwere": m["schwere"],
                                                           "entdeckt_durch": schritt})

    def _hinweise_suchen(self, a: dict, schritt: str) -> list[str]:
        """Hinweise eines Pruefschritts auf Betrug (K9 betrugsmuster.hinweise): jeder ist mit seiner Erkennbarkeit
        plus Diagnosebonus sichtbar (fester Seed je Angebot und Hinweis). Danach: Verdacht oder Nachweis."""
        f, nr, neu = a["fahrzeug"], _nummer(a["id"]), []
        for muster in self._muster_offen(a):
            for i, (s, erkennbar, art) in enumerate(self._hinweistabelle(muster)):
                hid = f"{muster}_{i + 1}"
                if s != schritt or hid in a.get("hinweise", []):
                    continue
                if P._gleichverteilt(self.seed, "hinweis", nr, hid) * 100 < self._mit_bonus(erkennbar):
                    a.setdefault("hinweise", []).append(hid)
                    neu.append(hid)
                    self._schreibe("hinweis_erkannt", {"fahrzeug": a["id"], "hinweis": hid, "art": art,
                                                       "pruefschritt": schritt, "vor_kauf": True})
        for muster in self._muster_offen(a):
            if a.get("zurueckgezogen"):
                break
            eigene = [h for h in a.get("hinweise", []) if h.startswith(muster + "_")]
            tabelle = self._hinweistabelle(muster)
            messbar = [h for h in eigene if tabelle[int(h.rsplit("_", 1)[1]) - 1][2] == "messbar"]
            if muster not in BETRUGSHINWEISE:  # AP39: ein messbarer Hinweis oder zwei Hinweise
                if messbar or len(eigene) >= 2:
                    self._betrug_nachgewiesen(a, muster, schritt)
            elif messbar or (muster == "unfall_verschwiegen" and len(eigene) >= 2):
                self._betrug_nachgewiesen(a, muster, schritt)
            elif muster == "tachomanipulation" and len(eigene) >= 2 and not a.get("verdacht_tacho"):
                a["verdacht_tacho"] = True
                self._schreibe("tachomanipulation_vermutet", {"fahrzeug": a["id"], "hinweise": eigene,
                                                              "pruefstufe": self.pruefstufe(a)})
        return neu

    def _betrug_nachgewiesen(self, a: dict, muster: str, schritt: str) -> None:
        """Nachweis vor dem Kauf: das Fahrzeug gilt als offengelegt (Marktwert sinkt nach K1 historie), der
        Verkaeufer geht mit der Forderung im selben Verhaeltnis herunter. Vorschlag (Claude)."""
        if muster not in BETRUGSHINWEISE:
            self._betrug_neu_nachgewiesen(a, muster)
            return
        f = a["fahrzeug"]
        h = self.modell["historie"]
        if muster == "tachomanipulation":
            f["tacho_nachgewiesen"] = True
            faktor = float(h["tachomanipulation"]["faktor_nach_nachweis"])
            self._schreibe("tachomanipulation_nachgewiesen", {
                "fahrzeug": a["id"], "beweis": schritt, "vor_kauf": True,
                "abweichung_km": int(f.get("km_echt") or f["km"]) - int(f["km"])})
        else:
            f["unfall_offengelegt"] = True
            bagatelle = f["unfall"] == "bagatelle" and float(f.get("unfall_reparaturkosten_eur", 0)) <= \
                float(h["unfall_deklariert"]["bagatellgrenze_reparaturkosten_eur"])
            faktor = 1.0 if bagatelle else float(h["unfall_deklariert"].get(f["unfall"], 1.0))
            self._schreibe("unfallschaden_verschwiegen_entdeckt", {"fahrzeug": a["id"], "schwere": f["unfall"],
                                                                   "quelle": schritt, "vor_kauf": True})
        a.setdefault("betrug_erkannt", []).append(muster)
        zehntausendstel = int(round(faktor * 10000))
        a["forderung_cent"] = K.teile_gerundet(a["forderung_cent"] * zehntausendstel, 10000)
        a["marktwert_cent"] = K.teile_gerundet(a["marktwert_cent"] * zehntausendstel, 10000)

    # ------------------------------------------------------------------ Nebenquests (K4, AP41)
    def _nebenquests_tag(self) -> None:
        """Je Spieltag, in der Reihenfolge von quests.json: Angebot, sobald Rang und Freischaltung erfuellt sind;
        nicht angenommene Angebote verfallen; bei angenommenen zaehlen Schritte und Abschluss nur mit Ereignissen
        ab der Annahme; nach der Frist ist der Auftrag gescheitert. Vorschlag (Claude) nach K4."""
        stufen = [x["id"] for x in self.modell["fortschritt_referenz"]["stufen"]]
        ereignisse = self.protokoll.ereignisse
        spielbar = self.quests.get("nebenquests_spielbar", [])
        if self.konfig.get("nebenquest_ereignisse", False):  # AP53: mit den neuen Ereignissen spielbar
            spielbar = spielbar + self.quests.get("nebenquests_spielbar_ereignisse", [])
        for q in self.quests["nebenquests"]:
            qid = q["id"]
            z = self.nebenquests.get(qid)
            if z is None:
                if qid not in spielbar:
                    continue
                rang = stufen.index(q["rang_min"]) if q.get("rang_min") in stufen else 0
                if self.rang_index() < rang or not self._erfuellt(q["freischaltung"]):
                    continue
                self.nebenquests[qid] = {"status": "angeboten", "seit": self.spieltag, "ab_nr": 0, "schritte": []}
                self._schreibe("auftrag_angeboten", {"auftrag": qid, "art": q["art"], "anlass": q["anlass_de"],
                                                     "auftraggeber": q["auftraggeber"], "frist_tage": q["dauer_spieltage"],
                                                     "praemie_eur": self._nebenquest_praemie(q)})
            elif z["status"] == "angeboten":
                if self.spieltag - z["seit"] >= NEBENQUEST_ANGEBOT_SPIELTAGE:
                    z["status"] = "verfallen"
                    self._schreibe("auftrag_abgelehnt", {"auftrag": qid, "grund": "verfallen"})
            elif z["status"] == "angenommen":
                seit = [e for e in ereignisse if e["nr"] > z["ab_nr"]]
                for i, st in enumerate(q["schritte"]):
                    if st["id"] not in z["schritte"] and K.erfuellt(st["trigger"], seit, self.statistiken, self.spieltag):
                        z["schritte"].append(st["id"])
                        self._schreibe("auftragsschritt_erfuellt", {"auftrag": qid, "schritt": i + 1,
                                                                    "von_schritten": len(q["schritte"]), "fahrzeug": ""})
                if K.erfuellt(q["abschluss"], seit, self.statistiken, self.spieltag):
                    z["status"] = "erfuellt"
                    praemie = cent(self._nebenquest_praemie(q))
                    if praemie:
                        self._buche(praemie)
                    self._schreibe("auftrag_erfuellt", {"auftrag": qid, "praemie_eur": eur(praemie),
                                                        "dauer_tage": self.spieltag - z["seit"], "reputationswirkung": "keine"})
                elif self.spieltag - z["seit"] > int(q["dauer_spieltage"]):
                    z["status"] = "gescheitert"
                    self._schreibe("auftrag_gescheitert", {"auftrag": qid, "grund": "frist", "folge": ""})

    @staticmethod
    def _nebenquest_praemie(q: dict) -> int:
        """Praemie in Euro, hoechstens der Belohnungsdeckel aus K4 (keine Geldquelle neben dem Handel)."""
        return min(int(q.get("belohnung_eur", 0)), int(q.get("belohnungsdeckel_eur", 0)))

    def _nebenquest(self, b: dict) -> dict:
        """Ein angebotener Auftrag wird angenommen oder abgelehnt."""
        if not self.konfig.get("nebenquests", False) or not self.quests:
            return {"ok": False, "grund": "nicht_vorgesehen"}
        qid = b.get("auftrag", "")
        z = self.nebenquests.get(qid)
        if z is None or z["status"] != "angeboten":
            return {"ok": False, "grund": "nicht_angeboten"}
        q = next(x for x in self.quests["nebenquests"] if x["id"] == qid)
        if b.get("annehmen", False):
            z.update(status="angenommen", seit=self.spieltag, ab_nr=len(self.protokoll.ereignisse))
            self._schreibe("auftrag_angenommen", {"auftrag": qid, "frist_tage": q["dauer_spieltage"], "tag": self.spieltag})
        else:
            z["status"] = "abgelehnt"
            self._schreibe("auftrag_abgelehnt", {"auftrag": qid, "grund": "spieler"})
        return {"ok": True}

    def nebenquests_ansicht(self) -> dict:
        """Was das Auftragsbuch zeigt: offene Angebote, laufende Auftraege mit Schritten, erledigte. Nur lesen."""
        aus = {"angeboten": [], "laufend": [], "erledigt": []}
        for q in self.quests.get("nebenquests", []) if self.quests else []:
            z = self.nebenquests.get(q["id"])
            if z is None:
                continue
            eintrag = {"id": q["id"], "status": z["status"], "seit": z["seit"], "frist": int(q["dauer_spieltage"]),
                       "schritte": [{"id": st["id"], "erfuellt": st["id"] in z["schritte"]} for st in q["schritte"]],
                       "praemie_eur": self._nebenquest_praemie(q)}
            if z["status"] == "angeboten":
                aus["angeboten"].append(eintrag)
            elif z["status"] == "angenommen":
                aus["laufend"].append(eintrag)
            else:
                aus["erledigt"].append(eintrag)
        return aus

    # ------------------------------------------------------------------ Betrugsmuster (K9, AP39)
    def _betrug_erzeugen(self, f, nr: int) -> str:
        """Welches der vier Muster ohne eigenen Code-Pfad im Angebot steckt (eigener Zufallsstrom). Ein Wasserschaden
        aus der Erzeugung (K1, 2 Prozent) wird verschwiegen: der Marktwert sieht ihn erst nach dem Nachweis."""
        if f.wasserschaden:
            f.wasserschaden = False
            return "wasserschaden"
        u = P._gleichverteilt(self.seed, "betrugsmuster", nr) * 100
        summe = 0
        for m in ("papiere_gefaelscht", "strohmann_haendler", "fake_inserat_vorkasse"):
            summe += int(BETRUG["muster"][m]["haeufigkeit_prozent"].get(f.einkaufsquelle, 0))
            if u < summe:
                return m
        return ""

    def _muster_offen(self, a: dict) -> list[str]:
        """Betrugsmuster eines Angebots, die noch nicht aufgedeckt sind: erst Tacho und Unfall, dann das AP39-Muster."""
        muster = self.betrug_offen(a["fahrzeug"])
        if a.get("betrug") and a["betrug"] not in a.get("betrug_erkannt", []):
            muster.append(a["betrug"])
        return muster

    @staticmethod
    def _hinweistabelle(muster: str) -> list:
        if muster in BETRUGSHINWEISE:
            return BETRUGSHINWEISE[muster]
        return [tuple(h) for h in BETRUG["muster"][muster]["hinweise"]]

    def _fake_vor_ort(self, a: dict, schritt: str) -> bool:
        """Ein Scheinangebot fliegt bei jedem Schritt vor Ort auf: es gibt kein Auto zu sehen (K9 Sicherheit 100)."""
        if not self.konfig.get("betrugsmuster", False) or a.get("betrug") != "fake_inserat_vorkasse" \
                or "fake_inserat_vorkasse" in a.get("betrug_erkannt", []):
            return False
        self._betrug_nachgewiesen(a, "fake_inserat_vorkasse", schritt)
        return True

    def _betrug_neu_nachgewiesen(self, a: dict, muster: str) -> None:
        """Nachweis vor dem Kauf (K9 folgen.vor_kauf_erkannt): Wasserschaden senkt Forderung und Marktwert um den
        K1-Faktor, der Strohmann gibt die Gewaehrleistungsruecklage nach, gefaelschte Papiere und Scheinangebote
        werden gemeldet und verschwinden aus der Liste."""
        a.setdefault("betrug_erkannt", []).append(muster)
        eigene = [h for h in a.get("hinweise", []) if h.startswith(muster + "_")]
        if muster == "wasserschaden":
            a["fahrzeug"]["wasserschaden"] = True
            faktor = int(round(float(self.modell["historie"]["wasserschaden_faktor"]) * 10000))
            a["forderung_cent"] = K.teile_gerundet(a["forderung_cent"] * faktor, 10000)
            a["marktwert_cent"] = K.teile_gerundet(a["marktwert_cent"] * faktor, 10000)
            self._schreibe("wasserschaden_entdeckt", {"fahrzeug": a["id"], "hinweise": eigene, "tage_nach_kauf": 0})
        elif muster == "strohmann_haendler":
            g = self.modell["gewaehrleistung"]
            satz = int(round(float(g["ruecklage_satz_vom_verkaufspreis"]) * 1000))
            nachlass = max(cent(g["ruecklage_min_eur"]), min(cent(g["ruecklage_max_eur"]),
                                                             K.teile_gerundet(a["forderung_cent"] * satz, 1000)))
            a["forderung_cent"] = max(0, a["forderung_cent"] - nachlass)
            self._schreibe("angebot_angefragt", {"angebot": a["id"], "frage": "name_im_brief",
                                                 "antwort_glaubwuerdig": False})
        else:
            if muster == "papiere_gefaelscht":
                self._schreibe("papiere_gefaelscht_entdeckt", {"fahrzeug": a["id"], "merkmal": "papiere_passen_nicht",
                                                               "vor_kauf": True})
                self._schreibe("anzeige_erstattet", {"gegen": "verkaeufer", "sachverhalt": "urkundenfaelschung",
                                                     "fahrzeug": a["id"]})
            else:
                self._schreibe("fake_inserat_erkannt", {"angebot": a["id"], "indizien": eigene, "gemeldet": True})
            a["zurueckgezogen"] = True
            if a in self.angebote:
                self.angebote.remove(a)

    def _betrug_folge_planen(self, fid: str, a: dict) -> None:
        """Uebersehener Wasserschaden oder gefaelschte Papiere: die Folge kommt nach einer gestreuten Zahl Spieltage."""
        r = BETRUG["regeln"]
        von, bis = r["wasserschaden_spaetfolge_spieltage" if a["betrug"] == "wasserschaden" else "papiere_polizei_spieltage"]
        tage = int(von) + min(int(bis) - int(von), int(P._gleichverteilt(self.seed, "betrug_folge", _nummer(a["id"]))
                                                        * (int(bis) - int(von) + 1)))
        self.betrug_folgen.append({"fahrzeug": fid, "muster": a["betrug"], "kauftag": self.spieltag,
                                   "spieltag": self.spieltag + tage})

    def _betrug_tag(self) -> None:
        """Je Spieltag: faellige Folgen. Wasserschaden am Hof senkt den Wert (K1 Faktor), verkauft zahlt der Betrieb
        einen Teil zurueck und verliert Ruf; gefaelschte Papiere: das Auto wird sichergestellt, verkauft zahlt der
        Betrieb den Kaufpreis zurueck (K9 folgen.nach_kauf_entdeckt)."""
        r = BETRUG["regeln"]
        rest = []
        for x in self.betrug_folgen:
            if x["spieltag"] > self.spieltag:
                rest.append(x)
                continue
            p = self._suche(self.bestand, x["fahrzeug"])
            v = next((v for v in self.verkauft if v["id"] == x["fahrzeug"]), None)
            if p is not None and self._blockiert(p):
                rest.append(dict(x, spieltag=self.spieltag + 1))  # erst wenn das Auto frei ist
                continue
            tage = self.spieltag - x["kauftag"]
            if x["muster"] == "wasserschaden":
                if p is not None:
                    p["fahrzeug"]["wasserschaden"] = True
                elif v is not None:
                    self._buche(-K.teile_gerundet(v["vk_cent"] * int(r["wasserschaden_reklamation_promille"]), 1000))
                    self._ruf_aendern(int(r["wasserschaden_ruf"]), "wasserschaden", "wasserschaden_entdeckt")
                self._schreibe("wasserschaden_entdeckt", {"fahrzeug": x["fahrzeug"], "hinweise": [],
                                                          "tage_nach_kauf": tage})
            else:
                if p is not None:
                    self.bestand.remove(p)
                elif v is not None:
                    self._buche(-v["vk_cent"])
                    self._ruf_aendern(int(r["papiere_ruf"]), "papiere_gefaelscht", "papiere_gefaelscht_entdeckt")
                self._schreibe("papiere_gefaelscht_entdeckt", {"fahrzeug": x["fahrzeug"], "merkmal": "fahndung",
                                                               "vor_kauf": False})
                self._schreibe("anzeige_erstattet", {"gegen": "verkaeufer", "sachverhalt": "hehlerei",
                                                     "fahrzeug": x["fahrzeug"]})
        self.betrug_folgen = rest

    def _pruefschritt(self, b: dict) -> dict:
        """Ein einzelner Pruefschritt am Angebot (K9 pruefschritte): Papiere, Historienabgleich, Lackschichtmessung,
        Fehlerspeicher. Bezahlt sofort, Ergebnis sofort; deckt Baugruppen und Betrugshinweise auf."""
        if not self.konfig.get("diagnose", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        schritt = b.get("schritt")
        betrug = self.konfig.get("betrugsmuster", False)
        art = PRUEFSCHRITTE.get(schritt) or (BETRUG["schritte"].get(schritt) if betrug else None)
        if art is None:
            return {"ok": False, "grund": "schritt_unbekannt"}
        if schritt in a.get("schritte", []):
            return {"ok": False, "grund": "schon_geprueft"}
        werkstatt = ("lackschichtmessung", "fehlerspeicher", "unterbodenpruefung") if betrug else \
            ("lackschichtmessung", "fehlerspeicher")
        if schritt in werkstatt and a["fahrzeug"]["einkaufsquelle"] in OHNE_WERKSTATT:
            return {"ok": False, "grund": "kein_zugriff"}
        if betrug and schritt not in BETRUG["regeln"]["vor_ort_schritte_ohne_besuch"] and self._fake_vor_ort(a, schritt):
            return {"ok": True, "zurueckgezogen": True, "befunde": [], "hinweise": [], "kosten_cent": 0}
        kosten = cent(art["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if kosten:
            self._buche(-kosten)
        return dict(self._schritt_ausfuehren(a, schritt, art["treffer"]), ok=True, kosten_cent=kosten)

    def _schritt_ausfuehren(self, a: dict, schritt: str, treffer: dict) -> dict:
        nr = _nummer(a["id"])
        deckt = [bt for bt, t in treffer.items() if P._gleichverteilt(self.seed, schritt, nr, bt) * 100 < self._mit_bonus(t)]
        a["schritte"] = list(a.get("schritte", [])) + [schritt]
        if deckt:
            a["geprueft_bauteile"] = self._vereinige(a.get("geprueft_bauteile", []), deckt)
        befunde = [bt for bt in P.STANDARDZUSTAND if bt in deckt and a["fahrzeug"]["zustand"].get(bt, 2) >= 3]
        vorher = list(a.get("betrug_erkannt", []))
        hinweise = self._hinweise_suchen(a, schritt)
        self._mangelhinweise_suchen(a, schritt)
        if schritt == "papierpruefung":
            self._schreibe("papiere_geprueft", {"fahrzeug": a["id"], "dokumente": ["zb1", "zb2", "serviceheft", "hu_bericht"],
                                                "widersprueche": len(hinweise), "dauer_minuten": PRUEFSCHRITTE[schritt]["minuten"]})
        elif schritt == "nachfrage_telefon":
            self._schreibe("angebot_angefragt", {"angebot": a["id"], "frage": "halter_historie_besichtigung",
                                                 "antwort_glaubwuerdig": not hinweise})
        elif schritt in PRUEFSCHRITTE or schritt in BETRUG["schritte"]:
            neu = [m for m in a.get("betrug_erkannt", []) if m not in vorher]
            self._schreibe("gegenprobe_durchgefuehrt", {
                "fahrzeug": a["id"], "muster": neu[0] if neu else "keins", "mittel": schritt,
                "ergebnis": "nachgewiesen" if neu else "unauffaellig",
                "kosten_eur": (PRUEFSCHRITTE.get(schritt) or BETRUG["schritte"][schritt])["kosten_eur"]})
        return {"befunde": befunde, "hinweise": hinweise, "geprueft": self._vereinige([], deckt)}

    def routine_frei(self, routine: str) -> bool:
        r = PRUEFROUTINEN.get(routine)
        return bool(r) and self.konfig.get("diagnose", False) and self.diagnose["besichtigungen"] >= r["besichtigungen"] \
            and self.diagnose["stufe"] >= r["stufe"]

    def _pruefroutine(self, b: dict) -> dict:
        """Pruefroutine in einem Klick (K9 pruefroutinen): Kurzrunde = Sichtpruefung und Kaltstart, Hausrunde dazu
        Probefahrt mit dem Verkaeufer und Papiere. Gleiche Wuerfe wie die Einzelschritte, weniger Zeit."""
        if not self.konfig.get("diagnose", False):
            return {"ok": False, "grund": "nicht_vorgesehen"}
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        if self._fake_vor_ort(a, "pruefroutine"):
            return {"ok": True, "zurueckgezogen": True}
        routine = b.get("routine")
        if routine not in PRUEFROUTINEN:
            return {"ok": False, "grund": "routine_unbekannt"}
        if not self.routine_frei(routine):
            return {"ok": False, "grund": "routine_gesperrt"}
        if a.get("geprueft"):
            return {"ok": False, "grund": "schon_geprueft"}
        kasse_vorher = self.kasse_cent
        schritte = 2
        befunde = list(self._pruefen({"angebot": a["id"]})["befunde"])
        befunde += self._schritt_ausfuehren(a, "kaltstart", KALTSTART_TREFFER)["befunde"]
        if routine == "haus":
            schritte = 4
            if not a.get("probefahrt") and a["fahrzeug"]["einkaufsquelle"] not in OHNE_PROBEFAHRT:
                pf = self._probefahrt({"angebot": a["id"]})
                befunde += pf.get("befunde", [])
            if "papierpruefung" not in a.get("schritte", []):
                befunde += self._schritt_ausfuehren(a, "papierpruefung", {})["befunde"]
        r = PRUEFROUTINEN[routine]
        kosten = kasse_vorher - self.kasse_cent
        self._schreibe("pruefroutine_angewendet", {
            "routine": r["id"], "fahrzeug": a["id"], "schritte": schritte,
            "dauer_minuten": K.teile_gerundet(int(r["minuten"]) * (100 - int(r["zeitgewinn_prozent"])), 100),
            "kosten_eur": eur(kosten)})
        return {"ok": True, "befunde": [bt for bt in P.STANDARDZUSTAND if bt in befunde],
                "hinweise": list(a.get("hinweise", [])), "kosten_cent": kosten}

    def _diagnose_kauf(self, a: dict) -> None:
        """Nach dem Kauf zaehlt, was vorher erkannt war: Maengel (Baugruppen ab Stufe 3) und Betrug. Daraus die
        Hinweisquote der letzten 20 Kaeufe, die Serie ohne uebersehenen Betrug und die Stufe (steigt nur)."""
        d, f = self.diagnose, a["fahrzeug"]
        maengel = [bt for bt in P.STANDARDZUSTAND if f["zustand"].get(bt, 2) >= 3]
        erkannt = [bt for bt in maengel if bt in a.get("geprueft_bauteile", [])]
        offen = self._muster_offen(a)
        aufgedeckt = list(a.get("betrug_erkannt", []))
        d["fenster"] = (d["fenster"] + [[len(erkannt) + len(aufgedeckt), len(maengel) + len(aufgedeckt) + len(offen)]])[-DIAGNOSE_FENSTER:]
        d["kaeufe"] += 1
        d["serie"] = 0 if offen else d["serie"] + 1
        stufe = self.diagnose_stufe_moeglich()
        if stufe > d["stufe"]:
            d["stufe"] = stufe
            self._schreibe("meisterschaftsstufe_erreicht", {"bereich": "diagnose", "stufe": stufe,
                                                            "diagnosebonus": DIAGNOSEBONUS[stufe - 1]})

    def hinweisquote(self) -> int | None:
        """Erkannt gegen vorhanden ueber die letzten 20 Kaeufe in Prozent; None ohne Maengel im Fenster."""
        erkannt = sum(x[0] for x in self.diagnose["fenster"])
        gesamt = sum(x[1] for x in self.diagnose["fenster"])
        return K.teile_gerundet(erkannt * 100, gesamt) if gesamt else None

    def diagnose_stufe_moeglich(self) -> int:
        d, quote = self.diagnose, self.hinweisquote()
        stufe = 1
        for st, kaeufe, mindest in DIAGNOSE_STUFEN:
            if d["kaeufe"] >= kaeufe and quote is not None and quote >= mindest:
                stufe = st
        if stufe == 4 and d["serie"] >= DIAGNOSE_SERIE_STUFE5:
            stufe = 5
        return max(stufe, int(d["stufe"]))

    def diagnose_ansicht(self) -> dict:
        """Fuer Anzeige und Textmodus: Stufe, Bonus, Quote, Serie, Besichtigungen, freie Routinen. Nur lesen."""
        d = self.diagnose
        return {"stufe": d["stufe"], "bonus": DIAGNOSEBONUS[d["stufe"] - 1], "hinweisquote": self.hinweisquote(),
                "kaeufe": d["kaeufe"], "serie": d["serie"], "besichtigungen": d["besichtigungen"],
                "routinen": [r for r in PRUEFROUTINEN if self.routine_frei(r)]}

    def _kaufen(self, b: dict) -> dict:
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        preis = int(b.get("preis_cent", 0))
        if preis < a["forderung_cent"]:
            return {"ok": False, "grund": "preis_zu_niedrig"}
        if preis > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if self.hof_voll():
            return {"ok": False, "grund": "hof_voll"}
        # Wer fuer eine Werkstattpruefung oder ein Gutachten bezahlt hat, dem haelt der Verkaeufer das Auto.
        if self.konfig["wettbewerb"] and not a.get("pruefstufen") and self._schon_weg(a):
            self.angebote.remove(a)
            self._schreibe("kauf_abgelehnt", {"angebot": a["id"], "grund": "schon_verkauft",
                                              "geforderter_preis_eur": eur(a["forderung_cent"])})
            return {"ok": True, "gekauft": False, "grund": "schon_verkauft"}
        if a.get("betrug") == "fake_inserat_vorkasse":
            # K9: Zahlung ohne Besichtigung - das Geld ist weg, ein Auto gab es nie (vollstaendig vermeidbar)
            self.angebote.remove(a)
            self._buche(-preis)
            self._schreibe("vorkasse_verloren", {"angebot": a["id"], "betrag_eur": eur(preis), "anzeige_erstattet": True})
            return {"ok": True, "gekauft": False, "grund": "vorkasse_verloren"}
        self.angebote.remove(a)
        self._buche(-preis)
        if self.konfig.get("diagnose", False):
            self._diagnose_kauf(a)
        self._wochenbuch["einkaeufe"] += 1
        self.zaehler["fahrzeug"] += 1
        fid = f"f{self.zaehler['fahrzeug']}"
        f = dict(a["fahrzeug"], einkaufspreis_eur=preis / 100.0, kanaele=list(self.konfig["kanaele"]),
                 fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
        self._ohne_inserat(f)
        self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": preis, "reparatur_cent": 0,
                             "standkosten_cent": 0, "eingang_markttag": self.markttag,
                             "inserat_cent": None, "angebot": a["id"], "_woche": 0})
        self.markt.melde_kauf(f["segment"], self.markttag)
        if a.get("betrug") in ("wasserschaden", "papiere_gefaelscht") and a["betrug"] not in a.get("betrug_erkannt", []):
            self._betrug_folge_planen(fid, a)
        mw = a["marktwert_cent"]
        self._schreibe("fahrzeug_gekauft", {
            "fahrzeug": fid, "verkaeufer": a["id"], "quelle": f["einkaufsquelle"], "kaufpreis_eur": eur(preis),
            "marktwert_eur": eur(mw), "abschlag_prozent": K.teile_gerundet((mw - preis) * 10000, mw) if mw else 0,
            "tag": self.spieltag})
        if "schaetzung_cent" in a:
            # K9 Abschnitt 11: die eigene Schaetzung wird nach dem Kauf gegen den Marktwert aufgeloest.
            self.bestand[-1]["schaetzung_cent"] = a["schaetzung_cent"]
            self._schreibe("wertschaetzung_aufgeloest", {
                "fahrzeug": fid, "geschaetzter_wert_eur": eur(a["schaetzung_cent"]), "marktwert_eur": eur(mw),
                "abweichung_prozent": K.teile_gerundet((a["schaetzung_cent"] - mw) * 100, mw) if mw else 0})
        return {"ok": True, "fahrzeug": fid}

    def _ablehnen(self, b: dict) -> dict:
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        self.angebote.remove(a)
        self._schreibe("kauf_abgelehnt", {"angebot": a["id"], "grund": "nicht_interessant",
                                          "geforderter_preis_eur": eur(a["forderung_cent"])})
        return {"ok": True}

    def _schaetzen(self, b: dict) -> dict:
        a = self._suche(self.angebote, b.get("angebot"))
        if a is None:
            return {"ok": False, "grund": "angebot_unbekannt"}
        wert = int(b.get("wert_cent", 0))
        if wert <= 0:
            return {"ok": False, "grund": "wert_ungueltig"}
        a["schaetzung_cent"] = wert
        stufe = self.pruefstufe(a)
        self._schreibe("wertschaetzung_abgegeben", {"fahrzeug": a["id"], "geschaetzter_wert_eur": eur(wert),
                                                    "pruefstufe": stufe})
        return {"ok": True}

    # ------------------------------------------------------------------ Anzeige-Hilfen (nur lesen, 03 Abschnitt 4)
    def angebot_info(self, aid: str) -> dict | None:
        """Was die Einkaufsboerse zu einem Angebot zeigt: Grenzpreis (K1), genau ein sichtbares Risiko,
        Anzeigentext aus den Floskeln (K9 Abschnitt 3) und die Wegzeit der Quelle. Aendert nichts."""
        a = self._suche(self.angebote, aid)
        if a is None:
            return None
        f = self._fahrzeug(a["fahrzeug"])
        nr = _nummer(a["id"])
        grenze = P.max_einkaufspreis(f, self._tag(), None, "standard", None, "eigene_werkstatt", True, self.markt,
                                     self.seed, self.modell, self.kanon)["max_einkaufspreis_eur"]
        mw, forderung = a["marktwert_cent"], a["forderung_cent"]
        intervall = int(self.modell["hu"]["intervall_monate"]) * int(self.modell["zeit"]["markttage_je_marktmonat"])
        hu_monate = max(0, intervall - int(f.hu_markttage_seit)) // int(self.modell["zeit"]["markttage_je_marktmonat"])
        risiko = None
        if not f.hu_gueltig or f.hu_ueberfaellig or hu_monate <= 3:
            risiko = {"art": "hu", "monate": 0 if (not f.hu_gueltig or f.hu_ueberfaellig) else hu_monate}
        elif mw and forderung * 100 < mw * 70:
            risiko = {"art": "preis"}
        elif f.einkaufsquelle == "import":
            risiko = {"art": "fern"}
        kandidaten = []
        if f.zustandsstufe_gesamt() >= 4:
            kandidaten.append("bastlerfahrzeug")
        if f.scheckheft:
            kandidaten.append("scheckheftgepflegt")
        if f.unfall != "keine" and not f.unfall_offengelegt:
            kandidaten.append("unfallfrei_laut_vorbesitzer")
        if mw and forderung * 100 < mw * 70:
            kandidaten.append("preis_weit_unter_markt")
        if not f.hu_gueltig:
            kandidaten.append("tuev_kein_problem")
        if f.alter_jahre >= 25:
            kandidaten.append("liebhaberfahrzeug")
        neutral = ["gekauft_wie_gesehen", "vb_festpreis", "laeuft_einwandfrei", "km_laut_tacho"]
        fueller = neutral[int(P._gleichverteilt(self.seed, "anzeige", nr) * len(neutral)) % len(neutral)]
        floskeln = kandidaten[:2] + ([fueller] if fueller not in kandidaten else [])
        wegzeit = self._wegzeit(a)
        return {"angebot": a["id"], "grenze_cent": cent(grenze), "marktwert_cent": mw, "forderung_cent": forderung,
                "risiko": risiko, "floskeln": floskeln, "wegzeit_minuten": wegzeit, "quelle": f.einkaufsquelle}

    def gespraech_ansicht(self, gid: str) -> dict | None:
        """Was der Gespraechsbildschirm zeigt (03 Abschnitt 4.4), ohne etwas zu aendern: Kopf (Typ erst nach der
        Bedarfsfrage, Stimmung, Geduld), Budget als Spanne (vor der Bedarfsfrage +-25 Prozent, danach +-8 Prozent,
        auf 100 Euro gerundet - Vorschlag Claude), offene Einwaende, Fahrzeugordner mit Luecken, die naechste
        Zugabe mit ihren Kosten und beide Ebenen der Rechnung beim aktuellen Preis samt Untergrenze."""
        g = next((x for x in self.gespraeche if x["id"] == gid), None)
        if g is None:
            return None
        s, lage, k = g["spiel"], g["lage"], g["lage"].kunde
        stimmung = next((x["id"] for x in s.vd["stimmungsstufen"]
                         if x["vertrauen_bereich"][0] <= s.vertrauen <= x["vertrauen_bereich"][1]), "")
        breite = 0.08 if s.bedarf_ermittelt else 0.25
        runde = lambda eur_wert: int(math.floor(eur_wert / 100.0 + 0.5)) * 10_000  # noqa: E731
        zugabe = s.naechste_zugabe()
        preis = cent(s.preis)
        z = self.auszeichnung(g["fahrzeug"], preis)
        return {"verhandlung": gid, "status": g["status"], "typ": k.typ if s.bedarf_ermittelt else "",
                "leitfeld": k.leitfeld if s.bedarf_ermittelt else "", "stimmung": stimmung, "geduld": s.geduld,
                "geduld_start": k.geduld, "vertrauen": s.vertrauen,
                "budget_von_cent": runde(k.budget_eur * (1 - breite)), "budget_bis_cent": runde(k.budget_eur * (1 + breite)),
                "einwaende_offen": list(s.offen), "bedarf_ermittelt": s.bedarf_ermittelt,
                "belege": [{"id": b, "vorhanden": b in lage.belege_vorhanden} for b in V.ALLE_BELEGE],
                "naechste_zugabe": {"id": zugabe[0], "aufwand_cent": cent(zugabe[1])} if zugabe else None,
                "preis_cent": preis, "angebot_cent": cent(g["angebot"]) if g["angebot"] is not None else None,
                "untergrenze_cent": cent(lage.untergrenze_eur),
                "spanne_cent": z["spanne_cent"] if z else 0,
                "bleibt_cent": (z["bleibt_cent"] - cent(s.zugestaendnis_aufwand)) if z else 0}

    def werkstatt_angebot(self, fid: str, bauteil: str, qualitaet: str = "standard") -> dict | None:
        """Kosten und Dauer eines Auftrags VOR der Entscheidung (03 Abschnitt 4.5, K10)."""
        p = self._suche(self.bestand, fid)
        if p is None or bauteil not in P.STANDARDZUSTAND or qualitaet not in self.modell["reparatur"]["qualitaetsfaktor"]:
            return None
        r = P.reparaturkosten(self._fahrzeug(p["fahrzeug"]), bauteil, qualitaet, "eigene_werkstatt", None,
                              self.modell, self.kanon)
        return {"kosten_cent": cent(r["gesamt_eur"]), "stunden": max(1, math.ceil(r["stunden"])),
                "markttage": max(1, math.ceil(r["dauer_markttage"])), "stufe_nachher": int(r["stufe_nachher"])}

    def auszeichnung(self, fid: str, preis_cent: int) -> dict | None:
        """Die zwei Ebenen beim Auszeichnen (V8): Handelsspanne und was nach Steuer, Standkosten bis zur
        Zielstandzeit und Gewaehrleistung uebrig bleibt; dazu Preislabel und Marktspanne (faire Preise)."""
        p = self._suche(self.bestand, fid)
        if p is None or preis_cent <= 0:
            return None
        f = self._fahrzeug(p["fahrzeug"])
        tag = self._tag()
        bewertung = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)
        niveau = bewertung["inseratsniveau_eur"]
        vk = preis_cent / 100.0
        steuer = cent(P.differenzbesteuerung(p["ek_cent"] / 100.0, vk, self.modell)["umsatzsteuer_eur"])
        satz = self._standort_satz(p, cent(P.standkosten(1, f, tag, self.markt, modell=self.modell, kanon=self.kanon,
                                                         wert_eur=bewertung["marktwert_eur"])["satz_eur_je_markttag"]))
        ziel = int(self.modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"])
        rest_tage = max(0, ziel - (self.markttag - p["eingang_markttag"]))
        standkosten = p["standkosten_cent"] + satz * rest_tage
        gewaehr = cent(P.gewaehrleistungsrisiko(f, vk, True, self.modell)["ruecklage_eur"])
        spanne = preis_cent - p["ek_cent"]
        schwellen = {s["id"]: s["bis_abweichung"] for s in self.modell["preislabel"]["schwellen"]}
        return {"preis_cent": preis_cent, "spanne_cent": spanne, "reparatur_cent": p["reparatur_cent"],
                "steuer_cent": steuer, "standkosten_cent": standkosten, "gewaehrleistung_cent": gewaehr,
                "bleibt_cent": spanne - p["reparatur_cent"] - steuer - standkosten - gewaehr,
                "label": P.preislabel(vk, niveau, self.modell)["label"], "niveau_cent": cent(niveau),
                "markt_von_cent": cent(niveau * (1.0 + schwellen["guter_preis"])),
                "markt_bis_cent": cent(niveau * (1.0 + schwellen["fairer_preis"])), "satz_cent": satz}

    def _reparieren(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        bauteil = b.get("bauteil")
        if bauteil not in P.STANDARDZUSTAND:
            return {"ok": False, "grund": "bauteil_unbekannt"}
        if p.get("standort"):
            return {"ok": False, "grund": "nicht_am_hof"}
        if p.get("aufbereitung_auftrag"):
            return {"ok": False, "grund": "in_arbeit"}
        if p["fahrzeug"]["zustand"].get(bauteil, 2) <= 2:
            return {"ok": False, "grund": "nicht_noetig"}
        if any(w["fahrzeug"] == p["id"] and w["bauteil"] == bauteil for w in self.werkstatt):
            return {"ok": False, "grund": "schon_beauftragt"}
        qualitaet = b.get("qualitaet", "standard")
        if qualitaet not in self.modell["reparatur"]["qualitaetsfaktor"]:
            return {"ok": False, "grund": "qualitaet_unbekannt"}
        if qualitaet == "notloesung" and bauteil in self.modell["zustand"]["technikbauteile"] \
                and self.konfig.get("mitarbeiter", False) \
                and any(m["rolle"] in ("mechaniker", "werkstattmeister") for m in self.personal["stellen"]):
            self.personal["pfusch"] += 1  # K10: angeordneter Pfusch kostet die Handwerker Stimmung
        r = P.reparaturkosten(self._fahrzeug(p["fahrzeug"]), bauteil, qualitaet, "eigene_werkstatt",
                              None, self.modell, self.kanon)
        kosten = cent(r["gesamt_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        self.zaehler["auftrag"] += 1
        wid = f"w{self.zaehler['auftrag']}"
        auftrag = {"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": kosten,
                   "rest_markttage": max(1, math.ceil(r["dauer_markttage"])), "stunden": max(1, math.ceil(r["stunden"]))}
        if qualitaet != "standard":
            auftrag["qualitaet"] = qualitaet
        self.werkstatt.append(auftrag)
        self._schreibe("werkstattauftrag_erstellt", {
            "auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil, "qualitaetsstufe": qualitaet,
            "kosten_geplant_eur": eur(kosten), "dauer_geplant_stunden": max(1, math.ceil(r["stunden"]))})
        self._werkstatt_begonnen(wid)
        return {"ok": True, "auftrag": wid}

    def _inserieren(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        preis = int(b.get("preis_cent", 0))
        if preis <= 0:
            return {"ok": False, "grund": "preis_ungueltig"}
        if p.get("lager"):
            return {"ok": False, "grund": "eingelagert"}  # K1 winterlager: kein Verkauf aus dem Lager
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
        if neuer_spieltag:
            self.uhr_minuten = TAGESUHR["beginn"]
        # 1. zeit
        if neuer_spieltag:
            self._tag_abschliessen(self.spieltag - 1)
            if self.quests and (self.spieltag - 1) % 7 == 0:
                self._woche_abschliessen((self.spieltag - 1) // 7)
            if self.quests and (self.spieltag - 1) % 84 == 0:
                self._quartal_abschliessen((self.spieltag - 1) // 84)
            if self.quests and self.konfig.get("nebenquest_ereignisse", False):
                self._buchhaltung_tag(self.spieltag - 1)
            self._schreibe("marktzeit_fortgeschritten", {"tag": self.spieltag, "markttage": self.faktor,
                                                         "faktor": self.faktor})
        tag = self._tag()
        laufend = 0
        # 2. Fixkosten des Betriebs (V8): Gebaeude, Versicherung, Software, Werbung, Buchhaltung, Inhaberentnahme
        if self.konfig["fixkosten"]:
            fix = self.fixkosten_je_markttag_cent()
            self._buche(-fix)
            laufend += fix
        # 2b. Kreditzinsen (nur mit Kredit der Regionalbank)
        self._kredit_zinsen()
        # 2c. Pacht je Marktmonat, Grundsteuer und Bewertung je Marktjahr (AP28)
        if self.konfig.get("immobilien", False):
            self._immobilien_tag()
        # 2d. Hofleitung der Zweigbetriebe je Marktmonat (AP29)
        if self.konfig.get("zweigbetriebe", False) and not self.konfig.get("mitarbeiter", False):
            self._zweig_monat()  # mit Mitarbeitern zahlt die Lohnabrechnung die Hofleitung
        # 2f. Inseratsgebuehren und Werbung je Marktmonat (AP32)
        if self.konfig.get("inserate", False):
            self._inserate_tag()
        # 2g. Markenvertrag: Gebuehr, Kontingent, Quartalsziel (AP36)
        if self.konfig.get("markenvertrag", False):
            self._marke_tag()
        # 2h. Winterlager in Spielzeit und Meldungen zu Marktwellen, je Spieltag (AP37)
        if neuer_spieltag and self.konfig.get("saisonplanung", False):
            self._lager_tag()
            self._marktwellen_tag()
        # 2i. Spaete Folgen uebersehener Betrugsmuster (AP39)
        if neuer_spieltag and self.konfig.get("betrugsmuster", False):
            self._betrug_tag()
        # 2j. Nebenquests: anbieten, Schritte, Abschluss, Fristen (AP41)
        if neuer_spieltag and self.konfig.get("nebenquests", False) and self.quests:
            self._nebenquests_tag()
        # 2e. Mitarbeiter: Lohntage, Einarbeitung, Abgang, Lohn und Stimmung je Marktmonat (AP30)
        if self.konfig.get("mitarbeiter", False):
            self._personal_tag()
        # 3. bestand: Standkosten, nach Fahrzeugnummer (eingelagerte zahlen Lagerkosten in Spielzeit, AP37)
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p.get("lager"):
                continue
            f = self._fahrzeug(p["fahrzeug"])
            wert = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            satz = self._standort_satz(p, cent(P.standkosten(1, f, tag, self.markt, modell=self.modell, kanon=self.kanon,
                                                             wert_eur=wert)["satz_eur_je_markttag"]))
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
        # 4. werkstatt, nach Auftragsnummer; mit Bau-Engine arbeitet je Hebebuehne ein Auftrag (AP26)
        buehnen = self.ausbau_summe("hebebuehnen") if self.konfig.get("ausbau", False) else None
        if self.konfig.get("mitarbeiter", False):
            self._werkstatt_mit_personal(buehnen)
        else:
            for n, w in enumerate(sorted(self.werkstatt, key=lambda x: _nummer(x["id"]))):
                if buehnen is not None and n >= buehnen:
                    break
                w["rest_markttage"] -= 1
                if w["rest_markttage"] <= 0:
                    self._werkstatt_fertig(w)
        # 4b. Baustellen, je Spieltag (AP26)
        if neuer_spieltag and self.konfig.get("ausbau", False):
            self._ausbau_tag()
        # 4c. Bau eines Zweigbetriebs, je Spieltag (AP29)
        if neuer_spieltag and self.konfig.get("zweigbetriebe", False):
            self._zweig_tag()
        # 4d. Eigene Autohaeuser und Standort-Ausbau, je Spieltag (AP48)
        if neuer_spieltag and self.konfig.get("standortbau", False):
            self._standortbau_tag()
        # 4a. Aufbereitung, nach Fahrzeugnummer
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p.get("aufbereitung_auftrag"):
                p["aufbereitung_auftrag"]["rest"] -= 1
                if p["aufbereitung_auftrag"]["rest"] <= 0:
                    self._aufbereitung_fertig(p)
        # 4b. gutachten, nach Auftragsreihenfolge
        for g in list(self.gutachten):
            g["rest"] -= 1
            if g["rest"] <= 0:
                self.gutachten.remove(g)
                self._gutachten_fertig(g["fahrzeug"])
        # 4b1. Pruefauftraege an Angeboten, in Listenreihenfolge (nur Spielmodus)
        for a in list(self.angebote):
            if a.get("pruefauftrag"):
                a["pruefauftrag"]["rest"] -= 1
                if a["pruefauftrag"]["rest"] <= 0:
                    self._pruefauftrag_fertig(a)
        # 4b2. laufende Zertifizierung
        if self.pruefung is not None:
            self.pruefung["rest"] -= 1
            if self.pruefung["rest"] <= 0:
                self._zertifizierung_fertig()
        # 4c. reklamationen, die heute faellig werden
        for r in self.reklamationen:
            if r["status"] == "geplant" and r["faellig_markttag"] <= self.markttag:
                r["status"] = "offen"
                if r.get("grund") == "taeuschung":
                    self._ruf_aendern(RUF_RUECKABWICKLUNG, "rueckabwicklung", "reklamation_eingegangen")
                self._schreibe("reklamation_eingegangen", {
                    "reklamation": r["id"], "fahrzeug": r["fahrzeug"], "kunde": r["kunde"],
                    "grund": r.get("grund", "batterie"),
                    "tage_nach_verkauf": (self.markttag - r["verkauf_markttag"]) // self.faktor,
                    "forderung_eur": eur(r["forderung_cent"])})
        # 5. angebote
        if neuer_spieltag:
            self._neue_angebote()
            if self.konfig.get("kundenwerkstatt", False):  # Anfragen der Kunden (AP34)
                self._kundenanfragen_tag()
            if self.konfig.get("rivalen", False):  # Rivalen handeln nach den neuen Angeboten (AP38)
                self._rivalen_tag()
            if self.konfig.get("einkauf", False):  # Pakete und Einkaeufer (AP33)
                self._pakete_tag()
                if self.konfig.get("mitarbeiter", False):
                    self._einkaeufer_tag()
        # 6. kunden, nach Fahrzeugnummer
        for g in list(self.gespraeche):
            if g["status"] == "offen" and self.markttag >= g["ablauf_markttag"]:
                self._gespraech_ende(g, "kunde_abgesprungen", "keine_zeit")
        in_werkstatt = {w["fahrzeug"] for w in self.werkstatt}
        for p in sorted(self.bestand, key=lambda x: _nummer(x["id"])):
            if p["inserat_cent"] is None or p["id"] in in_werkstatt or p.get("gespraech") \
                    or p.get("aufbereitung_auftrag"):
                continue
            f = self._fahrzeug(p["fahrzeug"])
            if self.konfig["ruhetag"]:
                if self.ist_ruhetag():
                    break  # sonntags kommt kein Kunde
            if self.ruf_kaeufer:
                chance = P.verkaufswahrscheinlichkeit(f, p["inserat_cent"] / 100.0, tag, self.markt,
                                                      modell=self.modell, kanon=self.kanon,
                                                      reputation=self.reputationsfaktor())["p"]
            else:
                chance = P.verkaufswahrscheinlichkeit(f, p["inserat_cent"] / 100.0, tag, self.markt,
                                                      modell=self.modell, kanon=self.kanon)["p"]
            if self.konfig["ruhetag"]:
                chance = chance * 7.0 / 6.0
            if p.get("standort"):  # Zweigbetrieb: eigene Nachfrage statt Kundenstrom des Hofs (AP29)
                st = self._standort(p["standort"])
                chance = chance * st["nachfrage_promille"] / 1000.0
                if f.segment in st["schwerpunkt"]:
                    chance = chance * SCHWERPUNKT_PROMILLE / 1000.0
            else:
                if self.konfig.get("ausbau", False) and self.ausbau_summe("kundenstrom_prozent"):
                    chance = chance * (100 + self.ausbau_summe("kundenstrom_prozent")) / 100.0
                if self.konfig.get("mitarbeiter", False) and self.verkaeufer_promille():
                    chance = chance * (1000 + self.verkaeufer_promille()) / 1000.0
            if self.konfig.get("verkaufsprodukte", False) and self.verkaufsplus["bank"]:
                chance = chance * BANK["nachfrage_promille"] / 1000.0
            if self.konfig.get("inserate", False):
                if p.get("fotos") == "profi":
                    chance = chance * PROFI_PROMILLE / 1000.0
                if self.werbung["stufe"]:
                    chance = chance * (1000 + WERBUNG[self.werbung["stufe"]]["promille"]) / 1000.0
            if self.konfig.get("markenvertrag", False) and self.marke["vertrag"] == f.marke:
                chance = chance * MARKENVERTRAG["markenvertrauen_promille"] / 1000.0
            if self.konfig.get("rivalen", False) and self.rivalen_promille(f.segment) != 1000:
                chance = chance * self.rivalen_promille(f.segment) / 1000.0
            if K.zufall(self.seed, "kunden", p["id"], self.markttag, 0) >= chance:
                continue
            if self.konfig["verkaufsgespraech"] == "spieler" and self.verhandlung:
                self._gespraech_beginnen(p, f, tag)
                continue
            self._verkaufe(p, f, tag)
        # 7b. Ruf erholt sich langsam Richtung neutral
        if neuer_spieltag and self.ruf_kaeufer and (self.spieltag - 1) % RUF_ERHOLUNG_SPIELTAGE == 0:
            self._ruf_aendern(1 if self.ruf_kaeufer < 0 else -1, "zeit", "marktzeit_fortgeschritten")
        # 7c. Haendlerrang (AP35)
        if neuer_spieltag and self.konfig.get("rangaufstieg", False):
            self._rang_pruefen()
        # 8. finanzen: Fruehwarnung, einmal je Spieltag
        if neuer_spieltag and laufend > 0:
            schwelle = laufend * int(self.konfig["warnschwelle_markttage"])
            if self.kasse_cent < schwelle:
                self._schreibe("liquiditaetswarnung", {
                    "liquiditaet_eur": eur(self.kasse_cent), "schwelle_eur": eur(schwelle),
                    "tage_bis_zahlungsunfaehigkeit": max(0, self.kasse_cent // laufend),
                    "vorschlaege": ["preise_senken", "an_grosshandel_abgeben", "einkauf_pausieren"]})
        grenze = int(self.modell["finanzierung"]["zahlungsunfaehig_wenn_liquiditaet_unter"] * 100)
        if neuer_spieltag and self.konfig["zahlungsunfaehigkeit"] and not self.pleite and self.kasse_cent < grenze:
            self.pleite = True
            self._schreibe("zahlungsunfaehigkeit_eingetreten", {
                "liquiditaet_eur": eur(self.kasse_cent), "offene_forderungen_eur": eur(-self.kasse_cent),
                "tag": self.spieltag})
        # 9. geschichte
        if self.quests:
            k3 = self.kapitel.get(3)
            if k3 and not self.rivale_preiskampf and self.spieltag >= k3["begonnen"] + 3:
                self.rivale_preiskampf = True  # K4a 3.2: fruehestens drei Spieltage nach Beginn von Akt 3
                self._schreibe("rivale_aufgetreten", {"person": "vera_halm", "anlass": "preiskampf", "fahrzeug": "",
                                                      "wirkung": "kleinwagen_kompakte_minus_6_prozent"})
            self._pruefe_geschichte()
        return self.protokoll.ereignisse[vorher:]

    def _verkaufe(self, p: dict, f: P.Fahrzeug, tag: P.Tag, vk: int | None = None) -> str:
        markttage = self.markttag - p["eingang_markttag"]
        if vk is None:
            nachlass = P.verhandlungsnachlass(K.zufall(self.seed, "kunden", p["id"], self.markttag, 1),
                                              markttage, self.konfig["kundentyp"], self.modell)
            vk = cent(p["inserat_cent"] / 100.0 * (1.0 - nachlass))
        steuer = cent(P.differenzbesteuerung(p["ek_cent"] / 100.0, vk / 100.0, self.modell)["umsatzsteuer_eur"])
        ruecklage = cent(P.gewaehrleistungsrisiko(f, vk / 100.0, True, self.modell)["ruecklage_eur"])
        self._buche(vk)
        self._quartalsbuch["umsatz"] += vk
        self._wochenbuch["verkaeufe"] += 1
        self._buche(-steuer)
        self._buche(-ruecklage)
        self.zaehler["kunde"] += 1
        kid = f"k{self.zaehler['kunde']}"
        rohertrag = vk - p["ek_cent"] - p["reparatur_cent"]
        bleibt = rohertrag - steuer - p["standkosten_cent"] - ruecklage
        if self.konfig.get("mitarbeiter", False) and not p.get("standort"):
            self._provision(p, f, rohertrag)
        self.bestand.remove(p)
        self.markt.melde_verkauf(f.segment, f.region, self.markttag)
        if self.quests and 3 in self.kapitel and not any(r.get("grund", "batterie") == "batterie"
                                                         for r in self.reklamationen):
            # Akt 3: der erste Kunde danach kommt nach sieben Spieltagen wieder (K4a 3.1; Umfang Vorschlag Claude,
            # die volle Gewaehrleistung folgt mit K10). Die Forderung ist die gebildete Ruecklage.
            self.reklamationen.append({"id": "r1", "fahrzeug": p["id"], "kunde": f"k{self.zaehler['kunde']}",
                                       "verkauf_markttag": self.markttag,
                                       "faellig_markttag": self.markttag + 7 * self.faktor,
                                       "forderung_cent": ruecklage, "status": "geplant"})
        self.verkauft.append({"id": p["id"], "kunde": kid, "vk_cent": vk, "ek_cent": p["ek_cent"],
                              "reparatur_cent": p["reparatur_cent"], "standkosten_cent": p["standkosten_cent"],
                              "steuer_cent": steuer, "ruecklage_cent": ruecklage, "rohertrag_cent": rohertrag,
                              "bleibt_uebrig_cent": bleibt, "markttage": markttage})
        self._schreibe("fahrzeug_verkauft", {
            "fahrzeug": p["id"], "kunde": kid, "verkaufspreis_eur": eur(vk), "einkaufspreis_eur": eur(p["ek_cent"]),
            "standtage": (markttage + self.faktor - 1) // self.faktor, "markttage": markttage,
            "rohertrag_eur": eur(rohertrag), "differenzbesteuerung": True, "kanal": self.konfig["kanal"]})
        if self.konfig.get("verkaufsprodukte", False):
            self._verkaufsplus_abschluss(p, f, kid, tag)
        if self.konfig.get("markenvertrag", False):
            self._marke_verkauf(p, f, vk)
        if self.konfig.get("sammlungen", False):
            self._album_verkauf(p)
        return kid

    def _albumfeld(self, album: dict, f: dict) -> str:
        """Welches Feld eines Albums ein Fahrzeug fuellt (AP55); baujahrzehnt aus Referenzjahr und Alter."""
        if album["quelle"] == "baujahrzehnt":
            jahr = int(int(self.quests.get("referenzjahr", 2026)) - float(f["alter_jahre"]))
            return f"jahrzehnt_{jahr // 10 * 10}"
        return str(f.get(album["quelle"], ""))

    def album_gefuellt(self) -> dict:
        """AP55: gefuellte Albumfelder je Achse, aus dem Protokoll (nur lesen; nach dem Laden sofort vollstaendig)."""
        aus: dict = {}
        for e in self.protokoll.ereignisse:
            if e["id"] == "albumfeld_gefuellt":
                aus.setdefault(e["parameter"]["achse"], []).append(e["parameter"]["feld"])
        return aus

    def _album_verkauf(self, p: dict) -> None:
        """AP55, K3 sammlungen: ein verkauftes Fahrzeug fuellt sein Feld in jedem spielbaren Album (Stufe gehandelt),
        einmal je Feld; ist das letzte Feld voll, ist das Album abgeschlossen. Kein Geld (K3 Leitplanke)."""
        if self._alben is None:
            self._alben = self.album_gefuellt()
        for album in ALBEN:
            feld = self._albumfeld(album, p["fahrzeug"])
            voll = self._alben.setdefault(album["achse"], [])
            if feld not in album["felder"] or feld in voll:
                continue
            voll.append(feld)
            self._schreibe("albumfeld_gefuellt", {"achse": album["achse"], "feld": feld, "fahrzeug": p["id"],
                                                  "tag": self.spieltag})
            if len(voll) == len(album["felder"]):
                self._schreibe("albumset_abgeschlossen", {"achse": album["achse"], "felder": len(voll),
                                                          "belohnung": "dekoration"})

    def sammlungen_ansicht(self) -> list[dict]:
        """AP55: je spielbarem Album die gefuellten Felder in K3-Reihenfolge (nur lesen)."""
        voll = self.album_gefuellt()
        return [{"id": a["id"], "achse": a["achse"], "felder": a["felder"],
                 "gefuellt": [x for x in a["felder"] if x in voll.get(a["achse"], [])]} for a in ALBEN]

    def _tag_abschliessen(self, spieltag: int) -> None:
        ein, aus = self._tagesbuch["einnahmen"], self._tagesbuch["ausgaben"]
        self.protokoll.schreibe(spieltag, self.markttag, "tag_abgeschlossen", {
            "tag": spieltag, "einnahmen_eur": eur(ein), "ausgaben_eur": eur(aus), "ergebnis_eur": eur(ein - aus),
            "liquiditaet_eur": eur(self.kasse_cent)})
        self._tagesbuch = {"einnahmen": 0, "ausgaben": 0}

    # ------------------------------------------------------------------ Geschichte (K4)
    def _hof_uebernehmen(self) -> None:
        """Montag, 1. Oktober: der Hof mit vier geerbten Fahrzeugen (quests.json geerbte_fahrzeuge)."""
        tag = self._tag()
        ids = []
        for g in self.quests["geerbte_fahrzeuge"]:
            werte = dict(g["fahrzeug"])
            zustand = dict(P.STANDARDZUSTAND, **werte.pop("zustand", {}))
            werte.update(zustand=zustand, alter_jahre=float(self.quests["referenzjahr"] - g["baujahr"]),
                         region=self.konfig["region"], einkaufsquelle="nachlass",
                         kanaele=list(self.konfig["kanaele"]), fotos=self.konfig["fotos"],
                         historie_offengelegt=True, beschreibung_vollstaendig=True)
            f = P.Fahrzeug(**werte)
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            buchwert = cent(mw * 0.75)
            self.zaehler["fahrzeug"] += 1
            fid = f"f{self.zaehler['fahrzeug']}"
            ids.append(fid)
            self.bestand.append({"id": fid, "fahrzeug": vars(f), "ek_cent": buchwert, "reparatur_cent": 0,
                                 "standkosten_cent": 0, "eingang_markttag": self.markttag, "inserat_cent": None,
                                 "angebot": "", "_woche": 0, "geerbt": g["id"]})
        self._schreibe("hof_uebernommen", {"hof": "autohaus_dornegg", "stellplaetze": 7, "hebebuehnen": 1,
                                           "geerbte_fahrzeuge": ids, "altlasten": ["vorgang_teichmann"]})

    def _geerbt(self, wagen: str) -> dict | None:
        return next((p for p in self.bestand if p.get("geerbt") == wagen), None)

    def _zertifizierung(self, b: dict) -> dict:
        """Pruefung zum Geprueften Haus (K4 Akt 5, Vorschlag Claude): Antrag mit Gebuehr, Ergebnis nach 14 Tagen."""
        z = b.get("zertifikat")
        if z != "geprueftes_haus":
            return {"ok": False, "grund": "zertifikat_unbekannt"}
        if 5 not in self.kapitel:
            return {"ok": False, "grund": "noch_nicht_moeglich"}
        if z in self.zertifikate:
            return {"ok": False, "grund": "schon_erworben"}
        if self.pruefung is not None:
            return {"ok": False, "grund": "pruefung_laeuft"}
        kosten = int(self.konfig["zertifizierung_kosten_cent"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        self.pruefung = {"zertifikat": z, "rest": int(self.konfig["zertifizierung_dauer_spieltage"]) * self.faktor,
                         "kosten_cent": kosten}
        return {"ok": True}

    def pruefungsmaengel(self) -> list[str]:
        """Was die Innung heute bemaengeln wuerde - Qualitaet statt Zaehler (K7 zertifikate)."""
        maengel = []
        if self.taeuschungen:
            maengel.append("taeuschung_im_verkauf")
        if any(r["status"] == "offen" for r in self.reklamationen):
            maengel.append("reklamation_offen")
        # Papiere: jedes Fahrzeug, das schon eine Woche auf dem Hof steht (neue Zugaenge haben Schonfrist)
        if any(not p.get("papiere_geprueft") and self.markttag - p["eingang_markttag"] >= 7 * self.faktor
               for p in self.bestand):
            maengel.append("papiere_ungeprueft")
        if not self.verkauft:
            maengel.append("keine_verkaeufe")
        elif sum(v["markttage"] for v in self.verkauft) > self.konfig["zertifizierung_max_standtage"] * len(self.verkauft):
            maengel.append("standzeit_zu_lang")
        return maengel

    def _zertifizierung_fertig(self) -> None:
        pr, self.pruefung = self.pruefung, None
        maengel = self.pruefungsmaengel()
        self._schreibe("zertifizierung_geprueft", {"zertifikat": pr["zertifikat"], "bestanden": not maengel,
                                                   "maengel": maengel})
        if not maengel:
            self.zertifikate.append(pr["zertifikat"])
            self._schreibe("zertifikat_erworben", {
                "zertifikat": pr["zertifikat"], "nachweise": ["offenlegung", "reklamationen", "papiere", "standzeit"],
                "kosten_eur": eur(pr["kosten_cent"])})

    def _papiere_pruefen(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        if p.get("papiere_geprueft"):
            return {"ok": False, "grund": "schon_geprueft"}
        p["papiere_geprueft"] = True
        luecken = int(p["fahrzeug"].get("historienluecken", 0))
        self._schreibe("papiere_geprueft", {"fahrzeug": p["id"], "dokumente": ["zulassung", "serviceheft", "hu_berichte"],
                                            "widersprueche": luecken, "dauer_minuten": 30})
        if luecken:
            self._schreibe("historienluecke_gefunden", {"fahrzeug": p["id"], "von_datum": 0, "bis_datum": 0,
                                                        "fehlende_belege": ["serviceheft"]})
        self._pruefe_altlast()
        return {"ok": True, "luecken": luecken}

    def _gutachten(self, b: dict) -> dict:
        p = self._suche(self.bestand, b.get("fahrzeug"))
        if p is None:
            return {"ok": False, "grund": "fahrzeug_unbekannt"}
        if p.get("gutachten") or any(g["fahrzeug"] == p["id"] for g in self.gutachten):
            return {"ok": False, "grund": "schon_beauftragt"}
        stufe = self.modell["einkauf"]["pruefstufen"]["gutachten"]
        kosten = cent(stufe["kosten_eur"])
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        self._buche(-kosten)
        p["reparatur_cent"] += kosten
        dauer = max(1, int(stufe["dauer_markttage"]))
        self.gutachten.append({"fahrzeug": p["id"], "rest": dauer})
        self._schreibe("gutachten_beauftragt", {"fahrzeug": p["id"], "gutachter": "ilka_marosch",
                                                "kosten_eur": eur(kosten), "dauer_tage": dauer})
        return {"ok": True}

    def _gutachten_fertig(self, fid: str) -> None:
        p = self._suche(self.bestand, fid)
        if p is None:
            return
        f = p["fahrzeug"]
        p["gutachten"] = True
        maengel = [bt for bt in P.STANDARDZUSTAND if f["zustand"].get(bt, 2) >= 3]
        if f.get("unfall", "keine") != "keine":
            maengel.append("unfall_" + f["unfall"])
        self._schreibe("gutachten_erhalten", {"fahrzeug": fid, "zustandsnote": max(f["zustand"].values()),
                                              "maengel": maengel, "merkantiler_minderwert_eur": 0})
        self._pruefe_altlast()

    def _pruefe_altlast(self) -> None:
        """Wagen 4: Papiere gelesen UND Gutachten da -> der Vorgang Teichmann wird sichtbar (K4a 2.6)."""
        p = self._geerbt("wagen_4")
        if p is None or not (p.get("papiere_geprueft") and p.get("gutachten")):
            return
        if any(e["id"] == "altlast_entdeckt" for e in self.protokoll.ereignisse):
            return
        self._schreibe("altlast_entdeckt", {"altlast": "vorgang_teichmann", "art": "verschwiegener_unfall",
                                            "fahrzeug": p["id"], "person": "rolf_teichmann"})

    def _option(self, auftrag: str, entscheidung: str, wahl: str) -> dict | None:
        quellen = self.quests["hauptquest"]["akte"] + self.quests["nebenquests"]
        a = next((x for x in quellen if x["id"] == auftrag), None)
        e = next((x for x in (a or {}).get("entscheidungen", []) if x["id"] == entscheidung), None)
        return next((o for o in (e or {}).get("optionen", []) if o["id"] == wahl), None)

    def _entscheiden(self, b: dict) -> dict:
        if not self.quests:
            return {"ok": False, "grund": "ohne_geschichte"}
        auftrag, entscheidung, wahl = b.get("auftrag", ""), b.get("entscheidung", ""), b.get("wahl", "")
        o = self._option(auftrag, entscheidung, wahl)
        if o is None:
            return {"ok": False, "grund": "option_unbekannt"}
        if self.konfig.get("nebenquests", False) and auftrag.startswith("nq_") \
                and self.nebenquests.get(auftrag, {}).get("status") != "angenommen":
            return {"ok": False, "grund": "auftrag_nicht_angenommen"}
        schluessel = f"{auftrag}.{entscheidung}"
        if schluessel in self.entscheidungen:
            return {"ok": False, "grund": "schon_entschieden"}
        kosten = cent(o.get("kosten_eur", 0))
        if kosten > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        if kosten:
            self._buche(-kosten)
        self.entscheidungen[schluessel] = wahl
        self.entscheidungen[entscheidung] = wahl
        rueckholbar = all(f.get("rueckholbar", True) for f in o.get("folgen", []))
        self._schreibe("quest_entscheidung_getroffen", {"auftrag": auftrag, "entscheidung": entscheidung,
                                                        "wahl": wahl, "rueckholbar": rueckholbar})
        # Regelwirkungen, die schon im Kern stehen (die uebrigen Folgen sind Text, K4 Abschnitt 6)
        if entscheidung == "wagen_vier":
            p = self._geerbt("wagen_4")
            if p is not None and wahl == "offenlegen":
                p["fahrzeug"]["unfall_offengelegt"] = True
            elif p is not None and wahl == "grosshandel":
                self._an_grosshandel(p)
            elif wahl == "verschweigen":
                self.taeuschungen += 1
        elif entscheidung == "teichmann":
            self._schreibe("altlast_bereinigt", {"altlast": "vorgang_teichmann", "weg": wahl, "kosten_eur": eur(kosten)})
        elif entscheidung == "wegwahl":
            self._schreibe("wegwahl_getroffen", {"kapitel": 5, "weg": wahl, "folgen": []})
        return {"ok": True}

    def _an_grosshandel(self, p: dict) -> None:
        gh = self.modell["grosshandel"]
        f = self._fahrzeug(p["fahrzeug"])
        mw = P.marktwert(f, self._tag(), self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
        erloes = cent(max(0.0, mw * gh["gebot_anteil_am_marktwert"] - gh["abzug_fix_eur"]))
        self._buche(erloes)
        self.bestand.remove(p)
        self._schreibe("fahrzeug_an_grosshandel_abgegeben", {
            "fahrzeug": p["id"], "erloes_eur": eur(erloes),
            "standtage": (self.markttag - p["eingang_markttag"] + self.faktor - 1) // self.faktor,
            "verlust_eur": eur(p["ek_cent"] + p["reparatur_cent"] - erloes)})

    def _szene_gesehen(self, b: dict) -> dict:
        szene = b.get("szene", "")
        if not self.quests or szene not in self.quests["hauptquest"].get("drehbuch_ausloeser", {}):
            return {"ok": False, "grund": "szene_unbekannt"}
        if szene in self.gesehen:
            return {"ok": False, "grund": "schon_gesehen"}
        self.gesehen.append(szene)
        self._schreibe("szene_gespielt", {"person": b.get("person", ""), "szene": szene, "stufe": 0,
                                          "entscheidung": self.entscheidungen.get(b.get("entscheidung", ""), "")})
        if szene == "s4_altes_angebot":
            self._schreibe("rivalenangebot_erhalten", {"person": "vera_halm", "art": "gespraech", "betrag_eur": 0,
                                                       "bedingungen": []})
        if szene == "s6_chronik":
            verkaeufe = len(self.verkauft)
            quote = K.teile_gerundet((verkaeufe - self.taeuschungen) * 100, verkaeufe) if verkaeufe else 100
            self._schreibe("epilog_erreicht", {"weg": self.entscheidungen.get("wegwahl", ""),
                                               "jahre": (self.spieltag - 1) // 336 + 1, "haendlerrang": "hinterhof",
                                               "ehrlichkeitsquote_prozent": quote})
        return {"ok": True}

    def _reklamation_bearbeiten(self, b: dict) -> dict:
        r = next((x for x in self.reklamationen if x["id"] == b.get("reklamation")), None)
        if r is None or r["status"] != "offen":
            return {"ok": False, "grund": "reklamation_unbekannt"}
        loesung = b.get("loesung")
        if loesung not in ("nacherfuellung", "ablehnen"):
            return {"ok": False, "grund": "loesung_unbekannt"}
        if r.get("grund") == "taeuschung" and loesung != "nacherfuellung":
            return {"ok": False, "grund": "rueckabwicklung_zwingend"}
        r["status"] = "erledigt"
        # Nacherfuellung zahlt die Gewaehrleistungsruecklage, die beim Verkauf schon gebucht wurde.
        kosten = r["forderung_cent"] if loesung == "nacherfuellung" else 0
        if r.get("grund") == "taeuschung":
            self._buche(-kosten)  # die Rueckabwicklung deckt keine Ruecklage
        self._schreibe("reklamation_bearbeitet", {"reklamation": r["id"], "loesung": loesung,
                                                  "kosten_eur": eur(kosten), "kunde_zufrieden": loesung == "nacherfuellung"})
        return {"ok": True}

    # ------------------------------------------------------------------ Verkaufsgespraech (K2)
    def _lage_fuer(self, p: dict, nr: int) -> V.Lage:
        """Eine Gespraechslage aus dem echten Fahrzeug - dieselben Regeln wie verhandlungssim.erzeuge_lagen,
        aber mit Einkauf, Reparatur, Standzeit und Inseratspreis aus dem Spiel."""
        vd, modell = self.verhandlung, self.modell
        tag = self._tag()
        lseed = self.seed + "|verkauf"
        f = self._fahrzeug(p["fahrzeug"])
        ek = p["ek_cent"] / 100.0
        f.einkaufspreis_eur = ek
        bewertung = P.marktwert(f, tag, self.markt, modell=modell, kanon=self.kanon)
        mw, niveau = bewertung["marktwert_eur"], bewertung["inseratsniveau_eur"]
        schild = p["inserat_cent"] / 100.0
        standtage = self.markttag - p["eingang_markttag"]
        reparatur = p["reparatur_cent"] / 100.0
        gewaehr = P.gewaehrleistungsrisiko(f, schild, True, modell)["ruecklage_eur"]
        ziel = P.zielrohertrag(mw, modell)["betrag_eur"]
        mindest = ziel * vd["gespraechskern"]["mindestrohertrag_anteil_vom_zielrohertrag"]
        hebel = 1.0 / (1.0 - modell["steuern"]["faktor_in_der_marge"])
        untergrenze = ek + hebel * (reparatur + gewaehr + mindest)
        kunde = V.erzeuge_kunde(lseed, nr, f, vd)
        if kunde.typ in V.B2B_TYPEN:
            gh = modell["grosshandel"]
            gebot = max(0.0, mw * gh["gebot_anteil_am_marktwert"] - gh["abzug_fix_eur"])
            kostendeckung = ek + hebel * reparatur
            untergrenze = gebot if standtage >= gh["angebot_ab_markttage"] else max(gebot, kostendeckung)
            gewaehr = 0.0
        pt = V._preismodell_typ(kunde.typ, vd)
        ohne = P.zahlungsbereitschaft(pt, f, tag, None, kunde.passung, False, self.markt,
                                      modell=modell, kanon=self.kanon)["zahlungsbereitschaft_eur"]
        kunde.budget_eur = ohne * (0.95 + 0.27 * V._gleichverteilt(lseed, nr, "budget2"))
        zb = P.zahlungsbereitschaft(pt, f, tag, kunde.budget_eur, kunde.passung, False, self.markt,
                                    modell=modell, kanon=self.kanon)["zahlungsbereitschaft_eur"]
        lage = V.Lage(nummer=nr, seed=lseed, fahrzeug=f, tag=tag, kunde=kunde, marktwert_eur=mw,
                      inseratsniveau_eur=niveau, schildpreis_eur=schild, einkaufspreis_eur=ek, reparatur_eur=reparatur,
                      aufbereitung_eur=0.0, standtage=standtage, standkosten_bisher_eur=p["standkosten_cent"] / 100.0,
                      gewaehrleistung_eur=gewaehr, untergrenze_eur=untergrenze, zielrohertrag_eur=ziel, zb_grund_eur=zb)
        zb_fin = P.zahlungsbereitschaft(pt, f, tag, kunde.budget_eur, kunde.passung, True, self.markt,
                                        modell=modell, kanon=self.kanon)["zahlungsbereitschaft_eur"]
        lage.finanzierungsluft_eur = max(0.0, zb_fin - zb)
        lage.belege_vorhanden = V._belege(f, lseed, nr)
        lage.betragsfaktor = V.betragsfaktor(zb, vd)
        lage.posten = V._posten(f, kunde, zb, vd, modell, tag, lage.betragsfaktor)
        lage.einwaende = V._einwandkandidaten(f, kunde, lage, vd, modell)
        lage.zb_max_eur = zb + sum(x[1] for x in lage.posten)
        lage.spanne_eur = lage.zb_max_eur - untergrenze
        return lage

    def _gespraech_beginnen(self, p: dict, f: P.Fahrzeug, tag: P.Tag) -> None:
        self.zaehler["gespraech"] += 1
        nr = self.zaehler["gespraech"]
        lage = self._lage_fuer(p, nr)
        gid = f"v{nr}"
        g = {"id": gid, "fahrzeug": p["id"], "status": "offen", "lage": lage,
             "spiel": V.Gespraech(lage, "spieler", self.verhandlung, self.modell),
             "ablauf_markttag": self.markttag + int(self.konfig["kunde_wartet_markttage"]), "angebot": None}
        p["gespraech"] = gid
        self.gespraeche.append(g)
        k = lage.kunde
        self._schreibe("kunde_erschienen", {"kunde": gid, "kundentyp": k.typ, "interesse_fahrzeug": p["id"],
                                            "budget_eur": eur(cent(k.budget_eur)), "wissen": str(k.wissen),
                                            "tag": self.spieltag})
        self._schreibe("verhandlung_begonnen", {"verhandlung": gid, "gegenueber": k.typ, "rolle": "verkauf",
                                                "fahrzeug": p["id"], "startpreis_eur": eur(p["inserat_cent"]),
                                                "marktwert_eur": eur(cent(lage.marktwert_eur))})

    def _gespraech_ende(self, g: dict, art: str, grund: str) -> None:
        g["status"] = art
        p = self._suche(self.bestand, g["fahrzeug"])
        if p is not None:
            p.pop("gespraech", None)
        if art == "kunde_abgesprungen":
            self._schreibe("kunde_abgesprungen", {"verhandlung": g["id"], "gegenueber": g["lage"].kunde.typ,
                                                  "grund": grund})
        else:
            self._schreibe("kunde_gehen_gelassen", {
                "verhandlung": g["id"], "kunde": g["id"], "grund": grund,
                "letztes_angebot_eur": eur(cent(g["angebot"] or 0.0)),
                "untergrenze_eur": eur(cent(g["lage"].untergrenze_eur))})

    def _gespraech_zug(self, b: dict) -> dict:
        g = next((x for x in self.gespraeche if x["id"] == b.get("verhandlung")), None)
        if g is None or g["status"] != "offen":
            return {"ok": False, "grund": "gespraech_unbekannt"}
        s, zug = g["spiel"], b.get("zug")
        if zug == "bedarf":
            if s.bedarf_ermittelt:
                return {"ok": False, "grund": "schon_gefragt"}
            s._bedarf()
        elif zug == "praesentation":
            if g.get("praesentiert"):
                return {"ok": False, "grund": "schon_praesentiert"}
            g["praesentiert"] = True
            vorher = list(s.offen)
            s._praesentation()
            for eid in vorher:
                if eid not in s.offen:
                    self._schreibe("einwand_vorweggenommen", {"verhandlung": g["id"], "einwand": eid, "beleg": "mappe"})
        elif zug == "antwort":
            if not s.offen:
                return {"ok": False, "grund": "kein_einwand"}
            eid = s.offen[0]
            o = next((x for x in s.katalog[eid]["antwortoptionen"] if x["id"] == b.get("option")), None)
            if o is None or not s._option_waehlbar(o, eid):
                return {"ok": False, "grund": "antwort_nicht_moeglich"}
            s._wirkung_anwenden(eid, o)
            if o["wirkung"].get("offenlegung") is False:
                self.taeuschungen += 1
            if o["wirkung"].get("ruf_kaeufer"):
                g["ruf"] = int(g.get("ruf", 0)) + int(o["wirkung"]["ruf_kaeufer"])
            self._schreibe("einwand_behandelt", {
                "verhandlung": g["id"], "einwand": eid, "weg": o["art"], "antwort": o["id"], "wirkung": o["guete"],
                "beleg_vorhanden": bool(o["wirkung"].get("braucht_beleg")),
                "eigener_aufwand_eur": eur(cent(o["wirkung"].get("eigener_aufwand_eur", 0.0))),
                "erledigt": eid not in s.offen})
        elif zug == "uebergehen":
            if not s.offen or s.katalog[s.offen[0]]["hart"]:
                return {"ok": False, "grund": "nicht_moeglich"}
            s._schliesse(s.offen[0])
        elif zug == "zugabe":
            vorher = s.zugestaendnis_aufwand
            if not s._freie_zugabe():
                return {"ok": False, "grund": "budget_erschoepft"}
            self._schreibe("zugestaendnis_gemacht", {"verhandlung": g["id"], "zugestaendnis": "zugabe",
                                                     "eigener_aufwand_eur": eur(cent(s.zugestaendnis_aufwand - vorher)),
                                                     "wahrgenommener_wert_eur": 0})
        elif zug == "forderung":
            s.runden += 1
            g["angebot"] = s.kundenforderung()
            kosten = s.kern["geduld_kosten_je_runde"]
            s.geduld -= kosten[min(s.runden - 1, len(kosten) - 1)]
            self._schreibe("gegenangebot_erhalten", {"verhandlung": g["id"], "preis_eur": eur(cent(g["angebot"])),
                                                     "stimmung": self._stimmung(s), "hinweis": ""})
        elif zug == "annehmen":
            if g["angebot"] is None:
                return {"ok": False, "grund": "kein_angebot"}
            s.nachlass += max(0.0, s.preis - g["angebot"])
            s.preis = g["angebot"]
            s.vertrauen = min(10, s.vertrauen + 1)
            g["angebot"] = None
        elif zug == "halten":
            if g["angebot"] is None:
                return {"ok": False, "grund": "kein_angebot"}
            s.vertrauen = max(0, s.vertrauen - 1)
            s.geduld -= 1
            g["angebot"] = None
        elif zug == "abschliessen":
            moeglich, grund = s.abschliessbar()
            if not moeglich:
                return {"ok": False, "grund": grund}
            a = g.get("altwagen")
            if a and a["status"] == "vereinbart" and a["anrechnung_cent"] > cent(s.preis):
                return {"ok": False, "grund": "anrechnung_ueber_preis"}
            return self._gespraech_abschluss(g)
        elif zug == "inzahlung_bewerten":
            if not g["lage"].kunde.hat_altfahrzeug:
                return {"ok": False, "grund": "kein_altfahrzeug"}
            if "altwagen" in g:
                return {"ok": False, "grund": "schon_bewertet"}
            self._altwagen_bewerten(g)
        elif zug == "inzahlung_anbieten":
            a = g.get("altwagen")
            if a is None or a["status"] == "vereinbart":
                return {"ok": False, "grund": "nicht_bewertet" if a is None else "schon_vereinbart"}
            betrag = int(b.get("betrag_cent", 0))
            if betrag <= 0:
                return {"ok": False, "grund": "betrag_ungueltig"}
            if betrag > cent(s.preis):
                return {"ok": False, "grund": "anrechnung_ueber_preis"}
            grenze = self.stellplatz_grenze()
            if grenze is not None and self.am_hof() > int(grenze):
                return {"ok": False, "grund": "hof_voll"}
            mw = a["marktwert_cent"]
            self._schreibe("inzahlungnahme_angeboten", {
                "fahrzeug": a["id"], "kunde": g["id"], "angebot_eur": eur(betrag), "marktwert_eur": eur(mw),
                "abschlag_prozent": K.teile_gerundet((mw - betrag) * 100, mw) if mw else 0})
            if betrag >= a["erwartung_cent"]:
                a["status"], a["anrechnung_cent"] = "vereinbart", betrag
                s.vertrauen = min(10, s.vertrauen + 1)
            else:
                # offen bewertet: kostet kein Vertrauen; erst jedes weitere Nachbessern kostet Geduld
                if a["angebote"] > 0:
                    s.geduld -= 1
            a["angebote"] += 1
        elif zug == "aufgeben":
            self._gespraech_ende(g, "gehen_gelassen", "spieler")
            return {"ok": True}
        else:
            return {"ok": False, "grund": "zug_unbekannt"}
        if s.geduld <= 0:
            self._gespraech_ende(g, "kunde_abgesprungen", "geduld_erschoepft")
        return {"ok": True}

    @staticmethod
    def _stimmung(s) -> str:
        for stufe in s.vd["stimmungsstufen"]:
            unten, oben = stufe["vertrauen_bereich"]
            if unten <= s.vertrauen <= oben:
                return stufe["id"]
        return ""

    def _altwagen_bewerten(self, g: dict) -> None:
        """Inzahlungnahme (K2, Vorschlag Claude): das Altfahrzeug des Kunden entsteht aus dem Seed; der Haendler
        bewertet es top-down (K1 max_einkaufspreis, ohne Aufbereitung). Der Kunde erwartet 55 bis 80 Prozent des
        Marktwerts (Schaetzung Claude; dass Kunden ueberschaetzen, ist belegt, R11 E28 - wie stark, nicht)."""
        nr = int(g["id"][1:])
        tag = self._tag()
        f = P.erzeuge_angebot(self.seed + "|altwagen", nr, tag, self.konfig["region"], self.modell, self.kanon,
                               gewichte=self._segmentgewichte())
        f.einkaufsquelle = "inzahlungnahme"
        # Der Altwagen ist der Wagen, den der Kunde ersetzen will: zwei bis fuenf Jahre aelter, entsprechend gelaufen.
        mehr = 2 + int(P._gleichverteilt(self.seed, "altwagen", nr, "alter") * 4)
        f.alter_jahre += mehr
        f.km += mehr * 15_000
        mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
        grenze = P.max_einkaufspreis(f, tag, None, "keine", None, "eigene_werkstatt", True, self.markt,
                                     self.seed, self.modell, self.kanon)["max_einkaufspreis_eur"]
        u = P._gleichverteilt(self.seed, "altwagen", nr, "erwartung")
        g["altwagen"] = {"id": g["id"] + "-alt", "fahrzeug": vars(f), "marktwert_cent": cent(mw),
                         "vorschlag_cent": max(0, cent(grenze)), "erwartung_cent": cent(mw * (0.55 + 0.25 * u)),
                         "status": "bewertet", "anrechnung_cent": 0, "angebote": 0}

    def _altwagen_uebernehmen(self, g: dict) -> None:
        a = g["altwagen"]
        betrag = a["anrechnung_cent"]
        self._buche(-betrag)
        self._wochenbuch["einkaeufe"] += 1
        self.zaehler["fahrzeug"] += 1
        fid = f"f{self.zaehler['fahrzeug']}"
        f = dict(a["fahrzeug"], einkaufspreis_eur=betrag / 100.0, kanaele=list(self.konfig["kanaele"]),
                 fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
        self._ohne_inserat(f)
        self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": betrag, "reparatur_cent": 0, "standkosten_cent": 0,
                             "eingang_markttag": self.markttag, "inserat_cent": None, "angebot": a["id"], "_woche": 0})
        self.markt.melde_kauf(f["segment"], self.markttag)
        self._schreibe("inzahlungnahme_abgeschlossen", {"fahrzeug": fid, "kunde": g["id"],
                                                        "anrechnung_eur": eur(betrag)})

    def _gespraech_abschluss(self, g: dict) -> dict:
        s, lage = g["spiel"], g["lage"]
        p = self._suche(self.bestand, g["fahrzeug"])
        vk = cent(s.preis)
        g["status"] = "abgeschlossen"
        p.pop("gespraech", None)
        zugaben = sorted(s.benutzt.get("_freie_zugaben", set()))
        mw = cent(lage.marktwert_eur)
        self._schreibe("verhandlung_geschlossen", {
            "verhandlung": g["id"], "ergebnis_preis_eur": eur(vk),
            "abweichung_marktwert_prozent": K.teile_gerundet((vk - mw) * 10000, mw) if mw else 0,
            "zugestaendnisse": zugaben, "nachlass_eur": eur(cent(s.nachlass)), "runden": s.runden})
        aufwand = cent(s.zugestaendnis_aufwand)
        if aufwand:
            self._buche(-aufwand)
            p["reparatur_cent"] += aufwand
        self._verkaufe(p, self._fahrzeug(p["fahrzeug"]), self._tag(), vk)
        if not s.offenlegung:
            self._taeuschung_folgen(g, p, vk)
        if g.get("ruf"):
            self._ruf_aendern(int(g["ruf"]), "verkaufsgespraech", "verhandlung_geschlossen")
        if g.get("altwagen", {}).get("status") == "vereinbart":
            self._altwagen_uebernehmen(g)
        return {"ok": True, "preis_cent": vk}

    def _ruf_aendern(self, delta: int, ursache: str, quelle: str) -> None:
        von = self.ruf_kaeufer
        self.ruf_kaeufer = max(-15, min(15, von + delta))
        if self.ruf_kaeufer != von:
            self._schreibe("reputation_geaendert", {"achse": "kaeufer", "von": von, "nach": self.ruf_kaeufer,
                                                    "ursache": ursache, "quelle_ereignis": quelle})

    def reputationsfaktor(self) -> float:
        return 1.0 + self.ruf_kaeufer / 100.0

    def _taeuschung_folgen(self, g: dict, p: dict, vk: int) -> None:
        """Ein verschwiegener Mangel (K2: Antwort mit offenlegung = false). Wird die Taeuschung aufgedeckt - kein
        Wuerfel, sondern Kundenwissen, Kundentyp und Technikzustand wie in verhandlungssim._taeuschung_entdeckt -,
        kommt der Kunde nach sieben Spieltagen zurueck und verlangt die Rueckabwicklung: 18 Prozent des Preises
        (verhandlung.json gespraechskern.rueckabwicklung_kostenanteil_vom_preis; Transport, Wertverlust, Anwalt).
        Ablehnen geht dabei nicht. Vorschlag (Claude) zur Abnahme ak_m1_betrug."""
        s = g["spiel"]
        f = p["fahrzeug"]
        technik = self.modell["zustand"]["technikbauteile"]
        bauteil = max(technik, key=lambda bt: (int(f["zustand"].get(bt, 2)), -technik.index(bt)))
        if f.get("unfall", "keine") != "keine":
            bauteil = "karosserie"
        self._schreibe("mangel_verschwiegen", {"fahrzeug": p["id"], "bauteil": bauteil, "kunde": g["id"],
                                               "vorteil_eur": eur(cent(s.taeuschung_vorteil)),
                                               "offenlegungspflichtig": True})
        if s._taeuschung_entdeckt():
            anteil = float(self.verhandlung["gespraechskern"].get("rueckabwicklung_kostenanteil_vom_preis", 0.18))
            nr = sum(1 for r in self.reklamationen if r.get("grund") == "taeuschung") + 1
            self.reklamationen.append({"id": f"rt{nr}", "fahrzeug": p["id"], "kunde": g["id"],
                                       "verkauf_markttag": self.markttag,
                                       "faellig_markttag": self.markttag + 7 * self.faktor,
                                       "forderung_cent": cent(vk / 100.0 * anteil), "status": "geplant",
                                       "grund": "taeuschung"})

    # ------------------------------------------------------------------ Auktion (K9, Lindhafen)
    def _auktion_betreten(self, b: dict) -> dict:
        woche = (self.spieltag - 1) // 7
        if self.auktion["woche"] == woche:
            return {"ok": False, "grund": "diese_woche_schon"}
        tag = self._tag()
        lose = []
        cfg = self.modell["einkauf"]["abschlag_erwartet"]
        for _ in range(int(self.konfig["auktion_lose"])):
            self.zaehler["los"] += 1
            nr = self.zaehler["los"]
            f = P.erzeuge_angebot(self.seed + "|auktion", nr, tag, self.konfig["region"], self.modell, self.kanon,
                                   gewichte=self._segmentgewichte())
            f.einkaufsquelle = "haendlerauktion"
            mw = P.marktwert(f, tag, self.markt, modell=self.modell, kanon=self.kanon)["marktwert_eur"]
            u = P._gleichverteilt(self.seed, "auktion", nr, "haendler")
            haendler = cent(mw * (1.0 - cfg["haendlerauktion"]) * (0.90 + 0.16 * u))
            nordkranz = 0
            if f.segment in ("kleinwagen", "kompaktklasse"):
                u2 = P._gleichverteilt(self.seed, "auktion", nr, "nordkranz")
                nordkranz = cent(mw * (1.0 - cfg["haendlerauktion"]) * (0.96 + 0.10 * u2))
            lose.append({"id": f"l{nr}", "fahrzeug": vars(f), "marktwert_cent": cent(mw),
                         "konkurrenz_cent": max(haendler, nordkranz),
                         "bieter": "nordkranz" if nordkranz > haendler else "haendler", "status": "offen"})
        self.auktion = {"woche": woche, "lose": lose}
        if b.get("selbst_angereist"):
            # Selbst nach Lindhafen gefahren: das ersteigerte Auto faehrt mit Kurzzeitkennzeichen heim statt per
            # Transporter (K1 nebenkosten kurzzeitkennzeichen_eur). Vorschlag (Claude).
            self.auktion["selbst_angereist"] = True
        self._schreibe("auktion_betreten", {"auktion": f"auktion_{woche}", "ort": "auktionshalle_lindhafen",
                                            "format": "offene_auktion", "lose": len(lose),
                                            "besichtigung_erlaubt": True})
        return {"ok": True}

    def _auktion_bieten(self, b: dict) -> dict:
        if self.hof_voll():
            return {"ok": False, "grund": "hof_voll"}
        los = next((x for x in self.auktion["lose"] if x["id"] == b.get("los")), None)
        if los is None or los["status"] != "offen" or self.auktion["woche"] != (self.spieltag - 1) // 7:
            return {"ok": False, "grund": "los_unbekannt"}
        limit = int(b.get("limit_cent", 0))
        if limit <= 0:
            return {"ok": False, "grund": "limit_ungueltig"}
        konkurrenz = los["konkurrenz_cent"]
        gewinnt = limit > konkurrenz
        nk = self.modell["nebenkosten"]
        zuschlag = min(limit, konkurrenz + int(self.konfig["auktion_schritt_cent"])) if gewinnt else konkurrenz
        kommission = cent(nk["auktion_kommission_fix_eur"] + nk["auktion_kommission_anteil"] * zuschlag / 100.0)
        transport = int(self.konfig["auktion_transport_cent"])
        if self.auktion.get("selbst_angereist"):
            transport = 0 if self.haendlerkennzeichen_gilt() else cent(self.modell["nebenkosten"]["kurzzeitkennzeichen_eur"])
        if gewinnt and zuschlag + kommission + transport > self.kasse_cent:
            return {"ok": False, "grund": "liquiditaet"}
        los["status"] = "gewonnen" if gewinnt else "verloren"
        if self.konfig.get("nebenquest_ereignisse", False):  # AP53: das Gebot selbst (Kanon), eine Runde bis zum Limit
            self._schreibe("auktionsgebot_abgegeben", {"los": los["id"], "fahrzeug": los["id"],
                                                       "gebot_eur": eur(zuschlag if gewinnt else limit), "runde": 1})
        self._schreibe("auktionslimit_gesetzt", {"los": los["id"], "fahrzeug": los["id"], "limit_eur": eur(limit),
                                                 "grundlage": "eigene_rechnung"})
        if los["bieter"] == "nordkranz":
            self._schreibe("rivale_aufgetreten", {"person": "vera_halm", "anlass": "auktion", "fahrzeug": los["id"],
                                                  "wirkung": "bietet_mit_limit"})
        if not gewinnt:
            self._schreibe("auktion_verloren", {"los": los["id"], "eigenes_gebot_eur": eur(limit),
                                                "zuschlag_eur": eur(konkurrenz), "bieter": los["bieter"]})
            return {"ok": True, "gewonnen": False}
        gesamt = zuschlag + kommission + transport
        self._buche(-gesamt)
        self._wochenbuch["einkaeufe"] += 1
        self.zaehler["fahrzeug"] += 1
        fid = f"f{self.zaehler['fahrzeug']}"
        f = dict(los["fahrzeug"], einkaufspreis_eur=gesamt / 100.0, kanaele=list(self.konfig["kanaele"]),
                 fotos=self.konfig["fotos"], historie_offengelegt=True, beschreibung_vollstaendig=True)
        self._ohne_inserat(f)
        self.bestand.append({"id": fid, "fahrzeug": f, "ek_cent": gesamt, "reparatur_cent": 0, "standkosten_cent": 0,
                             "eingang_markttag": self.markttag, "inserat_cent": None, "angebot": los["id"], "_woche": 0})
        self.markt.melde_kauf(f["segment"], self.markttag)
        self._schreibe("auktion_gewonnen", {"los": los["id"], "fahrzeug": fid, "zuschlag_eur": eur(zuschlag),
                                            "kommission_eur": eur(kommission), "transport_eur": eur(transport)})
        return {"ok": True, "gewonnen": True, "fahrzeug": fid}

    def _werkstatt_begonnen(self, wid: str) -> None:
        """AP53: der Auftrag belegt sofort eine Hebebuehne (Kanon werkstattauftrag_begonnen). Vorschlag (Claude)."""
        if self.konfig.get("nebenquest_ereignisse", False):
            self._schreibe("werkstattauftrag_begonnen", {"auftrag": wid, "mitarbeiter": "inhaber", "hebebuehne": 1,
                                                         "tag": self.spieltag})

    def _buchhaltung_tag(self, tag: int) -> None:
        """AP53, Vorschlag (Claude): nach jedem Spieltag Liquiditaet und Bestandsaufnahme, nach jedem Monat (28
        Spieltage) der Monatsabschluss in fuenf Zeilen, gerechnet aus dem Protokoll dieses Monats. Kosten sind
        Standkosten und Fixkosten des Betriebs; das Ergebnis ist Rohertrag minus Kosten. Nur Ereignisse, kein Geld."""
        letzt = next(e for e in reversed(self.protokoll.ereignisse) if e["id"] == "tag_abgeschlossen")
        self._schreibe("liquiditaet_aktualisiert", {"tag": tag, "liquiditaet_eur": eur(self.kasse_cent),
                                                    "veraenderung_eur": letzt["parameter"]["ergebnis_eur"],
                                                    "ursache": "tagesabschluss"})
        bindung = sum(p["ek_cent"] + p["reparatur_cent"] for p in self.bestand)
        self._schreibe("bestand_bewertet", {"tag": tag, "fahrzeuge": len(self.bestand),
                                            "bestandswert_eur": eur(bindung + sum(p["standkosten_cent"] for p in self.bestand)),
                                            "kapitalbindung_eur": eur(bindung)})
        je_monat = int(self.kanon_roh["welt"]["kalender"]["tage_pro_monat"])
        if tag % je_monat:
            return
        beginn = tag - je_monat + 1
        umsatz = roh = kosten = 0
        verkauft = set()
        for e in reversed(self.protokoll.ereignisse):
            if e["tag"] < beginn:
                break
            if e["tag"] > tag:
                continue
            if e["id"] == "fahrzeug_verkauft":
                umsatz += int(e["parameter"]["verkaufspreis_eur"])
                roh += int(e["parameter"]["rohertrag_eur"])
                verkauft.add(e["parameter"]["fahrzeug"])
            elif e["id"] == "standkosten_verbucht":
                kosten += int(e["parameter"]["betrag_eur"])
        if self.konfig["fixkosten"]:
            kosten += eur(self.fixkosten_je_markttag_cent() * self.faktor * je_monat)
        steuer = eur(sum(x["steuer_cent"] for x in self.verkauft if x["id"] in verkauft))
        d = K.datum(tag, self.kanon_roh, self.faktor)
        self._schreibe("monatsabschluss_erstellt", {"monat": d["monatsname"], "jahr": d["jahr"], "umsatz_eur": umsatz,
                                                    "rohertrag_eur": roh, "kosten_eur": kosten, "steuer_eur": steuer,
                                                    "ergebnis_eur": roh - kosten, "fehler": 0})

    def _woche_abschliessen(self, woche: int) -> None:
        w = self._wochenbuch
        self._schreibe("woche_abgeschlossen", {"woche": woche, "ergebnis_eur": eur(w["ergebnis"]),
                                               "verkaeufe": w["verkaeufe"], "einkaeufe": w["einkaeufe"]})
        self._wochenbuch = {"ergebnis": 0, "verkaeufe": 0, "einkaeufe": 0}

    def _quartal_abschliessen(self, quartal: int) -> None:
        q = self._quartalsbuch
        rendite = K.teile_gerundet(q["ergebnis"] * 100, q["umsatz"]) if q["umsatz"] else 0
        self._schreibe("quartal_abgeschlossen", {"quartal": quartal, "jahr": (self.spieltag - 1) // 336 + 1,
                                                 "umsatzrendite_prozent": rendite, "ziel_erreicht": False})
        self._quartalsbuch = {"ergebnis": 0, "umsatz": 0}

    def _erfuellt(self, bedingung: dict) -> bool:
        return K.erfuellt(bedingung, self.protokoll.ereignisse, self.statistiken, self.spieltag)

    def _pruefe_geschichte(self) -> None:
        """Kapitel beginnen und enden nach den Triggern aus quests.json (K4, Leitregel 10).
        Geprueft wird nur das laufende Kapitel und, wenn es fertig ist, das naechste."""
        for nr, akt in enumerate(self.quests["hauptquest"]["akte"], start=1):
            k = self.kapitel.get(nr)
            if k is None:
                if nr > 1 and (self.kapitel.get(nr - 1) or {}).get("abgeschlossen") is None:
                    return
                if not self._erfuellt(akt["freischaltung"]):
                    return
                self.kapitel[nr] = {"begonnen": self.spieltag, "abgeschlossen": None}
                self._schreibe("kapitel_begonnen", {"kapitel": nr, "titel": akt["titel_de"],
                                                    "neue_regel": akt["neue_regel_de"]})
                k = self.kapitel[nr]
            if k["abgeschlossen"] is None:
                if not self._erfuellt(akt["abschluss"]):
                    return
                k["abgeschlossen"] = self.spieltag
                gewaehlt = [self.entscheidungen[f"{akt['id']}.{e['id']}"] for e in akt["entscheidungen"]
                            if f"{akt['id']}.{e['id']}" in self.entscheidungen]
                self._schreibe("kapitel_abgeschlossen", {"kapitel": nr, "dauer_tage": self.spieltag - k["begonnen"],
                                                         "entscheidungen": gewaehlt})

    @staticmethod
    def _kapitel_der_szene(szene: str) -> int:
        m = re.match(r"^(p|s(\d))_", szene)
        if not m:
            return 7
        return 1 if m.group(1) == "p" else int(m.group(2))

    def faellige_szenen(self) -> list[str]:
        """Szenen, deren Ausloeser erfuellt ist und die noch nicht gezeigt wurden - in Drehbuchreihenfolge.
        Nur aus begonnenen Kapiteln; Enden und Epilog erst nach epilog_erreicht. Liest nur, aendert nichts."""
        if not self.quests:
            return []
        epilog = any(e["id"] == "epilog_erreicht" for e in self.protokoll.ereignisse)
        aus = []
        for szene, bedingung in self.quests["hauptquest"]["drehbuch_ausloeser"].items():
            if szene in self.gesehen:
                continue
            k = self._kapitel_der_szene(szene)
            if (k == 7 and not epilog) or (k < 7 and k not in self.kapitel):
                continue
            if self._erfuellt(bedingung):
                aus.append(szene)
        return aus

    # ------------------------------------------------------------------ Spielstand (04 Abschnitt 9, 12.4)
    GESPRAECH_FELDER = ("preis", "zb", "geduld", "vertrauen", "offen", "restanteil", "erledigt", "vorweggenommen",
                        "eingaben", "runden", "nachlass", "zugestaendnis_aufwand", "zugestaendnis_wert",
                        "reklamationsrisiko", "offenlegung", "taeuschung_vorteil", "mit_beleg", "mit_zugestaendnis",
                        "mit_preis", "bedarf_ermittelt", "finanziert", "schaetzung", "zusatz_db", "forderungsfaktor",
                        "forderung_eur", "budget_zugestaendnis")

    def schnappschuss(self) -> dict:
        """Vollstaendiger Stand als JSON-faehiges Woerterbuch. Laden spielt nichts aus: aller Zufall haengt am
        Seed und am Anlass (04 Abschnitt 7), der Stand enthaelt nur, was geschehen ist. Gleiches Format in Godot."""
        def gespraech(g: dict) -> dict:
            lage, sp = g["lage"], g["spiel"]
            lage_d = dict(vars(lage), fahrzeug=vars(lage.fahrzeug), tag=vars(lage.tag), kunde=vars(lage.kunde),
                          belege_vorhanden=sorted(lage.belege_vorhanden),
                          posten=[list(x) for x in lage.posten])
            spiel_d = {f: getattr(sp, f) for f in self.GESPRAECH_FELDER}
            spiel_d["benutzt"] = {k: sorted(v) for k, v in sp.benutzt.items()}
            return dict({k: v for k, v in g.items() if k not in ("lage", "spiel")}, lage=lage_d, spiel=spiel_d)
        stand = {
            "seed": self.seed, "konfig": self.konfig, "markttag": self.markttag, "kasse_cent": self.kasse_cent,
            "angebote": self.angebote, "bestand": self.bestand, "werkstatt": self.werkstatt, "verkauft": self.verkauft,
            "zaehler": self.zaehler, "ereignisse": self.protokoll.ereignisse,
            "markt": {"eigene_verkaeufe": {f"{s}|{r}": v for (s, r), v in self.markt.eigene_verkaeufe.items()},
                      "eigene_kaeufe": self.markt.eigene_kaeufe,
                      "saettigungsmeldungen": self.markt.saettigungsmeldungen},
            "entscheidungen": self.entscheidungen, "gesehen": self.gesehen,
            "kapitel": {str(k): v for k, v in self.kapitel.items()}, "gutachten": self.gutachten,
            "taeuschungen": self.taeuschungen, "reklamationen": self.reklamationen,
            "gespraeche": [gespraech(g) for g in self.gespraeche], "auktion": self.auktion,
            "zertifikate": self.zertifikate, "pruefung": self.pruefung, "rivale_preiskampf": self.rivale_preiskampf,
            "pleite": self.pleite, "buecher": {"tag": self._tagesbuch, "woche": self._wochenbuch, "quartal": self._quartalsbuch},
        }
        if self.kredit is not None:  # nur mit Kredit: aeltere Staende bleiben byte-gleich
            stand["kredit"] = self.kredit
        if self.konfig["tagesuhr"]:
            stand["uhr_minuten"] = self.uhr_minuten
        if self.ruf_kaeufer:
            stand["ruf_kaeufer"] = self.ruf_kaeufer
        if self.konfig.get("diagnose", False):
            stand["diagnose"] = self.diagnose
        if self.haendlerkennzeichen_bis is not None:
            stand["haendlerkennzeichen_bis"] = self.haendlerkennzeichen_bis
        if self.charakter is not None:
            stand["charakter"] = self.charakter
        if self.konfig.get("ausbau", False):
            stand["ausbau"] = self.ausbau
        if self.konfig.get("immobilien", False):
            stand["immobilien"] = self.immobilien
        if self.konfig.get("zweigbetriebe", False):
            stand["zweig"] = self.zweig
        if self.konfig.get("mitarbeiter", False):
            stand["personal"] = self.personal
        if self.konfig.get("verkaufsprodukte", False):
            stand["verkaufsplus"] = self.verkaufsplus
        if self.konfig.get("inserate", False):
            stand["werbung"] = self.werbung
        if self.konfig.get("einkauf", False):
            stand["einkauf"] = self.einkauf
        if self.konfig.get("kundenwerkstatt", False):
            stand["kundenwerkstatt"] = self.kundenwerkstatt
        if self.konfig.get("markenvertrag", False):
            stand["marke"] = self.marke
        if self.konfig.get("rivalen", False):
            stand["rivalen"] = self.rivalen
        if self.konfig.get("betrugsmuster", False):
            stand["betrug_folgen"] = self.betrug_folgen
        if self.konfig.get("nebenquests", False):
            stand["nebenquests"] = self.nebenquests
        if self.konfig.get("standortbau", False):
            stand["standortbau"] = self.standortbau
        return copy.deepcopy(stand)

    @classmethod
    def aus_schnappschuss(cls, stand: dict, modell: dict, kanon_roh: dict, quests: dict | None = None,
                          verhandlung: dict | None = None) -> "Spiel":
        s = cls.__new__(cls)
        stand = copy.deepcopy(stand)
        s.seed = stand["seed"]
        s._alben = None  # AP55: aus dem Protokoll neu abgeleitet
        s.kanon_roh = kanon_roh
        s.konfig = dict(KONFIG, **stand["konfig"])
        s.modell = modell_sicht(modell, s.konfig)
        s.kanon = kanon_sicht(kanon_roh, s.konfig)
        s.faktor = int(modell["zeit"]["marktzeit_faktor"])
        s.markt = P.Markt(s.seed, s.modell, s.kanon)
        s.markt.eigene_verkaeufe = {tuple(k.split("|", 1)): v for k, v in stand["markt"]["eigene_verkaeufe"].items()}
        s.markt.eigene_kaeufe = stand["markt"]["eigene_kaeufe"]
        s.markt.saettigungsmeldungen = stand["markt"]["saettigungsmeldungen"]
        s.protokoll = K.Protokoll(kanon_roh)
        s.protokoll.ereignisse = stand["ereignisse"]
        for k in ("markttag", "kasse_cent", "angebote", "bestand", "werkstatt", "verkauft", "zaehler",
                  "entscheidungen", "gesehen", "gutachten", "taeuschungen", "reklamationen", "auktion",
                  "zertifikate", "pruefung", "rivale_preiskampf", "pleite"):
            setattr(s, k, stand[k])
        s.kredit = stand.get("kredit")
        s.uhr_minuten = int(stand.get("uhr_minuten", TAGESUHR["beginn"]))
        s.ruf_kaeufer = int(stand.get("ruf_kaeufer", 0))
        s.diagnose = stand.get("diagnose", s._diagnose_neu())
        s.haendlerkennzeichen_bis = stand.get("haendlerkennzeichen_bis")
        s.charakter = stand.get("charakter")
        s.ausbau = stand.get("ausbau", s._ausbau_neu())
        s.immobilien = stand.get("immobilien", s._immobilien_neu())
        s.zweig = stand.get("zweig", s._zweig_neu())
        s.personal = stand.get("personal", s._personal_neu())
        s.verkaufsplus = stand.get("verkaufsplus", s._verkaufsplus_neu())
        s.werbung = stand.get("werbung", {"stufe": 0, "tage": 0, "kosten_cent": 0})
        s.einkauf = stand.get("einkauf", s._einkauf_neu())
        s.kundenwerkstatt = stand.get("kundenwerkstatt", s._kundenwerkstatt_neu())
        s.marke = stand.get("marke", s._marke_neu())
        s.rivalen = stand.get("rivalen", s._rivalen_neu())
        s.betrug_folgen = stand.get("betrug_folgen", [])
        s.nebenquests = stand.get("nebenquests", {})
        s.standortbau = stand.get("standortbau", s._standortbau_neu())
        s.kapitel = {int(k): v for k, v in stand["kapitel"].items()}
        s._tagesbuch, s._wochenbuch, s._quartalsbuch = (stand["buecher"]["tag"], stand["buecher"]["woche"],
                                                         stand["buecher"]["quartal"])
        s.quests, s.verhandlung = quests, verhandlung
        s.statistiken = {x["id"]: x for x in kanon_roh.get("statistiken", [])}
        s.gespraeche = []
        for g in stand["gespraeche"]:
            ld = g["lage"]
            lage = V.Lage(**dict(ld, fahrzeug=P.Fahrzeug(**ld["fahrzeug"]), tag=P.Tag(**ld["tag"]),
                                 kunde=V.Kunde(**ld["kunde"]), belege_vorhanden=set(ld["belege_vorhanden"]),
                                 posten=[tuple(x) for x in ld["posten"]]))
            sp = V.Gespraech(lage, "spieler", verhandlung, s.modell)
            for f in cls.GESPRAECH_FELDER:
                setattr(sp, f, g["spiel"][f])
            sp.benutzt = {k: set(v) for k, v in g["spiel"]["benutzt"].items()}
            s.gespraeche.append(dict({k: v for k, v in g.items() if k not in ("lage", "spiel")}, lage=lage, spiel=sp))
        return s

    # ------------------------------------------------------------------ Lesen
    def zustand(self) -> dict:
        """Kopie fuer die Darstellung (04 Abschnitt 3.2: nur lesen)."""
        return copy.deepcopy({"markttag": self.markttag, "spieltag": self.spieltag, "kasse_cent": self.kasse_cent,
                              "angebote": self.angebote, "bestand": self.bestand, "werkstatt": self.werkstatt,
                              "verkauft": self.verkauft, "entscheidungen": self.entscheidungen,
                              "gesehen": self.gesehen, "kapitel": self.kapitel, "gutachten": self.gutachten,
                              "reklamationen": self.reklamationen})


def _statistiken_in(bed: dict) -> set:
    """Alle Statistiken, die eine Erfolgsbedingung nennt (rekursiv)."""
    aus = {bed["statistik"]} if bed.get("form") == "statistik" else set()
    for b in bed.get("bedingungen", []):
        aus |= _statistiken_in(b)
    if "bedingung" in bed:
        aus |= _statistiken_in(bed["bedingung"])
    return aus


# ---------------------------------------------------------------------- Lehrbuch-Bot

def bot_befehle(spiel: Spiel) -> list[dict]:
    """Befehle eines ehrlichen Haendlers fuer den jetzigen Augenblick (nur Python; Godot spielt
    die aufgezeichneten Befehle nach). Kauft nur unter der Top-down-Grenze, repariert Technik,
    inseriert zum Inseratsniveau."""
    befehle: list[dict] = []
    tag = spiel._tag()
    verplant = 0  # was heute schon fuer Kaeufe vorgesehen ist (sonst kauft der Bot mehrmals mit demselben Geld)
    for a in list(spiel.angebote):
        if spiel.konfig.get("diagnose", False):
            # Mit Diagnose (AP17) wie ein umsichtiger Haendler: erst ansehen, bei Hinweisen auf Betrug nachpruefen
            # und erst danach entscheiden (der Bot entscheidet jeden Markttag neu).
            if not a["geprueft"]:
                befehle.append({"art": "pruefen", "angebot": a["id"]})
                continue
            if a.get("hinweise") and not a.get("betrug_erkannt"):
                alle = list(PRUEFSCHRITTE) + (list(BETRUG["schritte"]) if spiel.konfig.get("betrugsmuster", False) else [])
                offen = [s for s in alle if s not in a.get("schritte", [])
                         and not (s in ("lackschichtmessung", "fehlerspeicher", "unterbodenpruefung")
                                  and a["fahrzeug"]["einkaufsquelle"] in OHNE_WERKSTATT)]
                if offen:
                    befehle += [{"art": "pruefschritt", "angebot": a["id"], "schritt": s} for s in offen]
                    continue
        if not a["geprueft"]:
            befehle.append({"art": "pruefen", "angebot": a["id"]})
        if spiel.konfig["pruefstufen_getrennt"] and not a.get("probefahrt") and a["fahrzeug"].get("hu_gueltig", True) \
                and a["fahrzeug"]["einkaufsquelle"] not in OHNE_PROBEFAHRT:
            befehle.append({"art": "probefahrt", "angebot": a["id"]})  # K9 Faustformel: Probefahrt immer
        f = spiel._fahrzeug(a["fahrzeug"])
        grenze = P.max_einkaufspreis(f, tag, None, "keine", None, "eigene_werkstatt", True, spiel.markt,
                                     spiel.seed, spiel.modell, spiel.kanon)["max_einkaufspreis_eur"]
        frei = spiel.kasse_cent - spiel.konfig["bot_reserve_cent"] - verplant
        if spiel.hof_voll():
            break
        if a["forderung_cent"] <= cent(grenze) and a["forderung_cent"] <= frei * 0.6:
            befehle.append({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
            if spiel.konfig["stellplaetze"] is not None:  # nur im Spielmodus, die alten Replays bleiben gleich
                verplant += a["forderung_cent"]
    return befehle


def bot_nach_kauf(spiel: Spiel) -> list[dict]:
    befehle: list[dict] = []
    offen = {(w["fahrzeug"], w["bauteil"]) for w in spiel.werkstatt}
    for p in spiel.bestand:
        if p.get("lager"):
            continue  # eingelagert: wartet auf die Saison (AP37)
        if p["inserat_cent"] is not None and spiel.konfig.get("inserate", False) and p["fahrzeug"]["fotos"] == 0 \
                and not p.get("standort"):
            befehle.append({"art": "inserat_gestalten", "fahrzeug": p["id"], "kanaele": ["hof", "onlineboerse"],
                            "fotos": "sorgfaeltig", "beschreibung": True})  # gestern fehlte die Zeit
        if p["inserat_cent"] is not None:
            # Preis senken an den Standtagsschwellen (Lehrbuch: 4 Prozent je Schwelle, preissim Strategie)
            if BOT_SENKEN and spiel.konfig["stellplaetze"] is not None and "gespraech" not in p:
                standtage = spiel.markttag - p["eingang_markttag"]
                n = sum(1 for s in spiel.modell["verkaufswahrscheinlichkeit"]["standtagsschwellen_markttage"]
                        if standtage >= s)
                if n:
                    niveau = P.marktwert(spiel._fahrzeug(p["fahrzeug"]), spiel._tag(), spiel.markt,
                                         modell=spiel.modell, kanon=spiel.kanon)["inseratsniveau_eur"]
                    ziel = cent(niveau * (1.0 - 0.04 * n))
                    if p["inserat_cent"] > ziel + 10_000:
                        befehle.append({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": ziel})
            continue
        if p.get("geerbt") == "wagen_4" and spiel.quests and "akt_2.wagen_vier" not in spiel.entscheidungen:
            continue  # erst entscheiden, was mit Wagen 4 geschieht (K4a 2.5)
        maengel = [bt for bt in spiel.modell["zustand"]["technikbauteile"]
                   if p["fahrzeug"]["zustand"].get(bt, 2) >= 3 and (p["id"], bt) not in offen]
        for bt in maengel:
            befehle.append({"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt})
        if not maengel and not any(w["fahrzeug"] == p["id"] for w in spiel.werkstatt):
            if spiel.konfig.get("inserate", False) and p["fahrzeug"]["fotos"] == 0:
                befehle.append({"art": "inserat_gestalten", "fahrzeug": p["id"], "kanaele": ["hof", "onlineboerse"],
                                "fotos": "sorgfaeltig", "beschreibung": True})  # das Referenzinserat (K1)
            niveau = P.marktwert(spiel._fahrzeug(p["fahrzeug"]), spiel._tag(), spiel.markt, modell=spiel.modell,
                                 kanon=spiel.kanon)["inseratsniveau_eur"]
            befehle.append({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": cent(niveau)})
    return befehle


# Ehrliches Vorgehen des Bots in den Entscheidungen der Hauptgeschichte (Vorschlag Claude).
BOT_WAHL = {"nordkranz_brief": "hoeflich_ablehnen", "wagen_vier": "offenlegen", "teichmann": "anerkennen",
            "kuell_doppelrolle": "pruefend_nutzen", "wegwahl": "unabhaengig", "derya_portrait": "buecher_offen"}


def bot_geschichte(spiel: Spiel, drehbuch: dict) -> list[dict]:
    """Befehle fuer die Geschichte: faellige Szenen ansehen, darin entscheiden, Geschichtsarbeit tun."""
    befehle: list[dict] = []
    szenen = {s["id"]: s for s in drehbuch["hauptgeschichte"]}
    for sid in spiel.faellige_szenen():
        s = szenen[sid]
        sprecher = next((e["figur"] for e in s["eintraege"] if e["art"] == "rede"), "")
        befehle.append({"art": "szene_gesehen", "szene": sid, "person": sprecher})
        optionen = [e for e in s["eintraege"] if e["art"] == "antwort" and "wahl" in e]
        if optionen:
            eid = optionen[0]["entscheidung"]
            befehle.append({"art": "entscheiden", "auftrag": s["abschnitt"], "entscheidung": eid,
                            "wahl": BOT_WAHL.get(eid, optionen[0]["wahl"])})
    for r in spiel.reklamationen:
        if r["status"] == "offen":
            befehle.append({"art": "reklamation_bearbeiten", "reklamation": r["id"], "loesung": "nacherfuellung"})
    if 5 in spiel.kapitel and BOT_WAHL.get("wegwahl") == "unabhaengig" and not spiel.zertifikate:
        # Fuer das Gepruefte Haus: Papiere aller Fahrzeuge lesen, dann den Antrag stellen.
        for p in spiel.bestand:
            if not p.get("papiere_geprueft"):
                befehle.append({"art": "papiere_pruefen", "fahrzeug": p["id"]})
        if spiel.pruefung is None and not any(
                e["id"] == "zertifizierung_geprueft" and e["markttag"] > spiel.markttag - 7 * spiel.faktor
                for e in spiel.protokoll.ereignisse[-200:]):
            befehle.append({"art": "zertifizierung", "zertifikat": "geprueftes_haus"})
    for p in spiel.bestand:
        if p.get("geerbt") and not p.get("geprueft"):
            befehle.append({"art": "pruefen", "fahrzeug": p["id"]})
        if p.get("geerbt") == "wagen_4" and 2 in spiel.kapitel:
            if not p.get("papiere_geprueft"):
                befehle.append({"art": "papiere_pruefen", "fahrzeug": p["id"]})
            if not p.get("gutachten") and not any(g["fahrzeug"] == p["id"] for g in spiel.gutachten):
                befehle.append({"art": "gutachten", "fahrzeug": p["id"]})
    return befehle


BOT_SENKEN = True  # im Spielmodus (mit Stellplatzgrenze) senkt der Bot Preise an den Standtagsschwellen
BOT_INZAHLUNG = True  # der Bot nimmt offen bewertete Altwagen; abschaltbar fuer Vergleiche


def bot_gespraech(spiel: Spiel, fuehre, taeuscht: bool = False) -> None:
    """Fuehrt offene Verkaufsgespraeche nach dem Lehrbuch (K2): Bedarf, Praesentation, gute Antworten,
    Forderung anhoeren, oberhalb der Untergrenze annehmen, sonst gehen lassen. Mit taeuscht=True ist es der
    Betrugs-Bot (Abnahme ak_m1_betrug): wo es eine verschweigende Antwort gibt, nimmt er sie."""
    for g in [x for x in spiel.gespraeche if x["status"] == "offen"]:
        s, gid = g["spiel"], g["id"]
        for zug in ("bedarf", "praesentation"):
            if g["status"] == "offen":
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": zug})
        if BOT_INZAHLUNG and g["status"] == "offen" and g["lage"].kunde.hat_altfahrzeug:
            # Offene Bewertung, einmal angeboten; wer mehr erwartet, behaelt seinen Altwagen.
            fuehre({"art": "gespraech", "verhandlung": gid, "zug": "inzahlung_bewerten"})
            if g["status"] == "offen" and "altwagen" in g and 0 < g["altwagen"]["vorschlag_cent"] <= g["spiel"].preis * 50:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "inzahlung_anbieten",
                        "betrag_cent": g["altwagen"]["vorschlag_cent"]})
        for _ in range(12):
            if g["status"] != "offen" or not s.offen:
                break
            eid = s.offen[0]
            gut = [o for o in s.katalog[eid]["antwortoptionen"]
                   if o["guete"].startswith("gut") and s._option_waehlbar(o, eid)]
            if taeuscht:  # beschoenigen oder luegen (K2 Abschnitt 8): alles mit Taeuschung oder Rufverlust zuerst
                gut = [o for o in s.katalog[eid]["antwortoptionen"]
                       if (o["wirkung"].get("offenlegung") is False or o["wirkung"].get("ruf_kaeufer", 0) < 0)
                       and s._option_waehlbar(o, eid)] + gut
            if gut:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "antwort", "option": gut[0]["id"]})
            elif not s.katalog[eid]["hart"]:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "uebergehen"})
            else:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "aufgeben"})
        for _ in range(4):
            if g["status"] != "offen":
                break
            moeglich, grund = s.abschliessbar()
            if moeglich:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "abschliessen"})
            elif grund == "preis_ueber_zahlungsbereitschaft":
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "forderung"})
                if g["status"] == "offen":
                    zug = "annehmen" if (g["angebot"] or 0) >= g["lage"].untergrenze_eur else "aufgeben"
                    fuehre({"art": "gespraech", "verhandlung": gid, "zug": zug})
            elif grund == "vertrauen_fehlt":
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "zugabe"})
            else:
                fuehre({"art": "gespraech", "verhandlung": gid, "zug": "aufgeben"})
        if g["status"] == "offen":
            fuehre({"art": "gespraech", "verhandlung": gid, "zug": "aufgeben"})


def bot_auktion(spiel: Spiel, fuehre) -> None:
    """Einmal je Woche zur Auktion (ab Kapitel 4); Limit = K1-Einkaufsgrenze minus Kommission und Transport."""
    if 4 not in spiel.kapitel or spiel.auktion["woche"] == (spiel.spieltag - 1) // 7:
        return
    fuehre({"art": "auktion_betreten"})
    tag = spiel._tag()
    for los in [x for x in spiel.auktion["lose"] if x["status"] == "offen"]:
        f = spiel._fahrzeug(los["fahrzeug"])
        grenze = P.max_einkaufspreis(f, tag, None, "keine", None, "eigene_werkstatt", True, spiel.markt,
                                     spiel.seed, spiel.modell, spiel.kanon)["max_einkaufspreis_eur"]
        limit = cent(grenze) - 25_000 - int(spiel.konfig["auktion_transport_cent"])
        if limit > 0 and limit <= (spiel.kasse_cent - spiel.konfig["bot_reserve_cent"]) * 0.6:
            fuehre({"art": "auktion_bieten", "los": los["id"], "limit_cent": limit})


def spiele_bot(seed: str, markttage: int, modell: dict, kanon_roh: dict, quests: dict | None = None,
               drehbuch: dict | None = None, verhandlung: dict | None = None,
               konfig: dict | None = None, taeuscht: bool = False) -> tuple[Spiel, list[dict]]:
    """Laesst den Bot spielen und zeichnet jeden Befehl mit Markttag und Ergebnis auf (Replay).
    Mit quests und drehbuch spielt er die Geschichte mit: Szenen, Entscheidungen, Geschichtsarbeit."""
    if konfig is None:
        konfig = dict(SPIELMODUS) if verhandlung else None
    spiel = Spiel(seed, modell, kanon_roh, konfig, quests=quests, verhandlung=verhandlung)
    aufzeichnung: list[dict] = []

    def fuehre(b: dict) -> None:
        r = spiel.befehl(b)
        aufzeichnung.append({"markttag": spiel.markttag, "befehl": b, "ok": r["ok"], "grund": r.get("grund")})

    spiel.faellig_verlauf = []
    for _ in range(markttage):
        if spiel.markttag % spiel.faktor == 0:
            if quests and drehbuch:
                spiel.faellig_verlauf.append({"markttag": spiel.markttag, "szenen": spiel.faellige_szenen()})
                for b in bot_geschichte(spiel, drehbuch):
                    fuehre(b)
            if verhandlung:
                bot_auktion(spiel, fuehre)
            # Mit Diagnose drei Durchgaenge: ansehen, bei Hinweisen nachpruefen, dann kaufen (AP17)
            for _ in range(3 if spiel.konfig.get("diagnose", False) else 1):
                for b in bot_befehle(spiel):
                    fuehre(b)
        if verhandlung:
            bot_gespraech(spiel, fuehre, taeuscht)
        for b in bot_nach_kauf(spiel):
            fuehre(b)
        spiel.schritt()
    return spiel, aufzeichnung
