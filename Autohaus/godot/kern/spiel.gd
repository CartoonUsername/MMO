class_name KernSpiel
extends RefCounted
## Der Regelkern als Ganzes: Zustand plus befehl() und schritt() (Kapitel 04, 3.2 und 6).
## Spiegel von tools/spiel_ref.Spiel - jede Zahl muss gleich sein (Replay-Test).
## Geld im Zustand in ganzen Cent, in Ereignissen in ganzen Euro.

const KONFIG := {
	"startkasse_cent": 4850000, "region": "walbek", "angebote_je_spieltag": 3,
	"kanal": "onlineboerse", "kanaele": ["hof", "onlineboerse"], "fotos": 12,
	"kundentyp": "familie", "sichtpruefung_minuten": 20,
	"warnschwelle_markttage": 14, "bot_reserve_cent": 500000,
	"verkaufsgespraech": "automatisch", "kunde_wartet_markttage": 14, "auktion_lose": 4,
	"auktion_transport_cent": 15000, "auktion_schritt_cent": 10000,
	"zertifizierung_kosten_cent": 240000, "zertifizierung_dauer_spieltage": 14, "zertifizierung_max_standtage": 84,
	"fixkosten": false, "haendlerrang": "hinterhof", "wettbewerb": false, "stellplaetze": null,
	"zahlungsunfaehigkeit": false, "pruefstufen_getrennt": false, "probefahrt_minuten": 30, "tagesuhr": false,
	"ruhetag": false}

## Tagesuhr (wie spiel_ref.TAGESUHR): Arbeitstag 7 bis 19 Uhr, Minuten je Handlung, Wegzeit beim ersten Besuch.
const TAGESUHR := {"beginn": 420, "feierabend": 1140,
	"minuten": {"pruefen": 20, "probefahrt": 30, "pruefauftrag": 30, "kaufen": 20, "hu_vorfuehren": 60,
		"aufbereiten": 15, "fremdreparatur": 15, "gebrauchtteil": 30, "an_grosshandel": 20, "markt_beobachten": 20,
		"kredit_aufnehmen": 30, "kredit_tilgen": 10, "auktion_betreten": 120, "zertifizierung": 30,
		"haendlerkennzeichen": 45, "verschrotten": 30, "ausbauen": 20, "zweigbetrieb": 20,
		"ueberstellen": 60, "ausschreiben": 20, "einstellen": 30, "kuendigen": 15, "gehalt_aendern": 15, "bankpartner": 45,
		"einkaufsauftrag": 10, "paket_kaufen": 30, "kundenauftrag": 10,
		"markenvertrag": 60, "neuwagen_kaufen": 20, "einlagern": 30, "auslagern": 30,
		"rivalenangebot": 15}}
const MIT_WEG := ["pruefen", "probefahrt", "pruefauftrag", "kaufen", "pruefschritt", "pruefroutine"]

## Probefahrt als Pruefstufe (wie spiel_ref): Sichtpruefung deckt nur ihre Baugruppen auf, der Rest kommt mit der
## Probefahrt (Kaltstart 65, Probefahrt 75 Prozent Treffer); ohne Probefahrt: Auktionen, Insolvenzposten, Import.
const SICHT_DECKT := ["karosserie", "lack", "reifen", "bremsen", "innenraum"]
const PROBEFAHRT_TREFFER := {"motor": 75, "getriebe": 75, "fahrwerk": 75, "bremsen": 75, "elektrik": 65}
const OHNE_PROBEFAHRT := ["haendlerauktion", "onlineauktion", "insolvenzposten", "import"]
## Pruefauftraege am Angebot (wie spiel_ref.PRUEFAUFTRAG): Technikpruefung, Vollcheck, Gutachten.
const NEUN := ["motor", "getriebe", "karosserie", "fahrwerk", "bremsen", "reifen", "elektrik", "innenraum", "lack"]
const PRUEFAUFTRAG := {
	"technikpruefung": {"treffer": {"motor": 85, "getriebe": 85, "karosserie": 85, "fahrwerk": 85, "bremsen": 85},
		"minuten": 60},
	"vollcheck": {"treffer": {"motor": 92, "getriebe": 92, "karosserie": 92, "fahrwerk": 92, "bremsen": 92,
		"reifen": 92, "elektrik": 92, "innenraum": 92, "lack": 92}, "minuten": 150},
	"gutachten": {"treffer": {"motor": 97, "getriebe": 97, "karosserie": 97, "fahrwerk": 97, "bremsen": 97,
		"reifen": 97, "elektrik": 97, "innenraum": 97, "lack": 97}, "minuten": 180},
}
const PRUEFSTUFEN_FOLGE := ["sichtpruefung", "probefahrt", "technikpruefung", "vollcheck", "gutachten"]
const OHNE_WERKSTATT := ["onlineauktion", "import"]
const VOLLCHECK_PRUEFPUNKTE := 80
## Diagnose-Meisterschaft (wie spiel_ref, K9 meisterschaft, AP17): Bonus je Stufe, Aufstiegsregeln, Betrugshinweise,
## einzelne Pruefschritte, Pruefroutinen, verschwiegene Unfaelle je Quelle.
const DIAGNOSEBONUS := [0, 6, 12, 18, 24]
const DIAGNOSE_STUFEN := [[2, 5, 50], [3, 10, 70], [4, 20, 80]]
const DIAGNOSE_SERIE_STUFE5 := 10
const DIAGNOSE_FENSTER := 20
const BETRUGSHINWEISE := {
	"tachomanipulation": [["papierpruefung", 75, "papier"], ["sichtpruefung", 65, "sichtbar"],
		["papierpruefung", 60, "papier"], ["fehlerspeicher", 80, "messbar"], ["sichtpruefung", 45, "sichtbar"],
		["historienabgleich", 70, "messbar"]],
	"unfall_verschwiegen": [["sichtpruefung", 60, "sichtbar"], ["lackschichtmessung", 90, "messbar"],
		["unterbodenpruefung", 80, "sichtbar"], ["papierpruefung", 55, "papier"], ["historienabgleich", 70, "messbar"]],
}
const UNFALL_VERSCHWIEGEN_PROZENT := {"privatinserat": 10, "zeitungsanzeige": 11, "haendlerauktion": 6,
	"onlineauktion": 8, "inzahlungnahme": 9, "insolvenzposten": 7, "behoerdenverkauf": 3, "leasingrueckgabe": 4,
	"haendlerkollege": 5, "import": 14, "nachlass": 5, "bekanntenkreis": 3}
const UNFALL_ANTEIL_PROZENT := 26
const PRUEFSCHRITTE := {
	"papierpruefung": {"kosten_eur": 0, "minuten": 15, "treffer": {}},
	"historienabgleich": {"kosten_eur": 15, "minuten": 10, "treffer": {}},
	"lackschichtmessung": {"kosten_eur": 29, "minuten": 15, "treffer": {"karosserie": 90, "lack": 90}},
	"fehlerspeicher": {"kosten_eur": 25, "minuten": 15, "treffer": {"motor": 85, "getriebe": 85, "elektrik": 85}},
}
## Spielfigur (wie spiel_ref, AP20).
const HERKUENFTE := {"werkstatt": {"diagnose_stufe": 2}, "verkauf": {"ruf_kaeufer": 5},
	"kaufmann": {"erspartes_cent": 300000}}
const STARTAUTOS := ["kleinwagen", "mittelklasse", "transporter"]
const ANREDEN := ["frau", "herr", "keine"]
## Aussehen der Spielfigur (nur Darstellung): die ersten drei immer, die weiteren seit AP175 und nur, wenn angegeben.
const AUSSEHEN_PFLICHT := {"haut": [0, 9], "haar": [0, 9], "kleidung": [0, 9]}
const AUSSEHEN_MEHR := {"figur": [0, 63], "hose": [0, 9], "schuhe": [0, 9], "groesse": [150, 205], "statur": [0, 2]}
## Bau-Engine (wie spiel_ref, AP26): Daten in KernAusbauDaten (erzeugt aus betrieb.json).
const BAUSTELLEN_MAX := 2
## Immobilien-Engine (wie spiel_ref, AP28).
const GRUNDSTUECKE := {
	"lagerplatz_walbek": {"qm": 650, "eur_qm": 95, "nutzung": "abstellflaeche", "plaetze": 20, "gebaeude_eur": 0},
	"freiflaeche_bockwiesen": {"qm": 1800, "eur_qm": 55, "nutzung": "abstellflaeche", "plaetze": 50, "gebaeude_eur": 0},
	"bauluecke_grauthal": {"qm": 780, "eur_qm": 210, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0},
	"halle_lindhafen": {"qm": 1200, "eur_qm": 140, "nutzung": "halle", "plaetze": 24, "gebaeude_eur": 60000},
}
const HOF_EUR_QM := 95
## Immobilienmarkt (wie spiel_ref, AP50): weitere Grundstuecke, nur mit Schalter immobilienmarkt, je ab Spieltag.
const GRUNDSTUECKE_MARKT := {
	"tankstelle_seegrund": {"qm": 1020, "eur_qm": 110, "nutzung": "halle", "plaetze": 18, "gebaeude_eur": 35000, "ab_spieltag": 1},
	"autohaus_weidner_oberdorne": {"qm": 1584, "eur_qm": 65, "nutzung": "halle", "plaetze": 32, "gebaeude_eur": 90000, "ab_spieltag": 60},
	"gewerbeflaeche_drahtzieherweg": {"qm": 1440, "eur_qm": 85, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0, "ab_spieltag": 120},
	"schotterplatz_lindhafen": {"qm": 900, "eur_qm": 80, "nutzung": "abstellflaeche", "plaetze": 30, "gebaeude_eur": 0, "ab_spieltag": 1},
	"seeblick_seeweg": {"qm": 840, "eur_qm": 240, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0, "ab_spieltag": 30},
	"eckgrundstueck_muehlentor": {"qm": 840, "eur_qm": 230, "nutzung": "bauland", "plaetze": 0, "gebaeude_eur": 0, "ab_spieltag": 200},
}
## Region je Grundstueck (wie spiel_ref, AP48): Nachfrage eines eigenen Autohauses.
const GRUNDSTUECK_REGION := {"lagerplatz_walbek": "walbek", "freiflaeche_bockwiesen": "oberdorne",
	"bauluecke_grauthal": "grauthal_mitte", "halle_lindhafen": "lindhafen",
	"tankstelle_seegrund": "seegrund",
	"autohaus_weidner_oberdorne": "oberdorne",
	"gewerbeflaeche_drahtzieherweg": "walbek",
	"schotterplatz_lindhafen": "lindhafen",
	"seeblick_seeweg": "seegrund",
	"eckgrundstueck_muehlentor": "grauthal_mitte"}
const IMMO := {"kauf_nebenkosten_promille": 65, "verkauf_promille": 36, "pacht_promille_jahr": 50,
	"verpachtung_promille_jahr": 45, "grundsteuer_promille_jahr": 3, "beleihung_promille": 480,
	"wert_promille_jahr": 25, "streuung_promille": [-30, 40]}
## Zulassungsstelle und Schrottplatz (wie spiel_ref, AP18).
const ZULASSUNG_ORT := "zulassungsstelle"
const HAENDLERKENNZEICHEN := {"gebuehr_eur": 60, "versicherung_eur": 540, "marktmonate": 12}
const SCHROTT_ORT := "schrottplatz_immen"
## Zweigbetriebe (wie spiel_ref, AP29): Standorte aus K10, Hofleitung je Marktmonat, Ueberfuehrung, Schwerpunkt.
## Zahlen aus daten/betriebsfuehrung.json (AP29 bis AP34), erzeugt nach KernAusbauDaten.
const HOFLEITUNG_EUR_MONAT: int = KernAusbauDaten.BETRIEBSFUEHRUNG["zweigbetrieb"]["hofleitung_eur_monat"]
const UEBERFUEHRUNG_EUR: int = KernAusbauDaten.BETRIEBSFUEHRUNG["zweigbetrieb"]["ueberfuehrung_eur"]
const SCHWERPUNKT_PROMILLE: int = KernAusbauDaten.BETRIEBSFUEHRUNG["zweigbetrieb"]["schwerpunkt_promille"]
## Mitarbeiter (wie spiel_ref, AP30): einstellbare Rollen, Anzeige, Fristen, Lohnaufschlag, Material im Haus,
## Verkaeufer-Hebel (K1), Stimmung und Namen der Bewerber.
## Bank und Zusatzprodukte (wie spiel_ref, AP31).
const BANK: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["verkaufsprodukte"]["bank"]
const ZUSATZ: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["verkaufsprodukte"]["zusatz"]
const PRODUKTE: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["verkaufsprodukte"]["produkte"]
## Inserate und Werbung (wie spiel_ref, AP32).
const INSERAT_KANAELE: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["inserate"]["kanaele"]
const FOTOS: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["inserate"]["fotos"]
const INSERAT_MINUTEN: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["inserate"]["minuten"]
const PROFI_PROMILLE: int = KernAusbauDaten.BETRIEBSFUEHRUNG["inserate"]["profi_promille"]
const WERBUNG: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["inserate"]["werbung"]
const EINSTELLBAR: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]["einstellbar"]
## Einkaeufer und Paketkauf (wie spiel_ref, AP33).
## Kundenwerkstatt (wie spiel_ref, AP34).
## Markenvertrag (wie spiel_ref, AP36): Zahlen aus daten/fortschritt.json.
const MARKENVERTRAG := KernAusbauDaten.FORTSCHRITT["markenvertrag"]
const KUNDENARBEITEN: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["kundenwerkstatt"]["arbeiten"]
const KUNDENARBEIT_TAGE: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["kundenwerkstatt"]["arbeit_tage"]
const KUNDENWERKSTATT: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["kundenwerkstatt"]
const EINKAUF: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["einkauf"]
const PERSONAL: Dictionary = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]
const STIMMUNGEN: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]["stimmungen"]
const STIMMUNG_FEHLER_PROZENT: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]["stimmung_fehler_prozent"]
const VORNAMEN: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]["vornamen"]
const NACHNAMEN: Array = KernAusbauDaten.BETRIEBSFUEHRUNG["personal"]["nachnamen"]
const KALTSTART_TREFFER := {"motor": 65, "elektrik": 65}
const PRUEFROUTINEN := {
	"kurz": {"id": "routine_kurz", "besichtigungen": 10, "stufe": 1, "minuten": 28, "zeitgewinn_prozent": 25},
	"haus": {"id": "routine_standard", "besichtigungen": 30, "stufe": 3, "minuten": 83, "zeitgewinn_prozent": 35},
}
## Orte mit Spielwirkung (wie spiel_ref): HU an der Pruefstelle, Aufbereitung in Walbek.
const HU_ORT := "pruefstelle_grauthal"
const AUFBEREITUNG_ORT := "aufbereitung_walbek"
const NACHPRUEFUNG_FRIST_MARKTTAGE := 28
## Weitere Orte (wie spiel_ref): Fremdwerkstaetten und Regionalbank.
const FREMDWERKSTAETTEN := {
	"werkstatt_kessel": {"bauteile": ["motor", "getriebe", "fahrwerk", "bremsen", "elektrik", "karosserie"],
		"satz": "fremd_frei", "durchlauf": 0.5, "ziel": 2, "warten": 0},
	"reifenhaus_jandt": {"bauteile": ["reifen"], "satz": "fremd_frei", "durchlauf": 0.0, "ziel": 2, "warten": 0},
	"lackiererei_brauch": {"bauteile": ["lack", "karosserie"], "satz": "fremd_markengebunden", "durchlauf": 1.0,
		"ziel": 1, "warten": 21},
}
const BANK_ORT := "regionalbank_grauthal"
const GEBRAUCHTTEIL := {"ort": "teilehof_grasnick", "teileanteil": 0.1, "haelt": 0.6,
	"bauteile": ["motor", "getriebe", "karosserie", "fahrwerk", "bremsen", "elektrik", "innenraum"]}
const SPEDITION_ORT := "speditionshof_walbek"
## Marktbeobachtung (wie spiel_ref.MARKTORTE).
const MARKTORTE := {
	"nordkranz_filiale_walbek": {"segmente": ["kleinwagen", "kompaktklasse", "mittelklasse", "suv_gelaendewagen"],
		"faktor": 0.97, "preiskampf": ["kleinwagen", "kompaktklasse"]},
	"autohaus_lenkeit": {"segmente": ["kompaktklasse", "mittelklasse", "obere_mittelklasse"], "faktor": 1.0, "preiskampf": []},
}
const PREISKAMPF_FAKTOR := 0.94
## Ruf bei Kaeufern (wie spiel_ref): Punkte, Faktor 1 + Punkte/100 auf die Verkaufschance.
const RUF_RUECKABWICKLUNG := -4
const RUF_ERHOLUNG_SPIELTAGE := 28

## So spielt das Spiel (Szene, Story-Replay): wie spiel_ref.SPIELMODUS.
const SPIELMODUS := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true, "nebenquest_ereignisse": true, "mangelhinweise": true, "sammlungen": true,
	"fahrzeugvielfalt": true, "einkaufsauswahl": true}
## Der Spielmodus vor der Einkaufsauswahl AP143 (bis 2026-12-16): alle Marktangebote, alle Segmente.
const SPIELMODUS_V26 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true, "nebenquest_ereignisse": true, "mangelhinweise": true, "sammlungen": true,
	"fahrzeugvielfalt": true}
## Der Spielmodus vor der Fahrzeugvielfalt AP115 (bis 2026-12-03): 10 Segmente, 8 Marken.
const SPIELMODUS_V25 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true, "nebenquest_ereignisse": true, "mangelhinweise": true, "sammlungen": true}
## Der Spielmodus vor den Sammlungen AP55 (bis 2026-12-01).
const SPIELMODUS_V24 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true, "nebenquest_ereignisse": true, "mangelhinweise": true}
## Der Spielmodus vor den Mangelhinweisen AP54 (bis 2026-12-01).
const SPIELMODUS_V23 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true, "nebenquest_ereignisse": true}
## Der Spielmodus vor den Ereignissen fuer Nebenquests AP53 (bis 2026-12-01).
const SPIELMODUS_V22 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true,
	"immobilienmarkt": true}
## Der Spielmodus vor dem Immobilienmarkt AP50 (bis 2026-12-01).
const SPIELMODUS_V21 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100, "standortbau": true}
## Der Spielmodus vor den eigenen Autohaeusern AP48 (bis 2026-12-01).
const SPIELMODUS_V20 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true,
	"startkasse_cent": KernAusbauDaten.BETRIEBSFUEHRUNG["start"]["kasse_eur"] * 100}
## Der Spielmodus vor dem Startkapital AP47 (Startkasse 48.500 EUR aus KONFIG, bis 2026-12-01).
const SPIELMODUS_V19 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true, "nebenquests": true}
## Der Spielmodus vor den Nebenquests AP41 (bis 2026-12-01).
const SPIELMODUS_V18 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true, "betrugsmuster": true}
## Nebenquests (AP41): ein angebotener Auftrag verfaellt nach so vielen Spieltagen (wie spiel_ref).
const NEBENQUEST_ANGEBOT_SPIELTAGE := 7
## Der Spielmodus vor den Betrugsmustern AP39 (bis 2026-12-01).
const SPIELMODUS_V17 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true, "rivalen": true}
## Der Spielmodus vor den Rivalen-Autohaeusern (bis Abend 2026-11-30).
const SPIELMODUS_V16 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true, "saisonplanung": true}
## Der Spielmodus vor Winterlager und Marktwellen (bis Abend 2026-11-30).
const SPIELMODUS_V15 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true,
	"markenvertrag": true}
## Der Spielmodus vor dem Markenvertrag (bis Abend 2026-11-30).
const SPIELMODUS_V14 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true, "rangaufstieg": true}
## Der Spielmodus vor dem Haendlerrang als Fortschritt (bis Abend 2026-11-30).
const SPIELMODUS_V13 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true, "kundenwerkstatt": true}
## Der Spielmodus vor der Kundenwerkstatt (bis Abend 2026-11-30).
const SPIELMODUS_V12 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true, "einkauf": true}
## Der Spielmodus vor Einkaeufer und Paketkauf (bis Abend 2026-11-30).
const SPIELMODUS_V11 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true, "inserate": true}
## Der Spielmodus vor Inseraten und Werbung (bis Abend 2026-11-30).
const SPIELMODUS_V10 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true,
	"verkaufsprodukte": true}
## Der Spielmodus vor Bank und Zusatzprodukten (bis Abend 2026-11-30).
const SPIELMODUS_V9 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true, "mitarbeiter": true}
## Der Spielmodus vor den Mitarbeitern (bis Abend 2026-11-30).
const SPIELMODUS_V8 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true, "zweigbetriebe": true}
## Der Spielmodus vor den Zweigbetrieben (bis Abend 2026-11-30).
const SPIELMODUS_V7 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true, "immobilien": true}
## Der Spielmodus vor der Immobilien-Engine (bis Abend 2026-11-30).
const SPIELMODUS_V6 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true, "ausbau": true}
## Der Spielmodus vor der Bau-Engine (bis Abend 2026-11-30).
const SPIELMODUS_V5 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true, "diagnose": true}
## Der Spielmodus vor der Diagnose-Meisterschaft (bis Abend 2026-11-30), fuer das Replay mit Abendberichten.
const SPIELMODUS_V4 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true,
	"ruhetag": true}
## Der Spielmodus vor dem Ruhetag (bis Abend 2026-11-30), fuer die Replays mit Tagesuhr.
const SPIELMODUS_V3 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true, "tagesuhr": true}
## Der Spielmodus vor der Tagesuhr (bis Mittag 2026-11-30), fuer die Replays dieses Tages.
const SPIELMODUS_V2 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000, "pruefstufen_getrennt": true}
## Der Spielmodus vor der Probefahrt-Pruefstufe (bis 2026-11-29), fuer die alten Golden-Vektoren und Replays.
const SPIELMODUS_V1 := {"verkaufsgespraech": "spieler", "fixkosten": true, "wettbewerb": true, "stellplaetze": 7,
	"zahlungsunfaehigkeit": true, "bot_reserve_cent": 800000}

var seed: String
var modell: Dictionary
var kanon: Dictionary
var konfig: Dictionary
var faktor: int
var markt: KernMarkt
var protokoll: KernProtokoll
var markttag := 0
var kasse_cent := 0
var angebote: Array = []
var bestand: Array = []
var werkstatt: Array = []
var verkauft: Array = []
var _welt: Dictionary = {}  # Kalender fuer den Monatsabschluss (AP53)
var zaehler := {"angebot": 0, "fahrzeug": 0, "auftrag": 0, "kunde": 0, "gespraech": 0, "los": 0}
var _tagesbuch := {"einnahmen": 0, "ausgaben": 0}
# Geschichte (K4), nur mit quests.json; ohne bleibt das Spiel reiner Handel.
var quests: Dictionary = {}
var statistiken: Dictionary = {}
var entscheidungen: Dictionary = {}
var gesehen: Array = []
var kapitel: Dictionary = {}           ## Nr. -> {"begonnen": spieltag, "abgeschlossen": spieltag oder null}
var gutachten: Array = []
var reklamationen: Array = []
var taeuschungen := 0
var rivale_preiskampf := false
var pleite := false
var kredit: Variant = null      ## Betriebsmittelkredit der Regionalbank (Dictionary) oder null
var haendlerkennzeichen_bis: Variant = null  ## letzter Markttag des roten Kennzeichens (AP18) oder null
var charakter: Variant = null   ## Spielfigur aus dem Charakter-Editor (AP20) oder null
var ausbau: Dictionary = _ausbau_neu()  ## Bau-Engine (AP26, nur wirksam mit konfig ausbau)
var immobilien: Dictionary = _immobilien_neu()  ## Immobilien-Engine (AP28, nur wirksam mit konfig immobilien)
var zweig: Dictionary = _zweig_neu()  ## Zweigbetriebe (AP29, nur wirksam mit konfig zweigbetriebe)
var personal: Dictionary = _personal_neu()  ## Mitarbeiter (AP30, nur wirksam mit konfig mitarbeiter)
var verkaufsplus: Dictionary = _verkaufsplus_neu()  ## Bank und Zusatzprodukte (AP31, konfig verkaufsprodukte)
var werbung: Dictionary = {"stufe": 0, "tage": 0, "kosten_cent": 0}  ## Werbung (AP32, konfig inserate)
var einkauf: Dictionary = _einkauf_neu()  ## Einkaufsauftrag und Pakete (AP33, konfig einkauf)
var kundenwerkstatt: Dictionary = _kundenwerkstatt_neu()  ## Kundenauftraege (AP34, konfig kundenwerkstatt)
var marke: Dictionary = _marke_neu()  ## Markenvertrag und Neuwagen (AP36, konfig markenvertrag)
var rivalen: Dictionary = _rivalen_neu()  ## Rivalen-Autohaeuser (AP38, konfig rivalen)
var betrug_folgen: Array = []  ## spaete Folgen uebersehener Betrugsmuster (AP39, konfig betrugsmuster)
var nebenquests: Dictionary = {}  ## Stand der Nebenquests (AP41, konfig nebenquests)
var _alben: Variant = null  ## AP55: Zwischenspeicher der Albumfelder, aus dem Protokoll abgeleitet
var standortbau: Dictionary = _standortbau_neu()  ## eigene Autohaeuser und Standort-Ausbau (AP48)
var migrationen: Array = []  ## Migrationsberichte des Spielstands (AP42); nur Kopfdaten, kein Spielzustand
var uhr_minuten := 420          ## Tagesuhr (nur wirksam mit konfig tagesuhr)
var ruf_kaeufer := 0            ## Ruf bei Kaeufern in Punkten (0 = neutral)
var diagnose: Dictionary = _diagnose_neu()  ## Diagnose-Meisterschaft (nur wirksam mit konfig diagnose)
var inspektion: Dictionary = {}        ## daten/inspektion.json (K9), nur fuer die Anzeige-Hilfen
var verhandlung: Dictionary = {}
var standardmarkt: KernMarkt           ## Bezugsmarkt der K1-Rechnungen (preissim-Standard "autohaus")
var gespraeche: Array = []             ## {id, fahrzeug, status, lage, spiel: KernGespraech, ablauf_markttag, angebot}
var auktion := {"woche": -1, "lose": []}
var zertifikate: Array = []
var pruefung: Variant = null           ## laufende Zertifizierung {zertifikat, rest, kosten_cent}
var _wochenbuch := {"ergebnis": 0, "verkaeufe": 0, "einkaeufe": 0}
var _quartalsbuch := {"ergebnis": 0, "umsatz": 0}


func _init(p_seed: String, p_modell: Dictionary, kanon_roh: Dictionary, p_konfig: Dictionary = {},
		p_quests: Dictionary = {}, p_verhandlung: Dictionary = {}, p_leer: bool = false) -> void:
	verhandlung = p_verhandlung
	seed = p_seed
	konfig = KONFIG.duplicate(true)
	konfig.merge(p_konfig, true)
	modell = modell_sicht(p_modell, konfig)  # AP115: Preisklassen ueber 120.000 EUR nur mit fahrzeugvielfalt
	kanon = KernBewertung.kanon_tabellen(kanon_roh, konfig)  # AP115: neue Segmente und Marken nur mit fahrzeugvielfalt
	faktor = int(modell["zeit"]["marktzeit_faktor"])
	markt = KernMarkt.new(seed, modell, kanon)
	standardmarkt = KernMarkt.new("autohaus", modell, kanon)
	protokoll = KernProtokoll.new(kanon_roh)
	_welt = {"welt": KernRechnen.ganzzahlig(kanon_roh["welt"])}
	kasse_cent = int(konfig["startkasse_cent"])
	quests = KernRechnen.ganzzahlig(p_quests)
	for s in KernRechnen.ganzzahlig(kanon_roh.get("statistiken", [])):
		statistiken[s["id"]] = s
	if p_leer:
		return  # aus_schnappschuss fuellt den Stand
	if not quests.is_empty():
		_hof_uebernehmen()
	_neue_angebote()
	if not quests.is_empty():
		_pruefe_geschichte()


# ------------------------------------------------------------------ Spielstand (04 Abschnitt 9, 12.4)
const GESPRAECH_FELDER := ["preis", "zb", "geduld", "vertrauen", "offen", "restanteil", "erledigt", "vorweggenommen",
	"eingaben", "runden", "nachlass", "zugestaendnis_aufwand", "zugestaendnis_wert", "reklamationsrisiko",
	"offenlegung", "taeuschung_vorteil", "mit_beleg", "mit_zugestaendnis", "mit_preis", "bedarf_ermittelt",
	"finanziert", "schaetzung", "zusatz_db", "forderungsfaktor", "forderung_eur", "budget_zugestaendnis"]
const FAHRZEUG_FLOAT := ["alter_jahre", "unfall_reparaturkosten_eur", "einkaufspreis_eur"]
const KUNDE_FLOAT := ["preissensibilitaet", "verhandlungsmarge", "budget_eur", "passung"]


## Vollstaendiger Stand, gleiches Format wie spiel_ref.Spiel.schnappschuss (Python laedt ihn, Godot laedt Pythons).
## Laden spielt nichts aus: aller Zufall haengt am Seed und am Anlass (04 Abschnitt 7).
func schnappschuss() -> Dictionary:
	var gs: Array = []
	for g in gespraeche:
		var lage: Dictionary = g["lage"].duplicate(true)
		var belege: Array = lage["belege_vorhanden"].keys()
		belege.sort()
		lage["belege_vorhanden"] = belege
		var sp: KernGespraech = g["spiel"]
		var spiel_d := {}
		for feld in GESPRAECH_FELDER:
			spiel_d[feld] = sp.get(feld)
		var benutzt := {}
		for k in sp.benutzt:
			var ids: Array = sp.benutzt[k].keys()
			ids.sort()
			benutzt[k] = ids
		spiel_d["benutzt"] = benutzt
		var eintrag := {}
		for k in g:
			if k != "lage" and k != "spiel":
				eintrag[k] = g[k]
		eintrag["lage"] = lage
		eintrag["spiel"] = spiel_d
		gs.append(eintrag)
	var kap := {}
	for k in kapitel:
		kap[str(k)] = kapitel[k]
	var stand := {"seed": seed, "konfig": konfig, "markttag": markttag, "kasse_cent": kasse_cent, "angebote": angebote,
		"bestand": bestand, "werkstatt": werkstatt, "verkauft": verkauft, "zaehler": zaehler,
		"ereignisse": protokoll.ereignisse,
		"markt": {"eigene_verkaeufe": markt.eigene_verkaeufe, "eigene_kaeufe": markt.eigene_kaeufe,
			"saettigungsmeldungen": markt.saettigungsmeldungen},
		"entscheidungen": entscheidungen, "gesehen": gesehen, "kapitel": kap, "gutachten": gutachten,
		"taeuschungen": taeuschungen, "reklamationen": reklamationen, "gespraeche": gs, "auktion": auktion,
		"zertifikate": zertifikate, "pruefung": pruefung, "rivale_preiskampf": rivale_preiskampf,
		"pleite": pleite, "buecher": {"tag": _tagesbuch, "woche": _wochenbuch, "quartal": _quartalsbuch}}.duplicate(true)
	if kredit != null:  # nur mit Kredit: aeltere Staende bleiben gleich
		stand["kredit"] = (kredit as Dictionary).duplicate(true)
	if konfig.get("tagesuhr", false):
		stand["uhr_minuten"] = uhr_minuten
	if ruf_kaeufer != 0:
		stand["ruf_kaeufer"] = ruf_kaeufer
	if konfig.get("diagnose", false):
		stand["diagnose"] = diagnose.duplicate(true)
	if haendlerkennzeichen_bis != null:
		stand["haendlerkennzeichen_bis"] = haendlerkennzeichen_bis
	if charakter != null:
		stand["charakter"] = (charakter as Dictionary).duplicate(true)
	if konfig.get("ausbau", false):
		stand["ausbau"] = ausbau.duplicate(true)
	if konfig.get("immobilien", false):
		stand["immobilien"] = immobilien.duplicate(true)
	if konfig.get("zweigbetriebe", false):
		stand["zweig"] = zweig.duplicate(true)
	if konfig.get("mitarbeiter", false):
		stand["personal"] = personal.duplicate(true)
	if konfig.get("verkaufsprodukte", false):
		stand["verkaufsplus"] = verkaufsplus.duplicate(true)
	if konfig.get("inserate", false):
		stand["werbung"] = werbung.duplicate(true)
	if konfig.get("einkauf", false):
		stand["einkauf"] = einkauf.duplicate(true)
	if konfig.get("kundenwerkstatt", false):
		stand["kundenwerkstatt"] = kundenwerkstatt.duplicate(true)
	if konfig.get("markenvertrag", false):
		stand["marke"] = marke.duplicate(true)
	if konfig.get("rivalen", false):
		stand["rivalen"] = rivalen.duplicate(true)
	if konfig.get("betrugsmuster", false):
		stand["betrug_folgen"] = betrug_folgen.duplicate(true)
	if konfig.get("nebenquests", false):
		stand["nebenquests"] = nebenquests.duplicate(true)
	if konfig.get("standortbau", false):
		stand["standortbau"] = standortbau.duplicate(true)
	return stand


static func _floats(d: Dictionary, felder: Array) -> void:
	for f in felder:
		if d.has(f) and d[f] != null:
			d[f] = float(d[f])


## AP115: Segmentmix der Angebote aus preismodell.fahrzeugvielfalt (15 Segmente); ohne Schalter leer = feste
## Tabelle in KernHandel (10 Segmente, wie vor AP115). Wie spiel_ref._segmentgewichte.
func _segmentgewichte() -> Dictionary:
	if not bool(konfig.get("fahrzeugvielfalt", false)):
		return {}
	return modell["fahrzeugvielfalt"]["segmentgewicht"]


## AP115: das Preismodell, wie der Regelkern es sieht. Mit dem Schalter fahrzeugvielfalt ersetzt
## fahrzeugvielfalt.preisklassenfaktor_stuetzpunkte die alte Liste; ohne Schalter dasselbe Objekt. Wie spiel_ref.modell_sicht.
static func modell_sicht(p_modell: Dictionary, p_konfig: Dictionary) -> Dictionary:
	if not bool(p_konfig.get("fahrzeugvielfalt", false)):
		return p_modell
	var m := p_modell.duplicate()
	var n: Dictionary = (p_modell["nachfrage"] as Dictionary).duplicate()
	n["preisklassenfaktor_stuetzpunkte"] = p_modell["fahrzeugvielfalt"]["preisklassenfaktor_stuetzpunkte"]
	m["nachfrage"] = n
	return m

static func _fahrzeug_floats(f: Dictionary) -> void:
	_floats(f, FAHRZEUG_FLOAT)


## Laedt einen Stand aus schnappschuss() - auch nach JSON (Zahlen kommen als Kommazahlen zurueck und werden
## hier auf ihre Typen gebracht).
static func aus_schnappschuss(stand_roh: Dictionary, p_modell: Dictionary, kanon_roh: Dictionary,
		p_quests: Dictionary = {}, p_verhandlung: Dictionary = {}) -> KernSpiel:
	var stand: Dictionary = KernRechnen.ganzzahlig(stand_roh.duplicate(true))
	var s := KernSpiel.new(str(stand["seed"]), p_modell, kanon_roh, stand["konfig"], p_quests, p_verhandlung, true)
	s.markttag = int(stand["markttag"])
	s.kasse_cent = int(stand["kasse_cent"])
	for k in ["angebote", "bestand", "werkstatt", "verkauft", "gesehen", "gutachten", "reklamationen", "zertifikate"]:
		s.set(k, stand[k])
	for liste in [s.angebote, s.bestand]:
		for p in liste:
			_fahrzeug_floats(p["fahrzeug"])
	for los in stand["auktion"]["lose"]:
		_fahrzeug_floats(los["fahrzeug"])
	s.zaehler = stand["zaehler"]
	s.protokoll.ereignisse = stand["ereignisse"]
	s.markt.eigene_verkaeufe = stand["markt"]["eigene_verkaeufe"]
	s.markt.eigene_kaeufe = stand["markt"]["eigene_kaeufe"]
	s.markt.saettigungsmeldungen = int(stand["markt"]["saettigungsmeldungen"])
	s.entscheidungen = stand["entscheidungen"]
	s.kapitel = {}
	for k in stand["kapitel"]:
		s.kapitel[int(k)] = stand["kapitel"][k]
	s.taeuschungen = int(stand["taeuschungen"])
	s.auktion = stand["auktion"]
	s.pruefung = stand["pruefung"]
	s.rivale_preiskampf = bool(stand["rivale_preiskampf"])
	s.pleite = bool(stand.get("pleite", false))
	s.uhr_minuten = int(stand.get("uhr_minuten", TAGESUHR["beginn"]))
	s.ruf_kaeufer = int(stand.get("ruf_kaeufer", 0))
	s.diagnose = KernRechnen.ganzzahlig(stand["diagnose"]) if stand.has("diagnose") else _diagnose_neu()
	s.haendlerkennzeichen_bis = int(stand["haendlerkennzeichen_bis"]) if stand.get("haendlerkennzeichen_bis") != null else null
	s.charakter = KernRechnen.ganzzahlig(stand["charakter"]) if stand.get("charakter") != null else null
	s.ausbau = KernRechnen.ganzzahlig(stand["ausbau"]) if stand.has("ausbau") else _ausbau_neu()
	s.immobilien = KernRechnen.ganzzahlig(stand["immobilien"]) if stand.has("immobilien") else _immobilien_neu()
	s.zweig = KernRechnen.ganzzahlig(stand["zweig"]) if stand.has("zweig") else _zweig_neu()
	s.personal = KernRechnen.ganzzahlig(stand["personal"]) if stand.has("personal") else _personal_neu()
	s.verkaufsplus = KernRechnen.ganzzahlig(stand["verkaufsplus"]) if stand.has("verkaufsplus") else _verkaufsplus_neu()
	s.werbung = KernRechnen.ganzzahlig(stand["werbung"]) if stand.has("werbung") else {"stufe": 0, "tage": 0, "kosten_cent": 0}
	s.einkauf = KernRechnen.ganzzahlig(stand["einkauf"]) if stand.has("einkauf") else _einkauf_neu()
	s.kundenwerkstatt = KernRechnen.ganzzahlig(stand["kundenwerkstatt"]) if stand.has("kundenwerkstatt") else _kundenwerkstatt_neu()
	s.marke = KernRechnen.ganzzahlig(stand["marke"]) if stand.has("marke") else _marke_neu()
	s.rivalen = KernRechnen.ganzzahlig(stand["rivalen"]) if stand.has("rivalen") else _rivalen_neu()
	s.betrug_folgen = KernRechnen.ganzzahlig(stand["betrug_folgen"]) if stand.has("betrug_folgen") else []
	s.nebenquests = KernRechnen.ganzzahlig(stand["nebenquests"]) if stand.has("nebenquests") else {}
	s.standortbau = KernRechnen.ganzzahlig(stand["standortbau"]) if stand.has("standortbau") else _standortbau_neu()
	if stand.has("kredit") and stand["kredit"] != null:
		s.kredit = KernRechnen.ganzzahlig(stand["kredit"])
	s._tagesbuch = stand["buecher"]["tag"]
	s._wochenbuch = stand["buecher"]["woche"]
	s._quartalsbuch = stand["buecher"]["quartal"]
	for g in stand["gespraeche"]:
		var lage: Dictionary = g["lage"]
		for k in lage:
			if str(k).ends_with("_eur") or k == "betragsfaktor":
				lage[k] = float(lage[k])
		_fahrzeug_floats(lage["fahrzeug"])
		_floats(lage["kunde"], KUNDE_FLOAT)
		var schwellen: Dictionary = lage["kunde"]["zusatz_schwellen"]
		for k in schwellen:
			schwellen[k] = float(schwellen[k])
		var belege := {}
		for b in lage["belege_vorhanden"]:
			belege[b] = true
		lage["belege_vorhanden"] = belege
		var posten: Array = []
		for x in lage["posten"]:
			posten.append([x[0], float(x[1]), x[2]])
		lage["posten"] = posten
		var sp := KernGespraech.new(lage, "spieler", p_verhandlung, s.modell)
		for feld in GESPRAECH_FELDER:
			sp.set(feld, g["spiel"][feld])
		var rest: Dictionary = g["spiel"]["restanteil"]
		for k in rest:
			rest[k] = float(rest[k])
		sp.restanteil = rest
		sp.benutzt = {}
		for k in g["spiel"]["benutzt"]:
			var menge := {}
			for x in g["spiel"]["benutzt"][k]:
				menge[x] = true
			sp.benutzt[k] = menge
		if g.has("altwagen"):
			_fahrzeug_floats(g["altwagen"]["fahrzeug"])
		if g["angebot"] != null:
			g["angebot"] = float(g["angebot"])
		g["lage"] = lage
		g["spiel"] = sp
		s.gespraeche.append(g)
	return s


# ------------------------------------------------------------------ Hilfen
static func eur(betrag_cent: int) -> int:
	return KernRechnen.teile_gerundet(betrag_cent, 100)


static func _nummer(kennung: String) -> int:
	return int(kennung.substr(1))


static func _nach_nummer(liste: Array) -> Array:
	var kopie := liste.duplicate()
	kopie.sort_custom(func(a, b): return _nummer(a["id"]) < _nummer(b["id"]))
	return kopie


func spieltag() -> int:
	return markttag / faktor + 1


func _tag() -> Dictionary:
	return KernBewertung.tag_aus_markttag(markttag, modell)


func _schreibe(eid: String, parameter: Dictionary) -> Dictionary:
	return protokoll.schreibe(spieltag(), markttag, eid, parameter)


func _buche(betrag_cent: int) -> void:
	kasse_cent += betrag_cent
	_wochenbuch["ergebnis"] += betrag_cent
	_quartalsbuch["ergebnis"] += betrag_cent
	if betrag_cent > 0:
		_tagesbuch["einnahmen"] += betrag_cent
	else:
		_tagesbuch["ausgaben"] += -betrag_cent


static func _suche(liste: Array, kennung: Variant) -> Variant:
	for e in liste:
		if e["id"] == kennung:
			return e
	return null


# ------------------------------------------------------------------ Angebote
func _neue_angebote() -> void:
	var tag := _tag()
	# Angebote mit laufendem Pruefauftrag (und einen Tag nach dem Ergebnis) haelt der Verkaeufer zurueck
	var gehalten: Array = []
	for a in angebote:
		if a.has("pruefauftrag") or a.get("gehalten", false):
			a.erase("gehalten")
			gehalten.append(a)
	angebote = gehalten
	if ist_ruhetag():
		return
	var anzahl := int(konfig["angebote_je_spieltag"])
	if konfig.get("ruhetag", false) and ist_ruhetag(spieltag() - 1):
		anzahl *= 2  # Montag: die Inserate vom Wochenende kommen dazu
	for i in anzahl:
		zaehler["angebot"] += 1
		var nr: int = zaehler["angebot"]
		var f := KernHandel.erzeuge_angebot(seed, nr, tag, konfig["region"], modell, kanon, "", _segmentgewichte())
		if konfig.get("diagnose", false) and f["unfall"] in ["leicht", "mittel", "schwer"] \
				and KernMarkt.gleichverteilt([seed, "unfall_verschwiegen", nr]) * UNFALL_ANTEIL_PROZENT \
				< float(UNFALL_VERSCHWIEGEN_PROZENT.get(f["einkaufsquelle"], 0)):
			f["unfall_offengelegt"] = false  # der Verkaeufer verschweigt ihn (K9 unfall_verschwiegen)
		var muster := _betrug_erzeugen(f, nr) if konfig.get("betrugsmuster", false) else ""
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		var forderung := KernKalkulation.cent(_forderung(f, mw, nr, tag))
		if muster == "fake_inserat_vorkasse":  # K9: weit unter Markt, damit es lockt
			forderung = KernRechnen.teile_gerundet(KernKalkulation.cent(mw)
				* int(KernAusbauDaten.BETRUG["regeln"]["fake_forderung_promille"]), 1000)
		var a := {"id": "a%d" % nr, "fahrzeug": f, "forderung_cent": forderung,
			"marktwert_cent": KernKalkulation.cent(mw), "geprueft": false}
		if muster != "":
			a["betrug"] = muster
		if konfig.get("einkaufsauswahl", false) and not _in_einkaufsauswahl(a):
			continue  # AP143: nur Schnaeppchen aus den Top-Segmenten kommen auf den Markt
		angebote.append(a)
		_schreibe("inserat_gesichtet", {"angebot": a["id"], "quelle": f["einkaufsquelle"], "fahrzeug": a["id"],
			"preisforderung_eur": eur(forderung), "verkaeufertyp": f["einkaufsquelle"]})


## AP143: die Segmente mit der groessten Markttiefe (preismodell.nachfrage.markttiefe_je_marktmonat), so viele wie
## preismodell.einkaufsauswahl.top_segmente; bei gleicher Tiefe nach Namen. Wie spiel_ref.einkauf_top_segmente.
func einkauf_top_segmente() -> Array:
	var tiefe: Dictionary = modell["nachfrage"]["markttiefe_je_marktmonat"]
	var liste: Array = []
	for seg in kanon["segmente"]:
		if tiefe.has(seg):
			liste.append(seg)
	liste.sort_custom(func(x, y):
		var tx := float(tiefe[x])
		var ty := float(tiefe[y])
		return tx > ty or (tx == ty and String(x) < String(y)))
	return liste.slice(0, int(modell["einkaufsauswahl"]["top_segmente"]))


## AP143 (V52): ein Marktangebot erscheint nur aus einem Top-Segment und mit einer Forderung von hoechstens
## preismodell.einkaufsauswahl.hoechstanteil_promille des Marktwerts. Wie spiel_ref._in_einkaufsauswahl.
func _in_einkaufsauswahl(a: Dictionary) -> bool:
	var promille := int(modell["einkaufsauswahl"]["hoechstanteil_promille"])
	return a["fahrzeug"]["segment"] in einkauf_top_segmente() \
		and int(a["forderung_cent"]) * 1000 <= int(a["marktwert_cent"]) * promille


func _forderung(f: Dictionary, marktwert_eur: float, nr: int, tag: Dictionary) -> float:
	var cfg: Dictionary = modell["einkauf"]["abschlag_erwartet"]
	var grund := float(cfg.get(f["einkaufsquelle"], 0.2))
	var u := KernMarkt.gleichverteilt([seed, "abschlag", nr])
	var abschlag := grund + (u - 0.5) * 2 * float(cfg["streuung"])
	if marktwert_eur < float(cfg["kleinbetrag_grenze_eur"]):
		var anteil := 1.0 - marktwert_eur / float(cfg["kleinbetrag_grenze_eur"])
		abschlag += (float(cfg["kleinbetrag_abschlag_max"]) - grund) * anteil
	abschlag -= markt.einkaufsaufschlag(f["segment"], int(tag["markttag"]))
	abschlag = maxf(0.0, minf(0.6, abschlag))
	var preis := marktwert_eur * (1.0 - abschlag)
	if f["einkaufsquelle"] == "haendlerauktion":
		var nk: Dictionary = modell["nebenkosten"]
		preis += float(nk["auktion_kommission_fix_eur"]) + float(nk["auktion_kommission_anteil"]) * preis
	return preis


# ------------------------------------------------------------------ Befehle
func befehl(b: Dictionary) -> Dictionary:
	var vorher := protokoll.ereignisse.size()
	if pleite:
		return {"ok": false, "grund": "zahlungsunfaehig", "ereignisse": []}
	var bedarf := _zeitbedarf(b)
	var zeit := int(bedarf[0])
	if zeit > 0 and ist_ruhetag():
		return {"ok": false, "grund": "ruhetag", "ereignisse": []}
	if zeit > 0 and uhr_minuten + zeit > int(TAGESUHR["feierabend"]):
		return {"ok": false, "grund": "feierabend", "ereignisse": []}
	var ergebnis: Dictionary
	match b.get("art", ""):
		"pruefen":
			ergebnis = _pruefen(b)
		"kaufen":
			ergebnis = _kaufen(b)
		"reparieren":
			ergebnis = _reparieren(b)
		"inserieren":
			ergebnis = _inserieren(b)
		"papiere_pruefen":
			ergebnis = _papiere_pruefen(b)
		"gutachten":
			ergebnis = _gutachten(b)
		"entscheiden":
			ergebnis = _entscheiden(b)
		"szene_gesehen":
			ergebnis = _szene_gesehen(b)
		"reklamation_bearbeiten":
			ergebnis = _reklamation_bearbeiten(b)
		"gespraech":
			ergebnis = _gespraech_zug(b)
		"auktion_betreten":
			ergebnis = _auktion_betreten(b)
		"auktion_bieten":
			ergebnis = _auktion_bieten(b)
		"zertifizierung":
			ergebnis = _zertifizierung(b)
		"ablehnen":
			ergebnis = _ablehnen(b)
		"schaetzen":
			ergebnis = _schaetzen(b)
		"probefahrt":
			ergebnis = _probefahrt(b)
		"pruefauftrag":
			ergebnis = _pruefauftrag(b)
		"grundstueck":
			ergebnis = _grundstueck(b)
		"ausbauen":
			ergebnis = _ausbauen(b)
		"zweigbetrieb":
			ergebnis = _zweigbetrieb(b)
		"ueberstellen":
			ergebnis = _ueberstellen(b)
		"ausschreiben":
			ergebnis = _ausschreiben(b)
		"einstellen":
			ergebnis = _einstellen(b)
		"kuendigen":
			ergebnis = _kuendigen(b)
		"gehalt_aendern":
			ergebnis = _gehalt_aendern(b)
		"bankpartner":
			ergebnis = _bankpartner(b)
		"zusatzprodukt":
			ergebnis = _zusatzprodukt(b)
		"inserat_gestalten":
			ergebnis = _inserat_gestalten(b)
		"werbung":
			ergebnis = _werbung(b)
		"einkaufsauftrag":
			ergebnis = _einkaufsauftrag(b)
		"paket_kaufen":
			ergebnis = _paket_kaufen(b)
		"kundenauftrag":
			ergebnis = _kundenauftrag(b)
		"markenvertrag":
			ergebnis = _markenvertrag(b)
		"neuwagen_kaufen":
			ergebnis = _neuwagen_kaufen(b)
		"einlagern":
			ergebnis = _einlagern(b)
		"auslagern":
			ergebnis = _auslagern(b)
		"rivalenangebot":
			ergebnis = _rivalenangebot(b)
		"nebenquest":
			ergebnis = _nebenquest(b)
		"standort_bauen":
			ergebnis = _standort_bauen(b)
		"standort_ausbauen":
			ergebnis = _standort_ausbauen(b)
		"angebot_besuchen":
			ergebnis = _angebot_besuchen(b)
		"spielfigur":
			ergebnis = _spielfigur(b)
		"aussehen":
			ergebnis = _aussehen(b)
		"haendlerkennzeichen":
			ergebnis = _haendlerkennzeichen(b)
		"verschrotten":
			ergebnis = _verschrotten(b)
		"pruefschritt":
			ergebnis = _pruefschritt(b)
		"pruefroutine":
			ergebnis = _pruefroutine(b)
		"hu_vorfuehren":
			ergebnis = _hu_vorfuehren(b)
		"aufbereiten":
			ergebnis = _aufbereiten(b)
		"fremdreparatur":
			ergebnis = _fremdreparatur(b)
		"kredit_aufnehmen":
			ergebnis = _kredit_aufnehmen(b)
		"kredit_tilgen":
			ergebnis = _kredit_tilgen(b)
		"gebrauchtteil":
			ergebnis = _gebrauchtteil(b)
		"an_grosshandel":
			ergebnis = _an_grosshandel_befehl(b)
		"markt_beobachten":
			ergebnis = _markt_beobachten(b)
		"zeit_vergeht":
			ergebnis = _zeit_vergeht(b)
		_:
			ergebnis = {"ok": false, "grund": "unbekannter_befehl"}
	if ergebnis["ok"] and zeit > 0:
		uhr_minuten += zeit
		var weg := int(bedarf[1])
		if weg > 0:
			var ang: Dictionary = bedarf[2]
			ang["besucht"] = true
			_schreibe("besichtigung_vereinbart", {"angebot": ang["id"], "ort": ang["fahrzeug"]["einkaufsquelle"],
				"tag": spieltag(), "wegzeit_minuten": weg})
		ergebnis["uhr_minuten"] = uhr_minuten
	if ergebnis["ok"]:
		if not quests.is_empty():
			_pruefe_geschichte()
		ergebnis["ereignisse"] = protokoll.ereignisse.slice(vorher)
	return ergebnis


## Wegzeit zu einem Angebot (wie spiel_ref._wegzeit).
func _wegzeit(a: Dictionary) -> int:
	var wegzeit := 60
	var nr := _nummer(a["id"])
	for q in inspektion.get("einkaufsquellen", []):
		if q["id"] == a["fahrzeug"]["einkaufsquelle"] and q.get("zeitaufwand_minuten") != null:
			var lo := int(q["zeitaufwand_minuten"][0])
			var hi := int(q["zeitaufwand_minuten"][1])
			wegzeit = mini(hi, lo + int(KernMarkt.gleichverteilt([seed, "wegzeit", nr]) * (hi - lo + 1)))
	return wegzeit


## [gesamt, davon Weg, Angebot] in Minuten der Tagesuhr.
func _zeitbedarf(b: Dictionary) -> Array:
	if not konfig.get("tagesuhr", false):
		return [0, 0, {}]
	var art := str(b.get("art", ""))
	var zeit := int(TAGESUHR["minuten"].get(art, 0))
	if art == "pruefen" and b.has("fahrzeug"):
		return [zeit, 0, {}]
	var weg := 0
	var a: Dictionary = {}
	if art in MIT_WEG:
		var gefunden: Variant = _suche(angebote, b.get("angebot"))
		if gefunden != null:
			a = gefunden
			if not a.get("besucht", false):
				weg = _wegzeit(a)
	if art == "inserat_gestalten":
		zeit = int(INSERAT_MINUTEN["grund"]) + int(FOTOS.get(b.get("fotos", "keine"), FOTOS["keine"])["minuten"]) \
			+ (int(INSERAT_MINUTEN["beschreibung"]) if b.get("beschreibung", false) else 0)
	if art == "ueberstellen" and b.get("selbst", false):
		zeit = 0  # die Fahrt hat die Welt schon als zeit_vergeht gebucht
	if art == "probefahrt" and b.get("selbst") != null:
		zeit = int(konfig["probefahrt_minuten"])
	if art == "pruefschritt" and PRUEFSCHRITTE.has(b.get("schritt")):
		zeit = int(PRUEFSCHRITTE[b["schritt"]]["minuten"])
	elif art == "pruefschritt" and konfig.get("betrugsmuster", false) \
			and KernAusbauDaten.BETRUG["schritte"].has(b.get("schritt")):
		zeit = int(KernAusbauDaten.BETRUG["schritte"][b["schritt"]]["minuten"])
		if b["schritt"] in ["inserat_lesen", "nachfrage_telefon"]:
			weg = 0  # vom Schreibtisch aus
	if art == "pruefroutine" and PRUEFROUTINEN.has(b.get("routine")):
		var r: Dictionary = PRUEFROUTINEN[b["routine"]]
		zeit = KernRechnen.teile_gerundet(int(r["minuten"]) * (100 - int(r["zeitgewinn_prozent"])), 100)
	return [zeit + weg, weg, a]


func _zeit_vergeht(b: Dictionary) -> Dictionary:
	if not konfig.get("tagesuhr", false):
		return {"ok": false, "grund": "ohne_tagesuhr"}
	var minuten := int(b.get("minuten", 0))
	if minuten <= 0:
		return {"ok": false, "grund": "minuten_ungueltig"}
	uhr_minuten += minuten
	return {"ok": true, "uhr_minuten": uhr_minuten}


## Sonntag (jeder siebte Spieltag) mit eingeschaltetem Ruhetag.
func ist_ruhetag(tag_nr: int = -1) -> bool:
	var n := spieltag() if tag_nr < 0 else tag_nr
	return konfig.get("ruhetag", false) and n % 7 == 0


# ------------------------------------------------------------------ Abendabschluss (Spiegel von spiel_ref)
func _verkauf_am(tag_nr: int) -> Array:
	var nach_id := {}
	for x in verkauft:
		nach_id[x["id"]] = x
	var roh := 0
	var bleibt := 0
	for e in protokoll.ereignisse:
		if e["id"] == "fahrzeug_verkauft" and int(e["tag"]) == tag_nr and nach_id.has(e["parameter"]["fahrzeug"]):
			var x: Dictionary = nach_id[e["parameter"]["fahrzeug"]]
			roh += int(x["rohertrag_cent"])
			bleibt += int(x["bleibt_uebrig_cent"])
	return [roh, bleibt]


# ------------------------------------------------------------------ Erfolgsbuch (K3, AP40, wie spiel_ref)
## Nur lesen: Erfolge aendern nichts am Spiel und werden aus dem Protokoll abgeleitet (nach dem Laden sofort nachgetragen).
func erfolge_ansicht(erfolge: Dictionary) -> Dictionary:
	var nicht := _nicht_berechenbar()
	var erreicht: Array = []
	var nicht_auswertbar: Array = []
	var verborgen_offen := 0
	var gruppen := {}
	var reihenfolge: Array = []
	for g in erfolge["gruppen"]:
		gruppen[g["id"]] = [0, 0]
		reihenfolge.append(g["id"])
	for e in erfolge["erfolge"]:
		if not gruppen.has(e["gruppe"]):
			gruppen[e["gruppe"]] = [0, 0]
			reihenfolge.append(e["gruppe"])
		gruppen[e["gruppe"]][1] += 1
		var auswertbar := true
		for st in _statistiken_in(e["bedingung"]):
			if st in nicht or not statistiken.has(st):
				auswertbar = false
		if not auswertbar:
			nicht_auswertbar.append(e["id"])
			continue
		if KernTrigger.erfuellt(e["bedingung"], protokoll.ereignisse, statistiken, spieltag()):
			erreicht.append(e["id"])
			gruppen[e["gruppe"]][0] += 1
		elif e.get("verborgen", false):
			verborgen_offen += 1
	var liste: Array = []
	for g in reihenfolge:
		liste.append({"id": g, "erreicht": gruppen[g][0], "gesamt": gruppen[g][1]})
	return {"erreicht": erreicht, "gesamt": (erfolge["erfolge"] as Array).size(), "verborgen_offen": verborgen_offen,
		"nicht_auswertbar": nicht_auswertbar, "gruppen": liste}


static func _statistiken_in(bed: Dictionary) -> Array:
	var aus: Array = []
	if bed.get("form", "") == "statistik":
		aus.append(bed["statistik"])
	for b in bed.get("bedingungen", []):
		for x in _statistiken_in(b):
			if not x in aus:
				aus.append(x)
	if bed.has("bedingung"):
		for x in _statistiken_in(bed["bedingung"]):
			if not x in aus:
				aus.append(x)
	return aus


## Bestleistungen und Serien aus K3 (AUT-7), Spiegel von spiel_ref.rekorde_ansicht. Nur lesen.
func rekorde_ansicht(erfolge: Dictionary) -> Dictionary:
	var nicht := _nicht_berechenbar()
	var best: Array = []
	for b in erfolge["bestleistungen"]:
		var sid: String = b["statistik"]
		if not b.get("im_buch", true) or not statistiken.has(sid) or sid in nicht:
			continue
		best.append({"statistik": sid, "einheit": str(statistiken[sid].get("einheit", "")),
			"wert": KernStatistik.wert(statistiken[sid], protokoll.ereignisse)})
	var serien: Array = []
	for r in erfolge["serien"]:
		if not statistiken.has(r["id"]) or r["id"] in nicht:
			continue
		var w: Variant = KernStatistik.wert(statistiken[r["id"]], protokoll.ereignisse)
		serien.append({"id": r["id"], "beste": 0 if w == null else int(w)})
	return {"bestleistungen": best, "serien": serien}


func _nicht_berechenbar() -> Array:
	var aus: Array = []
	for sid in statistiken:
		var st: Dictionary = statistiken[sid]
		var n: int = (st["aus_ereignissen"] as Array).size()
		var art: String = st["art"]
		var bezug: bool = st.get("bezug") != null and str(st.get("bezug")) != ""
		if (art == "serie" and n != 2) or (art == "verhaeltnis" and not bezug and n != 2) \
				or ((art == "summe" or art == "maximum") and not bezug):
			aus.append(sid)
	return aus


func abendbericht(tag_nr: int) -> Dictionary:
	var heute := _verkauf_am(tag_nr)
	var vortag := _verkauf_am(tag_nr - 1)
	var summe_roh := 0
	var summe_bleibt := 0
	var tage := 0
	for t in range(maxi(1, tag_nr - 7), tag_nr):
		var v := _verkauf_am(t)
		summe_roh += int(v[0])
		summe_bleibt += int(v[1])
		tage += 1
	var zugaben := 0
	for e in protokoll.ereignisse:
		if e["id"] == "zugestaendnis_gemacht" and int(e["tag"]) == tag_nr:
			zugaben += int(e["parameter"]["eigener_aufwand_eur"]) * 100
	var grenze := int(modell["kennzahlen"]["standzeit_markttage_ziel"][1])
	var stand_summe := 0
	var lange := {}
	for p in bestand:
		var s := markttag - int(p["eingang_markttag"])
		stand_summe += s
		if s > grenze:
			lange[p["id"]] = true
	var lange_kosten := 0
	for e in protokoll.ereignisse:
		if e["id"] == "standkosten_verbucht" and int(e["tag"]) == tag_nr + 1 and lange.has(e["parameter"]["fahrzeug"]):
			lange_kosten += int(e["parameter"]["betrag_eur"]) * 100
	var fix := fixkosten_je_markttag_cent() * faktor * 7 if konfig["fixkosten"] else 0
	var schaetzungen: Array = []
	for e in protokoll.ereignisse:
		if e["id"] == "wertschaetzung_aufgeloest":
			schaetzungen.append(int(e["parameter"]["abweichung_prozent"]))
	var ursache := {}
	if zugaben != 0:
		ursache = {"art": "zugaben", "betrag_cent": zugaben}
	elif lange_kosten != 0:
		ursache = {"art": "langsteher", "anzahl": lange.size(), "betrag_cent": lange_kosten}
	var morgen := tag_nr + 1
	var vorschau := {"art": "angebote"}
	var bald := 0
	for w in werkstatt:
		if int(w["rest_markttage"]) <= faktor:
			bald += 1
	if ist_ruhetag(morgen):
		vorschau = {"art": "ruhetag"}
	elif angebote.any(func(a): return a.has("pruefauftrag")):
		vorschau = {"art": "pruefergebnis"}
	elif bald > 0:
		vorschau = {"art": "werkstatt", "anzahl": bald}
	elif kapitel.has(4) and (morgen - 1) % 7 == 0:
		vorschau = {"art": "auktion"}
	var vermoegen := vermoegen_cent()
	var stufen: Array = modell["fortschritt_referenz"]["stufen"]
	var jetzt := 0
	for i in stufen.size():
		if stufen[i]["id"] == konfig["haendlerrang"]:
			jetzt = i
	var ziel := {}
	if jetzt + 1 < stufen.size():
		ziel = {"rang": stufen[jetzt + 1]["id"],
			"fehlt_cent": maxi(0, KernKalkulation.cent(float(stufen[jetzt]["aufstieg_bei_eigenkapital_eur"])) - vermoegen)}
	return {"tag": tag_nr,
		"rohertrag_cent": heute[0], "rohertrag_vortag_cent": vortag[0],
		"rohertrag_woche_cent": KernRechnen.teile_gerundet(summe_roh, tage) if tage > 0 else 0,
		"bleibt_cent": heute[1], "bleibt_vortag_cent": vortag[1],
		"bleibt_woche_cent": KernRechnen.teile_gerundet(summe_bleibt, tage) if tage > 0 else 0,
		"kasse_in_sieben_cent": kasse_cent - fix,
		"standzeit_mittel": KernRechnen.teile_gerundet(stand_summe, bestand.size()) if not bestand.is_empty() else 0,
		"langsteher": lange.size(),
		"schaetzung_prozent": schaetzungen[-1] if not schaetzungen.is_empty() else null,
		"schaetzung_vorher_prozent": schaetzungen[-2] if schaetzungen.size() > 1 else null,
		"ursache": ursache, "vorschau": vorschau, "ziel": ziel, "vermoegen_cent": vermoegen,
		"rueckschlag": int(heute[1]) < 0}


func feierabend() -> bool:
	return konfig.get("tagesuhr", false) and uhr_minuten >= int(TAGESUHR["feierabend"])


func _pruefen(b: Dictionary) -> Dictionary:
	if b.has("fahrzeug"):
		var p: Variant = _suche(bestand, b.get("fahrzeug"))
		if p == null:
			return {"ok": false, "grund": "fahrzeug_unbekannt"}
		if p.get("geprueft", false):
			return {"ok": false, "grund": "schon_geprueft"}
		p["geprueft"] = true
		var befunde_b: Array = []
		for bt in KernBewertung.STANDARDZUSTAND:
			if int(p["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
				befunde_b.append(bt)
		_schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": p["id"], "befunde": befunde_b,
			"dauer_minuten": int(konfig["sichtpruefung_minuten"])})
		return {"ok": true, "befunde": befunde_b}
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	if _fake_vor_ort(a, "sichtpruefung"):
		return {"ok": true, "befunde": [], "hinweise": [], "zurueckgezogen": true}
	var kosten := KernKalkulation.cent(float(modell["einkauf"]["pruefstufen"]["sichtpruefung"]["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if kosten != 0:
		_buche(-kosten)
	var schon := bool(a.get("geprueft", false))
	a["geprueft"] = true
	var deckt: Array = KernBewertung.STANDARDZUSTAND.keys()
	if konfig["pruefstufen_getrennt"]:
		deckt = SICHT_DECKT
		a["geprueft_bauteile"] = _vereinige(a.get("geprueft_bauteile", []), deckt)
	var befunde: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in deckt and int(a["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
			befunde.append(bt)
	_schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde,
		"dauer_minuten": int(konfig["sichtpruefung_minuten"])})
	var hinweise: Array = []
	if konfig.get("diagnose", false):
		if not schon:
			diagnose["besichtigungen"] = int(diagnose["besichtigungen"]) + 1
		hinweise = _hinweise_suchen(a, "sichtpruefung")
	_mangelhinweise_suchen(a, "sichtpruefung")
	return {"ok": true, "befunde": befunde, "hinweise": hinweise}


## Baugruppen in der festen Reihenfolge von STANDARDZUSTAND, ohne Doppelte.
static func _vereinige(alt: Array, neu: Array) -> Array:
	var aus: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in alt or bt in neu:
			aus.append(bt)
	return aus


## Welche Baugruppen eines Angebots geprueft sind (Anzeige: ohne Befund, Befund, offen).
func geprueft_bauteile(a: Dictionary) -> Array:
	if not konfig["pruefstufen_getrennt"]:
		return KernBewertung.STANDARDZUSTAND.keys() if a.get("geprueft", false) else []
	return (a.get("geprueft_bauteile", []) as Array).duplicate()


## Die hoechste erreichte Pruefstufe eines Angebots ("keine", wenn nichts geprueft ist).
func pruefstufe(a: Dictionary) -> String:
	var stufe := "keine"
	for st in PRUEFSTUFEN_FOLGE:
		if (st == "sichtpruefung" and a.get("geprueft", false)) or (st == "probefahrt" and a.get("probefahrt", false)) \
				or st in a.get("pruefstufen", []):
			stufe = st
	return stufe


## Technikpruefung, Vollcheck oder Gutachten an einem Angebot, Spiegel von spiel_ref.Spiel._pruefauftrag.
func _pruefauftrag(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	if _fake_vor_ort(a, "pruefauftrag"):
		return {"ok": true, "zurueckgezogen": true}
	if not konfig["pruefstufen_getrennt"]:
		return {"ok": false, "grund": "pruefauftrag_nicht_vorgesehen"}
	var stufe := str(b.get("stufe", ""))
	if not PRUEFAUFTRAG.has(stufe):
		return {"ok": false, "grund": "stufe_unbekannt"}
	if a.has("pruefauftrag"):
		return {"ok": false, "grund": "pruefung_laeuft"}
	if stufe in a.get("pruefstufen", []):
		return {"ok": false, "grund": "schon_geprueft"}
	if a["fahrzeug"]["einkaufsquelle"] in OHNE_WERKSTATT:
		return {"ok": false, "grund": "kein_zugriff"}
	var st: Dictionary = modell["einkauf"]["pruefstufen"][stufe]
	var kosten := KernKalkulation.cent(float(st["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	var dauer := maxi(1, int(st["dauer_markttage"]))
	a["pruefauftrag"] = {"stufe": stufe, "rest": dauer, "kosten_cent": kosten}
	if stufe == "gutachten":
		_schreibe("gutachten_beauftragt", {"fahrzeug": a["id"], "gutachter": "ilka_marosch",
			"kosten_eur": eur(kosten), "dauer_tage": dauer})
	return {"ok": true, "kosten_cent": kosten, "markttage": dauer}


func _pruefauftrag_fertig(a: Dictionary) -> void:
	var auftrag: Dictionary = a["pruefauftrag"]
	a.erase("pruefauftrag")
	var stufe := str(auftrag["stufe"])
	var nr := _nummer(a["id"])
	var f: Dictionary = a["fahrzeug"]
	var treffer: Dictionary = PRUEFAUFTRAG[stufe]["treffer"]
	var deckt: Array = []
	for bt in treffer:
		if KernMarkt.gleichverteilt([seed, stufe, nr, bt]) * 100 < float(_mit_bonus(treffer[bt])):
			deckt.append(bt)
	var stufen: Array = (a.get("pruefstufen", []) as Array).duplicate()
	stufen.append(stufe)
	a["pruefstufen"] = stufen
	a["gehalten"] = true
	a["geprueft_bauteile"] = _vereinige(a.get("geprueft_bauteile", []), deckt)
	var befunde: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in deckt and int(f["zustand"].get(bt, 2)) >= 3:
			befunde.append(bt)
	if not a.has("befunde_auftrag"):
		a["befunde_auftrag"] = {}
	a["befunde_auftrag"][stufe] = befunde
	var kosten := eur(int(auftrag["kosten_cent"]))
	var minuten: int = PRUEFAUFTRAG[stufe]["minuten"]
	if stufe == "technikpruefung":
		_schreibe("technikpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde, "kosten_eur": kosten,
			"dauer_minuten": minuten})
	elif stufe == "vollcheck":
		_schreibe("vollcheck_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde, "kosten_eur": kosten,
			"dauer_minuten": minuten, "pruefpunkte": VOLLCHECK_PRUEFPUNKTE})
	else:
		var maengel: Array = befunde.duplicate()
		if str(f.get("unfall", "keine")) != "keine":
			maengel.append("unfall_" + str(f["unfall"]))
		if f.get("tacho_manipuliert", false):
			maengel.append("tachomanipulation")
		var note := 0
		for bt in f["zustand"]:
			note = maxi(note, int(f["zustand"][bt]))
		a["gutachten"] = {"zustandsnote": note, "maengel": maengel}
		_schreibe("gutachten_erhalten", {"fahrzeug": a["id"], "zustandsnote": note, "maengel": maengel,
			"merkantiler_minderwert_eur": 0})


func hu_faellig(f: Dictionary) -> bool:
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	var intervall := int(modell["hu"]["intervall_monate"]) * monat
	return (not f.get("hu_gueltig", true)) or f.get("hu_ueberfaellig", false) \
		or int(f.get("hu_markttage_seit", 0)) >= intervall - 3 * monat


func _blockiert(p: Dictionary) -> String:
	for w in werkstatt:
		if w["fahrzeug"] == p["id"]:
			return "in_arbeit"
	if p.has("aufbereitung_auftrag"):
		return "in_arbeit"
	if p.has("gespraech"):
		return "im_gespraech"
	return ""


## Hauptuntersuchung an der Pruefstelle Grauthal, Spiegel von spiel_ref.Spiel._hu_vorfuehren.
func _hu_vorfuehren(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var f: Dictionary = p["fahrzeug"]
	if not hu_faellig(f):
		return {"ok": false, "grund": "hu_nicht_faellig"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var cfg: Dictionary = modell["hu"]
	var nach := int(p.get("hu_nachpruefung_bis", -1)) >= markttag
	var kosten := KernKalkulation.cent(float(cfg["nachpruefung_eur"] if nach else cfg["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
	p["hu_versuche"] = int(p.get("hu_versuche", 0)) + 1
	var technik: Array = modell["zustand"]["technikbauteile"]
	var stufe := 0
	for bt in technik:
		stufe = maxi(stufe, int(f["zustand"].get(bt, 2)))
	var quote := float(cfg["durchfallquote_nach_zustandsstufe"][str(stufe)])
	var bestanden := KernMarkt.gleichverteilt([seed, "hu", p["id"], int(p["hu_versuche"])]) >= quote
	var maengel: Array = []
	if bestanden:
		f["hu_gueltig"] = true
		f["hu_ueberfaellig"] = false
		f["hu_markttage_seit"] = 0
		p.erase("hu_nachpruefung_bis")
	else:
		for bt in technik:
			if int(f["zustand"].get(bt, 2)) >= 3:
				maengel.append(bt)
		p["hu_nachpruefung_bis"] = markttag + NACHPRUEFUNG_FRIST_MARKTTAGE
	_schreibe("hu_vorgefuehrt", {"fahrzeug": p["id"], "ort": HU_ORT, "kosten_eur": eur(kosten)})
	if konfig.get("nebenquest_ereignisse", false):  # AP53
		_schreibe("hu_ergebnis", {"fahrzeug": p["id"], "bestanden": bestanden, "maengel": maengel,
			"nachpruefung_faellig": not bestanden, "km_stand_erfasst": int(f.get("km", 0))})
	return {"ok": true, "bestanden": bestanden, "maengel": maengel, "kosten_cent": kosten, "nachpruefung": nach}


## Aufbereitung in Walbek, Spiegel von spiel_ref.Spiel._aufbereiten.
func _aufbereiten(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var cfg: Dictionary = modell["aufbereitung"]
	var umfang := str(b.get("umfang", ""))
	if not cfg["umfang"].has(umfang) or umfang == "keine":
		return {"ok": false, "grund": "umfang_unbekannt"}
	if p.has("standort"):
		return {"ok": false, "grund": "nicht_am_hof"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var f: Dictionary = p["fahrzeug"]
	var kosten := KernKalkulation.cent(float(cfg["umfang"][umfang]["kosten_eur"]) * float(cfg["segment_kostenfaktor"][f["segment"]]))
	var wer := AUFBEREITUNG_ORT
	if b.get("im_haus", false):  # Aufbereiter im eigenen Betrieb (AP30): nur Material
		wer = _freier_aufbereiter()
		if wer in ["nicht_vorgesehen", "kein_aufbereiter", "kein_arbeitsplatz", "aufbereiter_belegt"]:
			return {"ok": false, "grund": wer}
		kosten = KernRechnen.teile_gerundet(kosten * int(PERSONAL["material_prozent"]), 100)
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
	var dauer := maxi(1, int(cfg["umfang"][umfang]["dauer_markttage"]))
	p["aufbereitung_auftrag"] = {"umfang": umfang, "rest": dauer, "kosten_cent": kosten, "dauer": dauer,
		"wert_vorher_cent": KernKalkulation.cent(KernBewertung.marktwert(f, _tag(), markt, modell, kanon)["marktwert_eur"])}
	if wer != AUFBEREITUNG_ORT:
		p["aufbereitung_auftrag"]["mitarbeiter"] = wer
	_schreibe("aufbereitung_begonnen", {"fahrzeug": p["id"], "umfang": umfang, "mitarbeiter": wer})
	return {"ok": true, "kosten_cent": kosten, "markttage": dauer}


## Was eine Fremdwerkstatt fuer eine Baugruppe verlangt (nur lesen), Spiegel von spiel_ref.
func fremdreparatur_angebot(fid: String, ort: String, bauteil: String) -> Dictionary:
	var p: Variant = _suche(bestand, fid)
	if p == null or not FREMDWERKSTAETTEN.has(ort) or not bauteil in FREMDWERKSTAETTEN[ort]["bauteile"]:
		return {}
	var cfg: Dictionary = FREMDWERKSTAETTEN[ort]
	var r := KernBewertung.reparaturkosten(p["fahrzeug"], bauteil, "standard", str(cfg["satz"]), null, modell, kanon)
	var markttage := int(cfg["warten"])
	if float(cfg["durchlauf"]) > 0.0:
		markttage += int(ceil(float(r["dauer_markttage"]) * float(cfg["durchlauf"])))
	return {"kosten_cent": KernKalkulation.cent(float(r["gesamt_eur"])), "markttage": markttage,
		"stunden": maxi(1, int(ceil(float(r["stunden"])))), "ziel": int(cfg["ziel"])}


func _fremdreparatur(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var ort := str(b.get("werkstatt", ""))
	var bauteil := str(b.get("bauteil", ""))
	if not FREMDWERKSTAETTEN.has(ort):
		return {"ok": false, "grund": "werkstatt_unbekannt"}
	if not bauteil in FREMDWERKSTAETTEN[ort]["bauteile"]:
		return {"ok": false, "grund": "bauteil_nicht_hier"}
	var ziel := int(FREMDWERKSTAETTEN[ort]["ziel"])
	if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= ziel:
		return {"ok": false, "grund": "nicht_noetig"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var a := fremdreparatur_angebot(p["id"], ort, bauteil)
	if int(a["kosten_cent"]) > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-int(a["kosten_cent"]))
	p["reparatur_cent"] = int(p["reparatur_cent"]) + int(a["kosten_cent"])
	zaehler["auftrag"] = int(zaehler["auftrag"]) + 1
	var wid := "w%d" % int(zaehler["auftrag"])
	var w := {"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": int(a["kosten_cent"]),
		"rest_markttage": int(a["markttage"]), "stunden": int(a["stunden"]), "werkstatt": ort, "ziel": ziel}
	_schreibe("fremdwerkstatt_beauftragt", {"auftrag": wid, "werkstatt": ort, "kosten_eur": eur(int(a["kosten_cent"])),
		"dauer_tage": (int(a["markttage"]) + faktor - 1) / faktor})
	if int(a["markttage"]) <= 0:
		_werkstatt_fertig(w)
	else:
		werkstatt.append(w)
	return {"ok": true, "auftrag": wid, "kosten_cent": int(a["kosten_cent"]), "markttage": int(a["markttage"])}


func gebrauchtteil_angebot(fid: String, bauteil: String) -> Dictionary:
	var p: Variant = _suche(bestand, fid)
	if p == null or not bauteil in GEBRAUCHTTEIL["bauteile"]:
		return {}
	var r := KernBewertung.reparaturkosten(p["fahrzeug"], bauteil, "standard", "eigene_werkstatt", null, modell, kanon)
	var anteil := float(GEBRAUCHTTEIL["teileanteil"])
	return {"kosten_cent": KernKalkulation.cent(float(r["teile_eur"]) * anteil + float(r["arbeit_eur"])),
		"teile_cent": KernKalkulation.cent(float(r["teile_eur"]) * anteil),
		"markttage": maxi(1, int(ceil(float(r["dauer_markttage"])))), "stunden": maxi(1, int(ceil(float(r["stunden"]))))}


func _gebrauchtteil(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var bauteil := str(b.get("bauteil", ""))
	if not bauteil in GEBRAUCHTTEIL["bauteile"]:
		return {"ok": false, "grund": "bauteil_nicht_hier"}
	if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= 2:
		return {"ok": false, "grund": "nicht_noetig"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var a := gebrauchtteil_angebot(p["id"], bauteil)
	if int(a["kosten_cent"]) > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-int(a["kosten_cent"]))
	p["reparatur_cent"] = int(p["reparatur_cent"]) + int(a["kosten_cent"])
	zaehler["auftrag"] = int(zaehler["auftrag"]) + 1
	var wid := "w%d" % int(zaehler["auftrag"])
	werkstatt.append({"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": int(a["kosten_cent"]),
		"rest_markttage": int(a["markttage"]), "stunden": int(a["stunden"]), "qualitaet": "gebrauchtteil"})
	_schreibe("teil_bestellt", {"teil": "gebrauchtteil_" + bauteil, "bauteil": bauteil, "kosten_eur": eur(int(a["teile_cent"])),
		"lieferzeit_tage": 0, "herkunft": GEBRAUCHTTEIL["ort"]})
	_schreibe("werkstattauftrag_erstellt", {"auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil,
		"qualitaetsstufe": "gebrauchtteil", "kosten_geplant_eur": eur(int(a["kosten_cent"])), "dauer_geplant_stunden": int(a["stunden"])})
	_werkstatt_begonnen(wid)
	return {"ok": true, "auftrag": wid, "kosten_cent": int(a["kosten_cent"]), "markttage": int(a["markttage"])}


func marktbericht(ort: String) -> Array:
	if not MARKTORTE.has(ort):
		return []
	var cfg: Dictionary = MARKTORTE[ort]
	var tag := _tag()
	var aus: Array = []
	for seg in cfg["segmente"]:
		var idx: Dictionary = markt.index(seg, markttag)
		var ref := KernBewertung.fahrzeug({"segment": seg})
		var preis: float = KernBewertung.marktwert(ref, tag, markt, modell, kanon)["inseratsniveau_eur"]
		var faktor := float(cfg["faktor"]) * (PREISKAMPF_FAKTOR if rivale_preiskampf and seg in cfg["preiskampf"] else 1.0)
		aus.append({"segment": seg, "index_hundertstel": int(floor(float(idx["wert"]) * 100 + 0.5)),
			"ursachen": (idx["ursachen"] as Array).duplicate(), "preis_cent": KernKalkulation.cent(preis * faktor)})
	return aus


func _markt_beobachten(b: Dictionary) -> Dictionary:
	var bericht := marktbericht(str(b.get("ort", "")))
	if bericht.is_empty():
		return {"ok": false, "grund": "ort_unbekannt"}
	_schreibe("marktbericht_gelesen", {"tag": spieltag(), "segmente": bericht.map(func(x): return x["segment"])})
	return {"ok": true, "bericht": bericht}


func grosshandel_gebot_cent(fid: String) -> int:
	var p: Variant = _suche(bestand, fid)
	if p == null:
		return 0
	var gh: Dictionary = modell["grosshandel"]
	var mw: float = KernBewertung.marktwert(p["fahrzeug"], _tag(), markt, modell, kanon)["marktwert_eur"]
	return KernKalkulation.cent(maxf(0.0, mw * float(gh["gebot_anteil_am_marktwert"]) - float(gh["abzug_fix_eur"])))


func _an_grosshandel_befehl(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var erloes := grosshandel_gebot_cent(p["id"])
	_an_grosshandel(p)
	return {"ok": true, "erloes_cent": erloes}


func _werkstatt_fertig(w: Dictionary) -> void:
	var p: Dictionary = _suche(bestand, w["fahrzeug"])
	var ziel := int(w.get("ziel", modell["reparatur"]["zielstufe_nach_reparatur"]))
	var mit: Variant = _mitarbeiter(w.get("mitarbeiter"))
	if mit != null:
		ziel = _mechaniker_fertig(w, mit, p, ziel)
		if ziel < 0:
			return  # Nacharbeit: der Auftrag bleibt in der Werkstatt
	var notloesung: bool = w.get("qualitaet", "") == "notloesung"
	if w.get("qualitaet", "") == "gebrauchtteil":
		var haelt := KernMarkt.gleichverteilt([seed, "gebrauchtteil", w["id"]]) < float(GEBRAUCHTTEIL["haelt"])
		notloesung = not haelt
	if notloesung:  # K10: haelt, aber nicht lange
		ziel = 3
		p["fahrzeug"]["notloesungen"] = int(p["fahrzeug"].get("notloesungen", 0)) + 1
	p["fahrzeug"]["zustand"][w["bauteil"]] = ziel
	werkstatt.erase(w)
	_schreibe("werkstattauftrag_abgeschlossen", {"auftrag": w["id"], "fahrzeug": w["fahrzeug"],
		"kosten_eur": eur(w["kosten_cent"]), "dauer_stunden": w["stunden"], "zustand_nachher": ziel,
		"nacharbeit_noetig": notloesung})


# ------------------------------------------------------------------ Immobilien-Engine (AP28)
static func _immobilien_neu() -> Dictionary:
	return {"besitz": {}, "pacht": [], "hof_wert_cent": KernKalkulation.cent(float(KernAusbauDaten.GRUNDSTUECK_QM10 / 10 * HOF_EUR_QM))}


## Grundstuecke im Spiel (wie spiel_ref._grst, AP50).
func _grst() -> Dictionary:
	if not konfig.get("immobilienmarkt", false):
		return GRUNDSTUECKE
	var aus: Dictionary = GRUNDSTUECKE.duplicate()
	for gid in GRUNDSTUECKE_MARKT:
		if spieltag() >= int(GRUNDSTUECKE_MARKT[gid]["ab_spieltag"]) or immobilien["besitz"].has(gid) or gid in immobilien["pacht"]:
			aus[gid] = GRUNDSTUECKE_MARKT[gid]
	return aus


func grundstueck_neuwert_cent(gid: String) -> int:
	var g: Dictionary = _grst()[gid]
	return KernKalkulation.cent(float(int(g["qm"]) * int(g["eur_qm"]) + int(g["gebaeude_eur"])))


func grundstueck_wert_cent(gid: String) -> int:
	var b: Variant = immobilien["besitz"].get(gid)
	return int(b["wert_cent"]) if b != null else grundstueck_neuwert_cent(gid)


func grundbesitz_cent() -> int:
	var s := int(immobilien["hof_wert_cent"])
	for b in immobilien["besitz"].values():
		s += int(b["wert_cent"])
	return s


func abstellplaetze() -> int:
	var n := 0
	for gid in _grst():
		var b: Variant = immobilien["besitz"].get(gid)
		if grundstueck_bebaut(gid):
			continue  # darauf steht ein eigener Standort mit eigenen Plaetzen (AP48)
		if (b != null and not b["verpachtet"]) or gid in immobilien["pacht"]:
			n += int(_grst()[gid]["plaetze"])
	return n


func pacht_monat_cent(gid: String, promille: int) -> int:
	return KernRechnen.teile_gerundet(grundstueck_wert_cent(gid) * promille, 1000 * 12)


func grundstueck_status(gid: String) -> String:
	var b: Variant = immobilien["besitz"].get(gid)
	if b != null:
		return "verpachtet" if b["verpachtet"] else "eigen"
	return "gepachtet" if gid in immobilien["pacht"] else "frei"


func hof_voll_ohne(gid: String) -> bool:
	var grenze: Variant = stellplatz_grenze()
	var weg: int = int(_grst()[gid]["plaetze"]) if grundstueck_status(gid) in ["eigen", "gepachtet"] else 0
	return grenze != null and am_hof() > int(grenze) - weg


func _grundstueck(b: Dictionary) -> Dictionary:
	if not konfig.get("immobilien", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var gid := str(b.get("grundstueck", ""))
	var aktion := str(b.get("aktion", ""))
	if not _grst().has(gid):
		return {"ok": false, "grund": "grundstueck_unbekannt"}
	var status := grundstueck_status(gid)
	if aktion in ["verkaufen", "verpachten"] and grundstueck_bebaut(gid):
		return {"ok": false, "grund": "bebaut"}
	match aktion:
		"kaufen":
			if status != "frei":
				return {"ok": false, "grund": "nicht_frei"}
			var preis := grundstueck_neuwert_cent(gid)
			var kosten := preis + KernRechnen.teile_gerundet(preis * int(IMMO["kauf_nebenkosten_promille"]), 1000)
			if kosten > kasse_cent:
				return {"ok": false, "grund": "liquiditaet"}
			_buche(-kosten)
			immobilien["besitz"][gid] = {"wert_cent": preis, "kaufpreis_cent": kosten, "verpachtet": false}
			var qm := KernAusbauDaten.GRUNDSTUECK_QM10 / 10
			for x in immobilien["besitz"]:
				qm += int(_grst()[x]["qm"])
			_schreibe("grundstueck_zugekauft", {"flaeche_qm": int(_grst()[gid]["qm"]), "kosten_eur": eur(kosten),
				"dauer_tage": 0, "neue_gesamtflaeche_qm": qm})
			return {"ok": true, "kosten_cent": kosten}
		"verkaufen":
			if not status in ["eigen", "verpachtet"]:
				return {"ok": false, "grund": "nicht_eigen"}
			if hof_voll_ohne(gid):
				return {"ok": false, "grund": "abstellflaeche_belegt"}
			var wert := int(immobilien["besitz"][gid]["wert_cent"])
			var erloes := wert - KernRechnen.teile_gerundet(wert * int(IMMO["verkauf_promille"]), 1000)
			_buche(erloes)
			var gewinn := erloes - int(immobilien["besitz"][gid]["kaufpreis_cent"])
			immobilien["besitz"].erase(gid)
			_schreibe("grundstueck_verkauft", {"grundstueck": gid, "erloes_eur": eur(erloes), "gewinn_eur": eur(gewinn)})
			return {"ok": true, "erloes_cent": erloes}
		"pachten":
			if status != "frei":
				return {"ok": false, "grund": "nicht_frei"}
			immobilien["pacht"].append(gid)
			_schreibe("pacht_vereinbart", {"grundstueck": gid, "richtung": "gepachtet",
				"monatlich_eur": eur(pacht_monat_cent(gid, int(IMMO["pacht_promille_jahr"])))})
			return {"ok": true}
		"pacht_beenden":
			if status != "gepachtet":
				return {"ok": false, "grund": "nicht_gepachtet"}
			if hof_voll_ohne(gid):
				return {"ok": false, "grund": "abstellflaeche_belegt"}
			immobilien["pacht"].erase(gid)
			_schreibe("pacht_beendet", {"grundstueck": gid, "richtung": "gepachtet"})
			return {"ok": true}
		"verpachten", "verpachtung_beenden":
			if status != ("eigen" if aktion == "verpachten" else "verpachtet"):
				return {"ok": false, "grund": "nicht_moeglich"}
			if aktion == "verpachten" and hof_voll_ohne(gid):
				return {"ok": false, "grund": "abstellflaeche_belegt"}
			immobilien["besitz"][gid]["verpachtet"] = aktion == "verpachten"
			if aktion == "verpachten":
				_schreibe("pacht_vereinbart", {"grundstueck": gid, "richtung": "verpachtet",
					"monatlich_eur": eur(pacht_monat_cent(gid, int(IMMO["verpachtung_promille_jahr"])))})
			else:
				_schreibe("pacht_beendet", {"grundstueck": gid, "richtung": "verpachtet"})
			return {"ok": true}
	return {"ok": false, "grund": "aktion_unbekannt"}


func _immobilien_tag() -> void:
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	var jahr := int(modell["zeit"]["markttage_je_marktjahr"])
	var verpachtet := false
	for b in immobilien["besitz"].values():
		if b["verpachtet"]:
			verpachtet = true
	if markttag % monat == 0 and (not (immobilien["pacht"] as Array).is_empty() or verpachtet):
		var zahlung := 0
		for g in immobilien["pacht"]:
			zahlung += pacht_monat_cent(g, int(IMMO["pacht_promille_jahr"]))
		var einnahme := 0
		for g in immobilien["besitz"]:
			if immobilien["besitz"][g]["verpachtet"]:
				einnahme += pacht_monat_cent(g, int(IMMO["verpachtung_promille_jahr"]))
		_buche(einnahme - zahlung)
		_schreibe("pacht_abgerechnet", {"zahlung_eur": eur(zahlung), "einnahme_eur": eur(einnahme)})
	if markttag % jahr == 0:
		var nr := markttag / jahr
		var steuer := KernRechnen.teile_gerundet(grundbesitz_cent() * int(IMMO["grundsteuer_promille_jahr"]), 1000)
		_buche(-steuer)
		_schreibe("grundsteuer_gezahlt", {"betrag_eur": eur(steuer), "grundstuecke": (immobilien["besitz"] as Dictionary).size() + 1})
		var lo := int(IMMO["streuung_promille"][0])
		var hi := int(IMMO["streuung_promille"][1])
		var reihe: Array = (immobilien["besitz"] as Dictionary).keys()
		reihe.sort()
		reihe.push_front("hof_dornegg")
		for gid in reihe:
			var aenderung := int(IMMO["wert_promille_jahr"]) + lo + int(KernMarkt.gleichverteilt([seed, "boden", gid, nr]) * (hi - lo + 1))
			var wert := 0
			if gid == "hof_dornegg":
				immobilien["hof_wert_cent"] = KernRechnen.teile_gerundet(int(immobilien["hof_wert_cent"]) * (1000 + aenderung), 1000)
				wert = int(immobilien["hof_wert_cent"])
			else:
				immobilien["besitz"][gid]["wert_cent"] = KernRechnen.teile_gerundet(int(immobilien["besitz"][gid]["wert_cent"]) * (1000 + aenderung), 1000)
				wert = int(immobilien["besitz"][gid]["wert_cent"])
			_schreibe("grundstueck_bewertet", {"grundstueck": gid, "wert_eur": eur(wert), "veraenderung_promille": aenderung})


func immobilien_ansicht() -> Dictionary:
	var aus := {}
	for gid in _grst():
		var g: Dictionary = _grst()[gid]
		var preis := grundstueck_neuwert_cent(gid)
		aus[gid] = {"status": grundstueck_status(gid), "wert_cent": grundstueck_wert_cent(gid),
			"kaufpreis_cent": preis + KernRechnen.teile_gerundet(preis * int(IMMO["kauf_nebenkosten_promille"]), 1000),
			"pacht_cent": pacht_monat_cent(gid, int(IMMO["pacht_promille_jahr"])),
			"verpachtung_cent": pacht_monat_cent(gid, int(IMMO["verpachtung_promille_jahr"])),
			"plaetze": int(g["plaetze"]), "qm": int(g["qm"]), "nutzung": g["nutzung"]}
	return {"grundstuecke": aus, "hof_wert_cent": int(immobilien["hof_wert_cent"]), "grundbesitz_cent": grundbesitz_cent(),
		"abstellplaetze": abstellplaetze(), "beleihung_cent": KernRechnen.teile_gerundet(grundbesitz_cent() * int(IMMO["beleihung_promille"]), 1000)}


# ------------------------------------------------------------------ Bau-Engine (AP26)
static func _ausbau_neu() -> Dictionary:
	return {"fertig": ["start_geerbter_hof"], "baustellen": [], "grundstueck_qm10": KernAusbauDaten.GRUNDSTUECK_QM10}


func ausbau_summe(wirkung: String) -> int:
	var s := 0
	for st in ausbau["fertig"]:
		s += int(KernAusbauDaten.STUFEN[st]["wirkung"][wirkung])
	return s


func freie_flaeche_qm10() -> int:
	var belegt: Array = (ausbau["fertig"] as Array).duplicate()
	for b in ausbau["baustellen"]:
		belegt.append(b["stufe"])
	var gebaeude := 0
	for g in KernAusbauDaten.GEBAEUDE.values():
		if g["ab_stufe"] in belegt:
			gebaeude += int(g["flaeche_qm"])
	var aussen := 0
	for st in belegt:
		aussen += int(KernAusbauDaten.STUFEN[st]["aussen_qm"])
	return int(ausbau["grundstueck_qm10"]) - gebaeude - aussen


func flaechenbedarf_qm10(stufe: String) -> int:
	var d: Dictionary = KernAusbauDaten.STUFEN[stufe]
	var neu := 0
	for g in KernAusbauDaten.GEBAEUDE.values():
		if g["ab_stufe"] == stufe:
			neu += int(g["flaeche_qm"])
	return int(d["aussen_qm"]) + neu - 10 * int(d["wirkung"]["grundstueck_qm"])


func ausbau_status(stufe: String) -> String:
	if stufe in ausbau["fertig"]:
		return "fertig"
	for b in ausbau["baustellen"]:
		if b["stufe"] == stufe:
			return "im_bau"
	var d: Dictionary = KernAusbauDaten.STUFEN[stufe]
	for v in d["voraussetzung"]:
		if not v in ausbau["fertig"]:
			return "voraussetzung"
	if (ausbau["baustellen"] as Array).size() >= BAUSTELLEN_MAX:
		return "baustellen_voll"
	if flaechenbedarf_qm10(stufe) > freie_flaeche_qm10():
		return "kein_platz"
	if KernKalkulation.cent(float(d["kosten_eur"])) > kasse_cent:
		return "liquiditaet"
	return "moeglich"


func _ausbauen(b: Dictionary) -> Dictionary:
	if not konfig.get("ausbau", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var stufe := str(b.get("stufe", ""))
	if not KernAusbauDaten.STUFEN.has(stufe):
		return {"ok": false, "grund": "stufe_unbekannt"}
	var status := ausbau_status(stufe)
	if status == "kein_platz":
		_schreibe("flaeche_erschoepft", {"freie_flaeche_qm": freie_flaeche_qm10() / 10, "gewuenschte_stufe": stufe,
			"alternativen": ["nachbargrundstueck_gekauft"]})
	if status != "moeglich":
		return {"ok": false, "grund": "schon_gebaut" if status in ["fertig", "im_bau"] else status}
	var d: Dictionary = KernAusbauDaten.STUFEN[stufe]
	var kosten := KernKalkulation.cent(float(d["kosten_eur"]))
	_buche(-kosten)
	ausbau["baustellen"].append({"stufe": stufe, "rest_tage": maxi(1, int(d["dauer_tage"])), "kosten_cent": kosten})
	_schreibe("ausbau_geplant", {"stufe": stufe, "kosten_eur": eur(kosten), "dauer_tage": int(d["dauer_tage"]),
		"flaeche_qm": flaechenbedarf_qm10(stufe) / 10, "freie_flaeche_qm": freie_flaeche_qm10() / 10})
	return {"ok": true, "kosten_cent": kosten, "tage": maxi(1, int(d["dauer_tage"]))}


func _ausbau_tag() -> void:
	for b in (ausbau["baustellen"] as Array).duplicate():
		b["rest_tage"] = int(b["rest_tage"]) - 1
		if int(b["rest_tage"]) > 0:
			continue
		ausbau["baustellen"].erase(b)
		var stufe: String = b["stufe"]
		ausbau["fertig"].append(stufe)
		var d: Dictionary = KernAusbauDaten.STUFEN[stufe]
		ausbau["grundstueck_qm10"] = int(ausbau["grundstueck_qm10"]) + 10 * int(d["wirkung"]["grundstueck_qm"])
		if int(d["wirkung"]["grundstueck_qm"]) != 0 and konfig.get("immobilien", false):
			immobilien["hof_wert_cent"] = int(immobilien["hof_wert_cent"]) + KernKalkulation.cent(float(int(d["wirkung"]["grundstueck_qm"]) * HOF_EUR_QM))
			_schreibe("grundstueck_zugekauft", {"flaeche_qm": int(d["wirkung"]["grundstueck_qm"]), "kosten_eur": eur(int(b["kosten_cent"])),
				"dauer_tage": int(d["dauer_tage"]), "neue_gesamtflaeche_qm": int(ausbau["grundstueck_qm10"]) / 10})
		var grund := int(ausbau["grundstueck_qm10"])
		_schreibe("ausbau_abgeschlossen", {"stufe": stufe, "kosten_eur": eur(int(b["kosten_cent"])),
			"dauer_tage": int(d["dauer_tage"]),
			"belegte_flaeche_prozent": KernRechnen.teile_gerundet((grund - freie_flaeche_qm10()) * 100, grund)})
		if int(d["wirkung"]["stellplaetze"]) > 0:
			_schreibe("stellplatz_gebaut", {"anzahl": int(d["wirkung"]["stellplaetze"]),
				"kosten_eur": eur(int(b["kosten_cent"])), "dauer_tage": int(d["dauer_tage"])})
		if int(d["wirkung"]["hebebuehnen"]) > 0:
			_schreibe("hebebuehne_gebaut", {"anzahl": int(d["wirkung"]["hebebuehnen"]),
				"kosten_eur": eur(int(b["kosten_cent"])), "dauer_tage": int(d["dauer_tage"])})


func ausbau_ansicht() -> Dictionary:
	var stufen := {}
	for s in KernAusbauDaten.REIHENFOLGE:
		stufen[s] = ausbau_status(s)
	return {"stufen": stufen, "baustellen": (ausbau["baustellen"] as Array).duplicate(true),
		"freie_flaeche_qm": freie_flaeche_qm10() / 10, "grundstueck_qm": int(ausbau["grundstueck_qm10"]) / 10,
		"stellplaetze": ausbau_summe("stellplaetze"), "hebebuehnen": ausbau_summe("hebebuehnen"),
		"kundenstrom_prozent": ausbau_summe("kundenstrom_prozent")}


# ------------------------------------------------------------------ Zweigbetriebe (AP29)
# ------------------------------------------------------------------ Eigene Autohaeuser und Standort-Ausbau (AP48, wie spiel_ref)
static func _standortbau_neu() -> Dictionary:
	return {"eigen": {}, "stufen": {}, "im_bau": []}


func grundstueck_bebaut(gid: String) -> bool:
	if not konfig.get("standortbau", false):
		return false
	var sid := "eigen_" + gid
	if standortbau["eigen"].has(sid):
		return true
	for b in standortbau["im_bau"]:
		if b["standort"] == sid:
			return true
	return false


func _standort(sid: String) -> Dictionary:
	var d: Dictionary
	if KernAusbauDaten.STANDORTE.has(sid):
		d = KernAusbauDaten.STANDORTE[sid]
	else:
		var e: Dictionary = standortbau["eigen"][sid]
		d = {"stellplaetze": int(e["plaetze"]), "nachfrage_promille": int(e["nachfrage_promille"]),
			"stellplatzkosten_zehntel": int(e["stellplatzkosten_zehntel"]), "schwerpunkt": [], "region": e["region"]}
	var fertig: Array = standortbau["stufen"].get(sid, []) if konfig.get("standortbau", false) else []
	if not fertig.is_empty():
		d = d.duplicate()
		for st in fertig:
			d["stellplaetze"] = int(d["stellplaetze"]) + int(KernAusbauDaten.STANDORTBAU["stufen"][st]["plaetze"])
			d["nachfrage_promille"] = int(d["nachfrage_promille"]) + int(KernAusbauDaten.STANDORTBAU["stufen"][st]["nachfrage_promille"])
	return d


func bauangebot(gid: String, typ: String) -> Dictionary:
	var g: Dictionary = _grst()[gid]
	var t: Dictionary = KernAusbauDaten.STANDORTBAU["bautypen"][typ]
	var fix := KernKalkulation.cent(float(t["kosten_fix_eur"]))
	if g["nutzung"] == "halle" and typ == "autohaus":
		fix -= KernRechnen.teile_gerundet(fix * int(KernAusbauDaten.STANDORTBAU["umbau_halle_rabatt_promille"]), 1000)
	var region: String = GRUNDSTUECK_REGION[gid]
	return {"kosten_cent": fix + KernKalkulation.cent(float(int(g["qm"]) * int(t["kosten_je_qm_eur"]))),
		"dauer_tage": int(t["dauer_tage"]), "plaetze": mini(int(t["plaetze_max"]), int(g["qm"]) / int(t["qm_je_platz"])),
		"region": region, "nachfrage_promille": KernRechnen.teile_gerundet(int(t["nachfrage_promille"])
			* int(KernAusbauDaten.STANDORTBAU["region_nachfrage_promille"][region]), 1000),
		"erlaubt": g["nutzung"] in t["nutzungen"]}


func _standort_bauen(b: Dictionary) -> Dictionary:
	if not konfig.get("standortbau", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var gid := str(b.get("grundstueck", ""))
	var typ := str(b.get("typ", ""))
	if not _grst().has(gid):
		return {"ok": false, "grund": "grundstueck_unbekannt"}
	if not KernAusbauDaten.STANDORTBAU["bautypen"].has(typ):
		return {"ok": false, "grund": "typ_unbekannt"}
	if grundstueck_status(gid) != "eigen":
		return {"ok": false, "grund": "nicht_eigen"}
	if grundstueck_bebaut(gid):
		return {"ok": false, "grund": "bebaut"}
	var a := bauangebot(gid, typ)
	if not a["erlaubt"]:
		return {"ok": false, "grund": "nutzung_passt_nicht"}
	if int(a["kosten_cent"]) > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-int(a["kosten_cent"]))
	var sid := "eigen_" + gid
	standortbau["im_bau"].append({"standort": sid, "grundstueck": gid, "typ": typ, "stufe": "",
		"rest_tage": maxi(1, int(a["dauer_tage"])), "kosten_cent": int(a["kosten_cent"])})
	_schreibe("ausbau_geplant", {"stufe": typ, "kosten_eur": eur(int(a["kosten_cent"])), "dauer_tage": int(a["dauer_tage"]),
		"flaeche_qm": int(_grst()[gid]["qm"]), "freie_flaeche_qm": 0})
	return {"ok": true, "standort": sid, "kosten_cent": int(a["kosten_cent"]), "tage": maxi(1, int(a["dauer_tage"]))}


func standort_stufe_status(sid: String, stufe: String) -> String:
	if stufe in standortbau["stufen"].get(sid, []):
		return "fertig"
	for b in standortbau["im_bau"]:
		if b["standort"] == sid:
			return "baustelle_laeuft"
	var st: Dictionary = KernAusbauDaten.STANDORTBAU["stufen"][stufe]
	for v in st["voraussetzung"]:
		if not v in standortbau["stufen"].get(sid, []):
			return "voraussetzung"
	if KernKalkulation.cent(float(st["kosten_eur"])) > kasse_cent:
		return "liquiditaet"
	return "moeglich"


func _standort_ausbauen(b: Dictionary) -> Dictionary:
	if not konfig.get("standortbau", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var sid := str(b.get("standort", ""))
	var stufe := str(b.get("stufe", ""))
	if not sid in zweig["offen"]:
		return {"ok": false, "grund": "standort_unbekannt"}
	if not KernAusbauDaten.STANDORTBAU["stufen"].has(stufe):
		return {"ok": false, "grund": "stufe_unbekannt"}
	var status := standort_stufe_status(sid, stufe)
	if status != "moeglich":
		return {"ok": false, "grund": "schon_gebaut" if status == "fertig" else status}
	var st: Dictionary = KernAusbauDaten.STANDORTBAU["stufen"][stufe]
	var kosten := KernKalkulation.cent(float(st["kosten_eur"]))
	_buche(-kosten)
	standortbau["im_bau"].append({"standort": sid, "grundstueck": "", "typ": "", "stufe": stufe,
		"rest_tage": maxi(1, int(st["dauer_tage"])), "kosten_cent": kosten})
	_schreibe("ausbau_geplant", {"stufe": stufe, "kosten_eur": eur(kosten), "dauer_tage": int(st["dauer_tage"]),
		"flaeche_qm": 0, "freie_flaeche_qm": 0})
	return {"ok": true, "kosten_cent": kosten, "tage": maxi(1, int(st["dauer_tage"]))}


func _standortbau_tag() -> void:
	for b in (standortbau["im_bau"] as Array).duplicate():
		b["rest_tage"] = int(b["rest_tage"]) - 1
		if int(b["rest_tage"]) > 0:
			continue
		standortbau["im_bau"].erase(b)
		var sid: String = b["standort"]
		if b["stufe"] != "":
			if not standortbau["stufen"].has(sid):
				standortbau["stufen"][sid] = []
			standortbau["stufen"][sid].append(b["stufe"])
			_schreibe("ausbau_abgeschlossen", {"stufe": b["stufe"], "kosten_eur": eur(int(b["kosten_cent"])),
				"dauer_tage": int(KernAusbauDaten.STANDORTBAU["stufen"][b["stufe"]]["dauer_tage"]),
				"sichtbare_veraenderung": sid, "belegte_flaeche_prozent": 0})
			continue
		var a := bauangebot(b["grundstueck"], b["typ"])
		var t: Dictionary = KernAusbauDaten.STANDORTBAU["bautypen"][b["typ"]]
		standortbau["eigen"][sid] = {"grundstueck": b["grundstueck"], "typ": b["typ"], "plaetze": int(a["plaetze"]),
			"nachfrage_promille": int(a["nachfrage_promille"]), "stellplatzkosten_zehntel": int(t["stellplatzkosten_zehntel"]),
			"region": a["region"], "eroeffnet": spieltag()}
		zweig["offen"].append(sid)
		if konfig.get("mitarbeiter", false):
			_hofleitung_einsetzen(sid)
		_schreibe("zweigbetrieb_eroeffnet", {"ort": sid, "region": a["region"], "kosten_eur": eur(int(b["kosten_cent"])),
			"hofleitung": "hofleitung"})


func standortbau_ansicht() -> Dictionary:
	var bauland: Array = []
	for gid in _grst():
		if grundstueck_status(gid) != "eigen" or grundstueck_bebaut(gid):
			continue
		var typen := {}
		for t in KernAusbauDaten.STANDORTBAU["bautypen"]:
			typen[t] = bauangebot(gid, t)
		bauland.append({"grundstueck": gid, "typen": typen})
	var orte: Array = []
	for sid in zweig["offen"]:
		var d := _standort(sid)
		var stufen := {}
		for st in KernAusbauDaten.STANDORTBAU["stufen"]:
			stufen[st] = standort_stufe_status(sid, st)
		orte.append({"standort": sid, "stellplaetze": int(d["stellplaetze"]), "belegt": belegt(sid),
			"nachfrage_promille": int(d["nachfrage_promille"]), "region": d["region"],
			"eigen": standortbau["eigen"].has(sid), "stufen": stufen})
	var bau: Array = []
	for x in standortbau["im_bau"]:
		bau.append({"standort": x["standort"], "typ": x["typ"], "stufe": x["stufe"], "rest_tage": int(x["rest_tage"])})
	return {"bauland": bauland, "standorte": orte, "im_bau": bau}


static func _zweig_neu() -> Dictionary:
	return {"offen": [], "im_bau": []}


## Standkosten je Markttag im Zweigbetrieb: nach dessen Stellplatzkosten im Verhaeltnis zum Hof.
func _standort_satz(p: Dictionary, satz: int) -> int:
	if not p.has("standort"):
		return satz
	return KernRechnen.teile_gerundet(satz * int(_standort(p["standort"])["stellplatzkosten_zehntel"]),
		KernAusbauDaten.HOF_STELLPLATZKOSTEN_ZEHNTEL)


func belegt(standort: String) -> int:
	var n := 0
	for p in bestand:
		if p.get("standort", "") == standort:
			n += 1
	return n


## offen, im_bau, moeglich oder der Grund, warum nicht (voraussetzung, baustelle_laeuft, liquiditaet).
func zweig_status(sid: String) -> String:
	if sid in zweig["offen"]:
		return "offen"
	for b in zweig["im_bau"]:
		if b["standort"] == sid:
			return "im_bau"
	var d: Dictionary = KernAusbauDaten.STANDORTE[sid]
	if konfig.get("rangaufstieg", false) and rang_index() + 1 < int(d["ab_stufe"]):
		return "rang_zu_niedrig"
	for v in d["voraussetzung"]:
		if not v in ausbau["fertig"] and not v in zweig["offen"]:
			return "voraussetzung"
	if not (zweig["im_bau"] as Array).is_empty():
		return "baustelle_laeuft"
	if int(d["kosten_eur"]) * 100 > kasse_cent:
		return "liquiditaet"
	return "moeglich"


func _zweigbetrieb(b: Dictionary) -> Dictionary:
	if not konfig.get("zweigbetriebe", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var sid := str(b.get("standort", ""))
	if not KernAusbauDaten.STANDORTE.has(sid):
		return {"ok": false, "grund": "standort_unbekannt"}
	var status := zweig_status(sid)
	if status != "moeglich":
		return {"ok": false, "grund": "schon_gebaut" if status in ["offen", "im_bau"] else status}
	var d: Dictionary = KernAusbauDaten.STANDORTE[sid]
	var kosten := int(d["kosten_eur"]) * 100
	_buche(-kosten)
	zweig["im_bau"].append({"standort": sid, "rest_tage": maxi(1, int(d["dauer_tage"])), "kosten_cent": kosten})
	_schreibe("ausbau_geplant", {"stufe": sid, "kosten_eur": eur(kosten), "dauer_tage": int(d["dauer_tage"]),
		"flaeche_qm": 0, "freie_flaeche_qm": freie_flaeche_qm10() / 10})
	return {"ok": true, "kosten_cent": kosten, "tage": maxi(1, int(d["dauer_tage"]))}


func _zweig_tag() -> void:
	for b in (zweig["im_bau"] as Array).duplicate():
		b["rest_tage"] = int(b["rest_tage"]) - 1
		if int(b["rest_tage"]) > 0:
			continue
		zweig["im_bau"].erase(b)
		zweig["offen"].append(b["standort"])
		if konfig.get("mitarbeiter", false):
			_hofleitung_einsetzen(b["standort"])
		_schreibe("zweigbetrieb_eroeffnet", {"ort": b["standort"], "region": KernAusbauDaten.STANDORTE[b["standort"]]["region"],
			"kosten_eur": eur(int(b["kosten_cent"])), "hofleitung": "hofleitung"})


func _zweig_monat() -> void:
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	if markttag % monat != 0 or (zweig["offen"] as Array).is_empty():
		return
	var kosten: int = HOFLEITUNG_EUR_MONAT * 100 * (zweig["offen"] as Array).size()
	_buche(-kosten)
	_schreibe("zweigbetrieb_abgerechnet", {"standorte": (zweig["offen"] as Array).size(), "kosten_eur": eur(kosten),
		"fahrzeuge": bestand.size() - am_hof()})


## Ein Auto zwischen Hof und Zweigbetrieb umstellen. selbst: der Spieler ist es in der Welt selbst gefahren.
func _ueberstellen(b: Dictionary) -> Dictionary:
	if not konfig.get("zweigbetriebe", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var ziel := str(b.get("standort", ""))
	if ziel != "hof" and not ziel in zweig["offen"]:
		return {"ok": false, "grund": "standort_unbekannt"}
	var von: String = p.get("standort", "hof")
	if von == ziel:
		return {"ok": false, "grund": "schon_dort"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	if ziel == "hof" and hof_voll():
		return {"ok": false, "grund": "hof_voll"}
	if ziel != "hof" and belegt(ziel) >= int(_standort(ziel)["stellplaetze"]):
		return {"ok": false, "grund": "standort_voll"}
	var kosten := 0 if b.get("selbst", false) or haendlerkennzeichen_gilt() else UEBERFUEHRUNG_EUR * 100
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
	if ziel == "hof":
		p.erase("standort")
	else:
		p["standort"] = ziel
	_schreibe("fahrzeug_ueberstellt", {"fahrzeug": p["id"], "von": von, "nach": ziel, "kosten_eur": eur(kosten)})
	return {"ok": true, "kosten_cent": kosten}


## Fuer das Zweigbetrieb-Fenster: je Standort Status, Plaetze, Belegung, Nachfrage, Kosten. Nur lesen.
func zweig_ansicht() -> Dictionary:
	var aus := {}
	for sid in KernAusbauDaten.STANDORTE:
		var d: Dictionary = KernAusbauDaten.STANDORTE[sid]
		var rest := 0
		for x in zweig["im_bau"]:
			if x["standort"] == sid:
				rest = int(x["rest_tage"])
		aus[sid] = {"status": zweig_status(sid), "stellplaetze": int(d["stellplaetze"]), "belegt": belegt(sid),
			"nachfrage_promille": int(d["nachfrage_promille"]), "schwerpunkt": (d["schwerpunkt"] as Array).duplicate(),
			"stellplatzkosten_zehntel": int(d["stellplatzkosten_zehntel"]), "kosten_cent": int(d["kosten_eur"]) * 100,
			"dauer_tage": int(d["dauer_tage"]), "voraussetzung": (d["voraussetzung"] as Array).duplicate(), "rest_tage": rest}
	return {"standorte": aus, "hofleitung_cent": HOFLEITUNG_EUR_MONAT * 100 * (zweig["offen"] as Array).size(),
		"am_hof": am_hof()}


# ------------------------------------------------------------------ Haendlerrang als Fortschritt (AP35)
## Eigenkapital wie im Abendbericht: Kasse minus Kredit plus Marktwert des Bestands.
func vermoegen_cent() -> int:
	var tagwert := _tag()
	var v := kasse_cent - kreditschuld_cent()
	for p in bestand:
		v += KernKalkulation.cent(float(KernBewertung.marktwert(p["fahrzeug"], tagwert, markt, modell, kanon)["marktwert_eur"]))
	return v


func rang_index() -> int:
	var stufen: Array = modell["fortschritt_referenz"]["stufen"]
	for i in stufen.size():
		if stufen[i]["id"] == konfig["haendlerrang"]:
			return i
	return 0


func rang_frei(freischaltung: String) -> bool:
	if not konfig.get("rangaufstieg", false):
		return true
	var stufen: Array = modell["fortschritt_referenz"]["stufen"]
	var ziel: String = KernAusbauDaten.FORTSCHRITT["freischaltungen"][freischaltung]
	for i in stufen.size():
		if stufen[i]["id"] == ziel:
			return rang_index() >= i
	return false


## Jetziger Rang, naechster Rang und jeder Nachweis mit Ist, Soll und erfuellt. Nur lesen.
func rang_ansicht() -> Dictionary:
	var stufen: Array = modell["fortschritt_referenz"]["stufen"]
	var i := rang_index()
	var aus := {"rang": stufen[i]["id"], "naechster": "", "nachweise": []}
	if i + 1 >= stufen.size():
		return aus
	var jetzt: Dictionary = stufen[i]
	var ziel: Dictionary = stufen[i + 1]
	aus["naechster"] = ziel["id"]
	var fs: Dictionary = KernAusbauDaten.FORTSCHRITT
	var liste: Array = [["eigenkapital_cent", vermoegen_cent(), KernKalkulation.cent(float(jetzt["aufstieg_bei_eigenkapital_eur"]))],
		["verkaeufe", verkauft.size(), int(fs["verkaeufe"][ziel["id"]])], ["ruf", ruf_kaeufer, int(fs["ruf_min"])]]
	if konfig.get("ausbau", false):
		liste.append(["stellplaetze", int(stellplatz_grenze()), int(ziel["stellplaetze"])])
		liste.append(["hebebuehnen", ausbau_summe("hebebuehnen"), int(ziel["hebebuehnen"])])
	if konfig.get("mitarbeiter", false):
		var leute := 0
		for m in personal["stellen"]:
			if m["rolle"] != "hofleitung":
				leute += 1
		liste.append(["personal", leute, (jetzt["mitarbeiter"] as Array).size()])
	if konfig.get("zweigbetriebe", false):
		liste.append(["standorte", 1 + (zweig["offen"] as Array).size(), int(jetzt["standorte"])])
	if konfig.get("markenvertrag", false) and ziel["id"] == "vertragspartner":
		liste.append(["markenvertrag", 1 if str(marke["vertrag"]) != "" else 0, 1])
	var nachweise: Array = []
	for n in liste:
		nachweise.append({"id": n[0], "ist": n[1], "soll": n[2], "erfuellt": int(n[1]) >= int(n[2])})
	aus["nachweise"] = nachweise
	return aus


func _rang_pruefen() -> void:
	var a := rang_ansicht()
	if a["naechster"] == "" or not (a["nachweise"] as Array).all(func(n): return n["erfuellt"]):
		return
	var neu: String = a["naechster"]
	konfig["haendlerrang"] = neu
	var stufe := rang_index() + 1
	var oeffnet: Array = []
	for k in KernAusbauDaten.FORTSCHRITT["freischaltungen"]:
		if KernAusbauDaten.FORTSCHRITT["freischaltungen"][k] == neu:
			oeffnet.append(k)
	for sid in KernAusbauDaten.STANDORTE:
		if int(KernAusbauDaten.STANDORTE[sid]["ab_stufe"]) == stufe:
			oeffnet.append(sid)
	oeffnet.sort()
	_schreibe("haendlerrang_erreicht", {"rang": neu, "nachweise": (a["nachweise"] as Array).map(func(n): return n["id"]),
		"oeffnet": oeffnet, "tag": spieltag()})


# ------------------------------------------------------------------ Rivalen-Autohaeuser (AP38)
static func _rivalen_neu() -> Dictionary:
	return {"aktion_bis": {}, "pause_bis": {}, "weggekauft": {}, "angebote": [], "angeboten": [], "zaehler": 0}


static func _rivale(rid: String) -> Dictionary:
	for r in KernAusbauDaten.RIVALEN["rivalen"]:
		if r["id"] == rid:
			return r
	return {}


static func _rivale_person(r: Dictionary) -> String:
	return r["person"] if str(r["person"]) != "" else r["id"]


func _rivalen_tag() -> void:
	var rv := rivalen
	var montag := ist_ruhetag(spieltag() - 1) and not ist_ruhetag()
	for r in KernAusbauDaten.RIVALEN["rivalen"]:
		var rid: String = r["id"]
		if montag:
			var beste: Variant = null
			for a in _nach_nummer(angebote):
				if not a["fahrzeug"]["segment"] in r["segmente"] or a.get("pruefauftrag", null) != null or a.get("besucht", false) \
						or a.get("betrug", "") in ["fake_inserat_vorkasse", "papiere_gefaelscht"]:
					continue
				if int(a["forderung_cent"]) * 1000 > int(a["marktwert_cent"]) * (1000 - int(r["einkauf_marge_promille"])):
					continue
				if beste == null or int(a["forderung_cent"]) * int(beste["marktwert_cent"]) < int(beste["forderung_cent"]) * int(a["marktwert_cent"]):
					beste = a
			if beste != null:
				angebote.erase(beste)
				rv["weggekauft"][rid] = int(rv["weggekauft"].get(rid, 0)) + 1
				_schreibe("rivale_aufgetreten", {"person": _rivale_person(r), "anlass": "weggekauft", "fahrzeug": beste["id"],
					"wirkung": "angebot_weg"})
		var fenster := int(r["preisaktion_fenster_spieltage"]) * faktor
		var verkauft := 0
		for schluessel in markt.eigene_verkaeufe:
			var seg: String = str(schluessel).split("|")[0]
			if seg in r["segmente"]:
				for t in markt.eigene_verkaeufe[schluessel]:
					if int(t) > markttag - fenster:
						verkauft += 1
		if verkauft >= int(r["preisaktion_ab_verkaeufen"]) and markttag >= int(rv["pause_bis"].get(rid, 0)):
			var ende := markttag + int(r["preisaktion_spieltage"]) * faktor
			rv["aktion_bis"][rid] = ende
			rv["pause_bis"][rid] = ende + int(r["pause_spieltage"]) * faktor
			_schreibe("rivale_aufgetreten", {"person": _rivale_person(r), "anlass": "preisaktion", "fahrzeug": "",
				"wirkung": "nachfrage_minus"})
	rv["angebote"] = (rv["angebote"] as Array).filter(func(x): return int(x["bis_markttag"]) >= markttag)
	var ank: Dictionary = KernAusbauDaten.RIVALEN["ankauf"]
	for p in _nach_nummer(bestand):
		if p["id"] in rv["angeboten"] or p.has("standort") or p.has("lager") or _blockiert(p) != "" \
				or markttag - int(p["eingang_markttag"]) < int(ank["ab_standzeit_markttage"]):
			continue
		var r: Dictionary = {}
		for x in KernAusbauDaten.RIVALEN["rivalen"]:
			if p["fahrzeug"]["segment"] in x["segmente"]:
				r = x
				break
		if r.is_empty():
			continue
		rv["zaehler"] = int(rv["zaehler"]) + 1
		var preis := KernRechnen.teile_gerundet(grosshandel_gebot_cent(p["id"]) * int(ank["aufschlag_auf_grosshandel_promille"]), 1000)
		rv["angebote"].append({"id": "v%d" % int(rv["zaehler"]), "rivale": r["id"], "fahrzeug": p["id"], "preis_cent": preis,
			"bis_markttag": markttag + int(ank["gilt_spieltage"]) * faktor})
		rv["angeboten"].append(p["id"])
		_schreibe("rivalenangebot_erhalten", {"person": _rivale_person(r), "art": "ankauf", "betrag_eur": eur(preis),
			"bedingungen": [p["id"]]})


func rivalen_promille(segment: String) -> int:
	var wert := 1000
	for r in KernAusbauDaten.RIVALEN["rivalen"]:
		if segment in r["segmente"] and markttag < int(rivalen["aktion_bis"].get(r["id"], 0)):
			wert = wert * int(r["preisaktion_promille"]) / 1000
	return wert


func _rivalenangebot(b: Dictionary) -> Dictionary:
	if not konfig.get("rivalen", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var rv := rivalen
	var x: Variant = _suche(rv["angebote"], b.get("angebot"))
	if x == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	rv["angebote"].erase(x)
	var r := _rivale(x["rivale"])
	var p: Variant = _suche(bestand, x["fahrzeug"])
	if not b.get("annehmen", true):
		_schreibe("rivalenangebot_abgelehnt", {"person": _rivale_person(r), "fahrzeug": x["fahrzeug"]})
		return {"ok": true}
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	_buche(int(x["preis_cent"]))
	bestand.erase(p)
	_schreibe("rivalenankauf_angenommen", {"person": _rivale_person(r), "fahrzeug": p["id"], "erloes_eur": eur(int(x["preis_cent"])),
		"verlust_eur": eur(int(p["ek_cent"]) + int(p["reparatur_cent"]) - int(x["preis_cent"]))})
	return {"ok": true, "erloes_cent": int(x["preis_cent"])}


func rivalen_ansicht() -> Dictionary:
	var liste: Array = []
	for r in KernAusbauDaten.RIVALEN["rivalen"]:
		var bis := int(rivalen["aktion_bis"].get(r["id"], 0))
		liste.append({"id": r["id"], "name": r["name"], "person": r["person"], "segmente": (r["segmente"] as Array).duplicate(),
			"aktion_bis_tag": bis / faktor + 1 if markttag < bis else 0, "weggekauft": int(rivalen["weggekauft"].get(r["id"], 0))})
	var angebote_liste: Array = []
	for x in rivalen["angebote"]:
		angebote_liste.append(x.duplicate())
	return {"rivalen": liste, "angebote": angebote_liste}


# ------------------------------------------------------------------ Saison und Marktwellen (AP37)
func lagerplaetze() -> int:
	return int(modell["winterlager"]["plaetze_je_rang"][konfig["haendlerrang"]])


func _einlagern(b: Dictionary) -> Dictionary:
	if not konfig.get("saisonplanung", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	if p.has("lager"):
		return {"ok": false, "grund": "schon_eingelagert"}
	if p.has("standort"):
		return {"ok": false, "grund": "nicht_am_hof"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var belegt := 0
	for q in bestand:
		if q.has("lager"):
			belegt += 1
	if belegt >= lagerplaetze():
		return {"ok": false, "grund": "lager_voll"}
	var kosten := KernKalkulation.cent(float(modell["winterlager"]["ein_und_auslagern_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
	p["inserat_cent"] = null
	p["lager"] = {"seit_spieltag": spieltag(), "kosten_cent": 0}
	_schreibe("fahrzeug_eingelagert", {"fahrzeug": p["id"], "einkaufspreis_eur": eur(int(p["ek_cent"])),
		"geplante_spieltage": int(modell["winterlager"]["mindestdauer_spieltage"])})
	if konfig.get("nebenquest_ereignisse", false):
		_schreibe("fahrzeug_umgestellt", {"fahrzeug": p["id"], "von_ort": "hof", "nach_ort": "winterlager"})
	return {"ok": true, "kosten_cent": kosten}


func _auslagern(b: Dictionary) -> Dictionary:
	if not konfig.get("saisonplanung", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null or not p.has("lager"):
		return {"ok": false, "grund": "nicht_eingelagert"}
	if spieltag() - int(p["lager"]["seit_spieltag"]) < int(modell["winterlager"]["mindestdauer_spieltage"]):
		return {"ok": false, "grund": "mindestdauer"}
	if hof_voll():
		return {"ok": false, "grund": "hof_voll"}
	var lager: Dictionary = p["lager"]
	p.erase("lager")
	_schreibe("fahrzeug_ausgelagert", {"fahrzeug": p["id"], "spieltage_im_lager": spieltag() - int(lager["seit_spieltag"]),
		"lagerkosten_eur": eur(int(lager["kosten_cent"]))})
	if konfig.get("nebenquest_ereignisse", false):
		_schreibe("fahrzeug_umgestellt", {"fahrzeug": p["id"], "von_ort": "winterlager", "nach_ort": "hof"})
	return {"ok": true}


func _lager_tag() -> void:
	var cfg: Dictionary = modell["winterlager"]
	var summe := 0
	var anzahl := 0
	for p in _nach_nummer(bestand):
		if not p.has("lager"):
			continue
		var satz := KernKalkulation.cent(float(cfg["lagerplatz_eur_je_spieltag"])) + KernRechnen.teile_gerundet(
			int(p["ek_cent"]) * int(round(float(cfg["zins_jahr_auf_einkaufspreis"]) * 1000)),
			1000 * int(modell["zeit"]["spieltage_je_jahr"]))
		_buche(-satz)
		p["standkosten_cent"] = int(p["standkosten_cent"]) + satz
		p["lager"]["kosten_cent"] = int(p["lager"]["kosten_cent"]) + satz
		summe += satz
		anzahl += 1
	if anzahl != 0:
		_schreibe("lagerkosten_verbucht", {"fahrzeuge": anzahl, "betrag_eur": eur(summe)})


static func _ursache_vor(a: Dictionary, b: Dictionary) -> bool:
	return a["id"] < b["id"] or (a["id"] == b["id"] and int(a["start"]) < int(b["start"]))


func _marktwellen_tag() -> void:
	var heute: Array = markt.aktive_ursachen(markttag)
	var gestern: Array = markt.aktive_ursachen(markttag - faktor)
	var neu: Array = heute.filter(func(u): return not gestern.any(func(v): return v["id"] == u["id"] and v["start"] == u["start"]))
	var weg: Array = gestern.filter(func(u): return not heute.any(func(v): return v["id"] == u["id"] and v["start"] == u["start"]))
	neu.sort_custom(_ursache_vor)
	weg.sort_custom(_ursache_vor)
	for u in neu:
		var betrifft: Array = u["wirkung"].keys()
		betrifft.sort()
		_schreibe("marktlage_geaendert", {"ursache": u["id"], "beginn": true, "betrifft": betrifft, "bis_tag": int(u["ende"]) / faktor + 1})
	for u in weg:
		_schreibe("marktlage_geaendert", {"ursache": u["id"], "beginn": false, "betrifft": [], "bis_tag": 0})


func marktkalender() -> Dictionary:
	var monat := int(_tag()["monat"])
	var monate: Array = []
	for i in 12:
		monate.append((monat - 1 + i) % 12 + 1)
	var segmente := {}
	var ids: Array = kanon["segmente"].keys()
	ids.sort()
	for seg in ids:
		var saison: Array = []
		for m in monate:
			saison.append(floori(KernBewertung.saisonfaktor(seg, m, modell) * 1000 + 0.5))
		segmente[seg] = {"saison_promille": saison, "index_promille": floori(float(markt.index(seg, markttag)["wert"]) * 1000 + 0.5)}
	var ursachen: Array = []
	for u in markt.aktive_ursachen(markttag):
		var betrifft: Array = u["wirkung"].keys()
		betrifft.sort()
		ursachen.append({"id": u["id"], "betrifft": betrifft, "bis_tag": int(u["ende"]) / faktor + 1})
	var lager: Array = []
	for p in _nach_nummer(bestand):
		if p.has("lager"):
			lager.append({"id": p["id"], "seit_tag": int(p["lager"]["seit_spieltag"])})
	return {"monate": monate, "segmente": segmente, "ursachen": ursachen, "lager": lager, "lagerplaetze": lagerplaetze()}


# ------------------------------------------------------------------ Markenvertrag (AP36)
static func _marke_neu() -> Dictionary:
	return {"vertrag": "", "seit": 0, "kontingent": [], "zaehler": 0, "verkauft_je_marke": {}, "quartal_verkauft": 0,
		"quartal_umsatz_cent": 0, "abmahnungen": 0, "bonus_cent": 0}


func markenvertrag_status(m: String) -> String:
	var mv := marke
	if str(mv["vertrag"]) != "":
		return "vertrag" if mv["vertrag"] == m else "schon_vertrag"
	if not rang_frei("markenvertrag"):
		return "rang_zu_niedrig"
	if int(mv["verkauft_je_marke"].get(m, 0)) < int(MARKENVERTRAG["markenverkaeufe_min"]):
		return "zu_wenig_markenverkaeufe"
	if int(MARKENVERTRAG["einstieg_eur"]) * 100 > kasse_cent:
		return "liquiditaet"
	return "moeglich"


func _markenvertrag(b: Dictionary) -> Dictionary:
	if not konfig.get("markenvertrag", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var m := str(b.get("marke", ""))
	if not kanon["marken"].has(m):
		return {"ok": false, "grund": "marke_unbekannt"}
	if b.get("kuendigen", false):
		if marke["vertrag"] != m:
			return {"ok": false, "grund": "kein_vertrag"}
		_marke_beenden("inhaber")
		return {"ok": true}
	var status := markenvertrag_status(m)
	if status != "moeglich":
		return {"ok": false, "grund": status}
	var kosten := int(MARKENVERTRAG["einstieg_eur"]) * 100
	_buche(-kosten)
	marke["vertrag"] = m
	marke["seit"] = markttag
	marke["quartal_verkauft"] = 0
	marke["quartal_umsatz_cent"] = 0
	marke["abmahnungen"] = 0
	_schreibe("markenvertrag_geschlossen", {"marke": m, "kosten_eur": eur(kosten), "quartalsziel": int(MARKENVERTRAG["quartalsziel"])})
	_kontingent_zuteilen()
	return {"ok": true, "kosten_cent": kosten}


func _marke_beenden(grund: String) -> void:
	_schreibe("markenvertrag_beendet", {"marke": marke["vertrag"], "grund": grund})
	marke["vertrag"] = ""
	marke["kontingent"] = []
	marke["quartal_verkauft"] = 0
	marke["quartal_umsatz_cent"] = 0
	marke["abmahnungen"] = 0


func _kontingent_zuteilen() -> void:
	var mv := marke
	var tag := _tag()
	var segmente: Array = kanon["marken"][mv["vertrag"]]["segmente"]
	mv["kontingent"] = []
	for i in int(MARKENVERTRAG["kontingent_je_marktmonat"]):
		mv["zaehler"] = int(mv["zaehler"]) + 1
		var nid := "n%d" % int(mv["zaehler"])
		var nr := int(MARKENVERTRAG["nummer"]) + int(mv["zaehler"])
		var seg: String = segmente[int(KernZufall.zufall(seed, "neuwagen", nid, markttag, 0) * segmente.size())]
		var f: Dictionary = KernHandel.erzeuge_angebot(seed + "|neuwagen", nr, tag, konfig["region"], modell, kanon, seg)
		f["marke"] = mv["vertrag"]
		f["alter_jahre"] = 0.1
		f["km"] = 20
		f["vorbesitzer"] = 0
		f["hu_gueltig"] = true
		f["scheckheft"] = true
		var zustand := {}
		for bt in KernBewertung.STANDARDZUSTAND:
			zustand[bt] = 1
		f["zustand"] = zustand
		f["unfall"] = "keine"
		f["unfall_reparaturkosten_eur"] = 0.0
		f["historienluecken"] = 0
		f["tacho_manipuliert"] = false
		f["km_echt"] = null
		f["wasserschaden"] = false
		f["einkaufsquelle"] = "haendlerkollege"
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		var preis := KernRechnen.teile_gerundet(KernKalkulation.cent(mw) * (1000 - int(MARKENVERTRAG["haendlerrabatt_promille"])), 1000)
		mv["kontingent"].append({"id": nid, "fahrzeug": f, "preis_cent": preis, "marktwert_cent": KernKalkulation.cent(mw)})
	var preise: Array = []
	for x in mv["kontingent"]:
		preise.append(eur(int(x["preis_cent"])))
	_schreibe("neuwagen_zugeteilt", {"marke": mv["vertrag"], "anzahl": (mv["kontingent"] as Array).size(), "preise_eur": preise})


func _neuwagen_kaufen(b: Dictionary) -> Dictionary:
	if not konfig.get("markenvertrag", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var x: Variant = _suche(marke["kontingent"], b.get("auto"))
	if x == null:
		return {"ok": false, "grund": "auto_unbekannt"}
	if int(x["preis_cent"]) > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if hof_voll():
		return {"ok": false, "grund": "hof_voll"}
	_buche(-int(x["preis_cent"]))
	marke["kontingent"].erase(x)
	_wochenbuch["einkaeufe"] += 1
	zaehler["fahrzeug"] += 1
	var fid := "f%d" % zaehler["fahrzeug"]
	var f: Dictionary = x["fahrzeug"].duplicate(true)
	f["einkaufspreis_eur"] = int(x["preis_cent"]) / 100.0
	f["kanaele"] = konfig["kanaele"].duplicate()
	f["fotos"] = int(konfig["fotos"])
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	_ohne_inserat(f)
	bestand.append({"id": fid, "fahrzeug": f, "ek_cent": int(x["preis_cent"]), "reparatur_cent": 0, "standkosten_cent": 0,
		"eingang_markttag": markttag, "inserat_cent": null, "angebot": x["id"], "_woche": 0, "neuwagen": true})
	markt.melde_kauf(f["segment"], markttag)
	_schreibe("neuwagen_uebernommen", {"fahrzeug": fid, "marke": f["marke"], "preis_eur": eur(int(x["preis_cent"]))})
	return {"ok": true, "fahrzeug": fid}


func _marke_verkauf(p: Dictionary, vk: int) -> void:
	var mv := marke
	var m: String = p["fahrzeug"]["marke"]
	mv["verkauft_je_marke"][m] = int(mv["verkauft_je_marke"].get(m, 0)) + 1
	if str(mv["vertrag"]) != "" and p.get("neuwagen", false) and m == mv["vertrag"]:
		mv["quartal_verkauft"] = int(mv["quartal_verkauft"]) + 1
		mv["quartal_umsatz_cent"] = int(mv["quartal_umsatz_cent"]) + vk


func _marke_tag() -> void:
	var mv := marke
	if str(mv["vertrag"]) == "":
		return
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	if markttag % monat != 0 or markttag == int(mv["seit"]):
		return
	var gebuehr := int(MARKENVERTRAG["ci_gebuehr_eur_monat"]) * 100
	_buche(-gebuehr)
	_schreibe("markengebuehr_gezahlt", {"marke": mv["vertrag"], "betrag_eur": eur(gebuehr)})
	if markttag % (monat * int(MARKENVERTRAG["quartal_marktmonate"])) == 0:
		if int(mv["quartal_verkauft"]) >= int(MARKENVERTRAG["quartalsziel"]):
			var bonus := KernRechnen.teile_gerundet(int(mv["quartal_umsatz_cent"]) * int(MARKENVERTRAG["bonus_promille"]), 1000)
			_buche(bonus)
			mv["bonus_cent"] = int(mv["bonus_cent"]) + bonus
			mv["abmahnungen"] = 0
			_schreibe("markenbonus_abgerechnet", {"marke": mv["vertrag"], "verkauft": int(mv["quartal_verkauft"]),
				"ziel": int(MARKENVERTRAG["quartalsziel"]), "bonus_eur": eur(bonus)})
		else:
			mv["abmahnungen"] = int(mv["abmahnungen"]) + 1
			_schreibe("markenziel_verfehlt", {"marke": mv["vertrag"], "verkauft": int(mv["quartal_verkauft"]),
				"ziel": int(MARKENVERTRAG["quartalsziel"]), "abmahnungen": int(mv["abmahnungen"])})
		mv["quartal_verkauft"] = 0
		mv["quartal_umsatz_cent"] = 0
		if int(mv["abmahnungen"]) >= int(MARKENVERTRAG["abmahnungen_bis_ende"]):
			_marke_beenden("ziel_verfehlt")
			return
	_kontingent_zuteilen()


func marke_ansicht() -> Dictionary:
	var mv := marke
	var marken := {}
	var ids: Array = kanon["marken"].keys()
	ids.sort()
	for m in ids:
		marken[m] = {"status": markenvertrag_status(m), "verkauft": int(mv["verkauft_je_marke"].get(m, 0))}
	var kontingent: Array = []
	for x in mv["kontingent"]:
		kontingent.append({"id": x["id"], "segment": x["fahrzeug"]["segment"], "marke": x["fahrzeug"]["marke"],
			"alter_jahre": x["fahrzeug"]["alter_jahre"], "km": int(x["fahrzeug"]["km"]), "preis_cent": int(x["preis_cent"]),
			"marktwert_cent": int(x["marktwert_cent"])})
	return {"vertrag": mv["vertrag"], "marken": marken, "quartal_verkauft": int(mv["quartal_verkauft"]),
		"quartalsziel": int(MARKENVERTRAG["quartalsziel"]), "abmahnungen": int(mv["abmahnungen"]), "bonus_cent": int(mv["bonus_cent"]),
		"kontingent": kontingent}


# ------------------------------------------------------------------ Kundenwerkstatt (AP34)
static func _kundenwerkstatt_neu() -> Dictionary:
	return {"anfragen": [], "laufend": [], "zaehler": 0, "erloes_cent": 0, "erledigt": 0, "verspaetet": 0}


func _kundenanfragen_tag() -> void:
	var kw := kundenwerkstatt
	kw["anfragen"] = []
	if ist_ruhetag():
		return
	var buehnen: int = ausbau_summe("hebebuehnen") if konfig.get("ausbau", false) else 1
	var anzahl := int(KernZufall.zufall(seed, "kundenanfrage", "anzahl", markttag, 0) * (1 + 2 * buehnen))
	var db := int(modell["servicegeschaeft"]["deckungsbeitrag_je_hebebuehne_je_markttag_eur"])
	var lo := int(KUNDENWERKSTATT["streuung_prozent"][0])
	var hi := int(KUNDENWERKSTATT["streuung_prozent"][1])
	for i in anzahl:
		kw["zaehler"] = int(kw["zaehler"]) + 1
		var cid := "c%d" % int(kw["zaehler"])
		var wahl := int(KernZufall.zufall(seed, "kundenanfrage", cid, markttag, 1) * KUNDENARBEITEN.size())
		var arbeit: String = KUNDENARBEITEN[wahl]
		var tage := int(KUNDENARBEIT_TAGE[arbeit])
		var prozent := lo + int(KernZufall.zufall(seed, "kundenanfrage", cid, markttag, 2) * (hi - lo + 1))
		var erloes := KernRechnen.teile_gerundet(db * tage * 100 * prozent, 100)
		kw["anfragen"].append({"id": cid, "arbeit": arbeit, "markttage": tage, "erloes_cent": erloes,
			"frist_markttage": tage + int(KUNDENWERKSTATT["puffer_markttage"])})
		_schreibe("kundenauftrag_angefragt", {"auftrag": cid, "arbeit": arbeit, "markttage": tage, "erloes_eur": eur(erloes)})


func _kundenauftrag(b: Dictionary) -> Dictionary:
	if not konfig.get("kundenwerkstatt", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var kw := kundenwerkstatt
	var x: Variant = _suche(kw["anfragen"], b.get("auftrag"))
	if x == null:
		return {"ok": false, "grund": "auftrag_unbekannt"}
	kw["anfragen"].erase(x)
	if not b.get("annehmen", true):
		_schreibe("kundenauftrag_abgelehnt", {"auftrag": x["id"], "arbeit": x["arbeit"]})
		return {"ok": true}
	var w := {"id": x["id"], "arbeit": x["arbeit"], "rest_markttage": int(x["markttage"]), "erloes_cent": int(x["erloes_cent"]),
		"frist_markttag": markttag + int(x["frist_markttage"])}
	kw["laufend"].append(w)
	_schreibe("kundenauftrag_angenommen", {"auftrag": x["id"], "arbeit": x["arbeit"], "frist_tag": int(w["frist_markttag"]) / faktor + 1})
	return {"ok": true, "frist_markttag": w["frist_markttag"]}


func _kundenauftrag_fertig(w: Dictionary) -> void:
	var kw := kundenwerkstatt
	var m: Variant = _mitarbeiter(w.get("mitarbeiter"))
	var leute := stellen("werkstattmeister")
	var meister: Variant = leute[0] if not leute.is_empty() else null
	var ergebnis := "erledigt"
	if m != null and not w.get("nachgearbeitet", false) and _fehler("nacharbeit_noetig", m, w["id"]):
		m["nacharbeit"] = int(m["nacharbeit"]) + 1
		var kosten := _spanne("nacharbeit_noetig", "kosten_eur", w["id"]) * 100
		_buche(-kosten)
		if meister != null:
			w["rest_markttage"] = _spanne("nacharbeit_noetig", "zusatztage", w["id"])
			w["nachgearbeitet"] = true
			_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "kundenauftrag", "folge": "nacharbeit",
				"kosten_eur": eur(kosten)})
			_vorgang(meister, "qualitaetsfreigabe", w["id"], w["arbeit"], "zurueckgewiesen")
			_vorgang(m, "kundenauftrag", w["id"], w["arbeit"], "nacharbeit")
			return
		_ruf_aendern(-1, "kundenauftrag_reklamiert", "mitarbeiter_fehler")
		_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "kundenauftrag", "folge": "kunde_kommt_zurueck",
			"kosten_eur": eur(kosten)})
		ergebnis = "mangelhaft"
	var erloes := int(w["erloes_cent"])
	var puenktlich := markttag <= int(w["frist_markttag"])
	if not puenktlich:
		erloes = KernRechnen.teile_gerundet(erloes * int(KUNDENWERKSTATT["verspaetung_promille"]), 1000)
		kw["verspaetet"] = int(kw["verspaetet"]) + 1
		_ruf_aendern(-1, "kundenauftrag_verspaetet", "kundenauftrag_abgeschlossen")
	_buche(erloes)
	kw["erloes_cent"] = int(kw["erloes_cent"]) + erloes
	kw["erledigt"] = int(kw["erledigt"]) + 1
	kw["laufend"].erase(w)
	_schreibe("kundenauftrag_abgeschlossen", {"auftrag": w["id"], "arbeit": w["arbeit"], "erloes_eur": eur(erloes),
		"puenktlich": puenktlich})
	if m != null:
		if meister != null and ergebnis == "erledigt":
			_vorgang(meister, "qualitaetsfreigabe", w["id"], w["arbeit"], "freigegeben")
		_vorgang(m, "kundenauftrag", w["id"], w["arbeit"], ergebnis)


func kundenwerkstatt_ansicht() -> Dictionary:
	var kw := kundenwerkstatt
	var anfragen: Array = []
	for x in kw["anfragen"]:
		anfragen.append(x.duplicate())
	var laufend: Array = []
	for w in kw["laufend"]:
		laufend.append({"id": w["id"], "arbeit": w["arbeit"], "rest_markttage": int(w["rest_markttage"]),
			"erloes_cent": int(w["erloes_cent"]), "frist_markttag": int(w["frist_markttag"]),
			"mitarbeiter": w.get("mitarbeiter", "inhaber")})
	return {"anfragen": anfragen, "laufend": laufend, "erloes_cent": int(kw["erloes_cent"]), "erledigt": int(kw["erledigt"]),
		"verspaetet": int(kw["verspaetet"])}


# ------------------------------------------------------------------ Einkaeufer und Paketkauf (AP33)
static func _einkauf_neu() -> Dictionary:
	return {"auftrag": null, "pakete": [], "zaehler": 0}


func _einkaufsauftrag(b: Dictionary) -> Dictionary:
	if not konfig.get("einkauf", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	if b.get("aus", false):
		einkauf["auftrag"] = null
		_schreibe("einkaufsauftrag_erteilt", {"segmente": [], "max_preis_eur": 0, "max_km": 0, "reserve_eur": 0})
		return {"ok": true}
	var segmente: Array = (b.get("segmente", []) as Array).duplicate()
	for sg in segmente:
		if not kanon["segmente"].has(sg):
			return {"ok": false, "grund": "segment_unbekannt"}
	var max_preis := int(b.get("max_preis_eur", 0))
	var max_km := int(b.get("max_km", 0))
	var reserve := int(b.get("reserve_eur", EINKAUF["reserve_eur"]))
	if max_preis <= 0 or max_km <= 0 or reserve < 0:
		return {"ok": false, "grund": "vorgabe_ungueltig"}
	einkauf["auftrag"] = {"segmente": segmente, "max_preis_eur": max_preis, "max_km": max_km, "reserve_eur": reserve}
	_schreibe("einkaufsauftrag_erteilt", {"segmente": segmente, "max_preis_eur": max_preis, "max_km": max_km,
		"reserve_eur": reserve})
	return {"ok": true}


func _einkaeufer_tag() -> void:
	var auftrag: Variant = einkauf["auftrag"]
	var leute := stellen("einkaeufer")
	if auftrag == null or leute.is_empty() or ist_ruhetag():
		return
	var m: Dictionary = leute[0]
	if in_einarbeitung(m) and spieltag() % 2 == 1:
		return
	var tag := _tag()
	var gekauft := 0
	for a in _nach_nummer(angebote):
		if gekauft >= 1 + stufe(m) / 2:
			break
		var f: Dictionary = a["fahrzeug"]
		if (not (auftrag["segmente"] as Array).is_empty() and not f["segment"] in auftrag["segmente"]) \
				or int(f["km"]) > int(auftrag["max_km"]) or int(a["forderung_cent"]) > int(auftrag["max_preis_eur"]) * 100 \
				or a.get("pruefauftrag", null) != null:
			continue
		if hof_voll() or kasse_cent - int(a["forderung_cent"]) < int(auftrag["reserve_eur"]) * 100:
			break
		if not a["geprueft"]:
			_pruefen({"angebot": a["id"]})
		var schwer := false
		for bt in a.get("geprueft_bauteile", []):
			if int(a["fahrzeug"]["zustand"].get(bt, 2)) >= 4:
				schwer = true
		if schwer:
			continue
		var grenze: float = KernKalkulation.max_einkaufspreis(f, tag, markt, standardmarkt, modell, kanon,
			{"aufbereitung": "keine"})["max_einkaufspreis_eur"]
		if int(a["forderung_cent"]) > KernKalkulation.cent(grenze):
			continue
		var r := _kaufen({"angebot": a["id"], "preis_cent": int(a["forderung_cent"])})
		if not r.get("ok", false) or not r.get("gekauft", true):
			continue
		gekauft += 1
		var p: Dictionary = bestand[-1]
		var ergebnis := "gekauft"
		if _fehler("zu_teuer_eingekauft", m, p["id"]):
			var mehr := _spanne("zu_teuer_eingekauft", "kosten_eur", p["id"]) * 100
			_buche(-mehr)
			p["ek_cent"] = int(p["ek_cent"]) + mehr
			m["nacharbeit"] = int(m["nacharbeit"]) + 1
			ergebnis = "zu_teuer"
			_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "ankauf", "folge": "zu_teuer",
				"kosten_eur": eur(mehr)})
		_vorgang(m, "ankauf", p["id"], f["segment"], ergebnis)


func _pakete_tag() -> void:
	einkauf["pakete"] = (einkauf["pakete"] as Array).filter(func(x): return int(x["bis_markttag"]) > markttag)
	if not ist_ruhetag(spieltag() - 1) or ist_ruhetag():
		return
	einkauf["zaehler"] = int(einkauf["zaehler"]) + 1
	var pid := "p%d" % int(einkauf["zaehler"])
	var tag := _tag()
	var anzahl := int(EINKAUF["paket_min"]) + int(KernZufall.zufall(seed, "paket", pid, markttag, 0)
		* (int(EINKAUF["paket_max"]) - int(EINKAUF["paket_min"]) + 1))
	var autos: Array = []
	var summe := 0
	for i in anzahl:
		var nr := int(EINKAUF["paket_nummer"]) + int(einkauf["zaehler"]) * 10 + i
		var f: Dictionary = KernHandel.erzeuge_angebot(seed + "|paket", nr, tag, konfig["region"], modell, kanon, "",
			_segmentgewichte())
		var alter := 2.0 + int(KernZufall.zufall(seed, "paket_alter", pid, markttag, i) * 200) / 100.0
		f["einkaufsquelle"] = "leasingrueckgabe"
		f["alter_jahre"] = alter
		f["vorbesitzer"] = 1
		f["scheckheft"] = true
		f["hu_gueltig"] = true
		f["km"] = int(float(modell["kilometer"]["normlaufleistung_je_jahr"]) * alter)
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		var forderung := KernKalkulation.cent(_forderung(f, mw, nr, tag))
		summe += forderung
		autos.append({"fahrzeug": f, "forderung_cent": forderung, "marktwert_cent": KernKalkulation.cent(mw)})
	var preis := KernRechnen.teile_gerundet(summe * (1000 - int(EINKAUF["paket_rabatt_promille"])), 1000)
	einkauf["pakete"].append({"id": pid, "autos": autos, "preis_cent": preis, "summe_cent": summe,
		"bis_markttag": markttag + 7 * faktor})
	_schreibe("paket_angeboten", {"paket": pid, "fahrzeuge": anzahl, "preis_eur": eur(preis), "quelle": "leasingrueckgabe"})


func _paket_kaufen(b: Dictionary) -> Dictionary:
	if not konfig.get("einkauf", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var x: Variant = _suche(einkauf["pakete"], b.get("paket"))
	if x == null:
		return {"ok": false, "grund": "paket_unbekannt"}
	if not rang_frei("leasingpakete"):
		return {"ok": false, "grund": "rang_zu_niedrig"}
	if int(x["preis_cent"]) > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	var grenze: Variant = stellplatz_grenze()
	if grenze != null and am_hof() + (x["autos"] as Array).size() > int(grenze):
		return {"ok": false, "grund": "hof_voll"}
	_buche(-int(x["preis_cent"]))
	einkauf["pakete"].erase(x)
	var rest := int(x["preis_cent"])
	var ids: Array = []
	var n: int = (x["autos"] as Array).size()
	for i in n:
		var auto: Dictionary = x["autos"][i]
		var anteil := rest if i == n - 1 else KernRechnen.teile_gerundet(int(x["preis_cent"]) * int(auto["forderung_cent"]),
			int(x["summe_cent"]))
		rest -= anteil
		_wochenbuch["einkaeufe"] += 1
		zaehler["fahrzeug"] += 1
		var fid := "f%d" % zaehler["fahrzeug"]
		var f: Dictionary = auto["fahrzeug"].duplicate(true)
		f["einkaufspreis_eur"] = anteil / 100.0
		f["kanaele"] = konfig["kanaele"].duplicate()
		f["fotos"] = int(konfig["fotos"])
		f["historie_offengelegt"] = true
		f["beschreibung_vollstaendig"] = true
		_ohne_inserat(f)
		bestand.append({"id": fid, "fahrzeug": f, "ek_cent": anteil, "reparatur_cent": 0, "standkosten_cent": 0,
			"eingang_markttag": markttag, "inserat_cent": null, "angebot": x["id"], "_woche": 0})
		markt.melde_kauf(f["segment"], markttag)
		ids.append(fid)
	_schreibe("paket_gekauft", {"paket": x["id"], "fahrzeuge": ids, "preis_eur": eur(int(x["preis_cent"]))})
	return {"ok": true, "fahrzeuge": ids}


func einkauf_ansicht() -> Dictionary:
	var pakete: Array = []
	for x in einkauf["pakete"]:
		var mw := 0
		var autos: Array = []
		for a in x["autos"]:
			mw += int(a["marktwert_cent"])
			autos.append({"segment": a["fahrzeug"]["segment"], "marke": a["fahrzeug"]["marke"],
				"alter_jahre": a["fahrzeug"]["alter_jahre"], "km": int(a["fahrzeug"]["km"]), "forderung_cent": int(a["forderung_cent"])})
		pakete.append({"id": x["id"], "preis_cent": int(x["preis_cent"]), "summe_cent": int(x["summe_cent"]), "marktwert_cent": mw,
			"bis_markttag": int(x["bis_markttag"]), "autos": autos})
	return {"auftrag": einkauf["auftrag"], "pakete": pakete, "einkaeufer": stellen("einkaeufer").size()}


# ------------------------------------------------------------------ Inserate und Werbung (AP32)
func _ohne_inserat(f: Dictionary) -> void:
	if konfig.get("inserate", false):
		f["kanaele"] = ["hof"]
		f["fotos"] = 0
		f["beschreibung_vollstaendig"] = false


func _inserat_gestalten(b: Dictionary) -> Dictionary:
	if not konfig.get("inserate", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var kanaele: Array = (b.get("kanaele", ["hof"]) as Array).duplicate()
	var einzeln := {}
	for k in kanaele:
		einzeln[k] = true
	if not "hof" in kanaele or kanaele.any(func(k): return not k in INSERAT_KANAELE) or einzeln.size() != kanaele.size():
		return {"ok": false, "grund": "kanaele_ungueltig"}
	var fotos := str(b.get("fotos", "keine"))
	if not FOTOS.has(fotos):
		return {"ok": false, "grund": "fotos_unbekannt"}
	if fotos == "profi" and konfig.get("ausbau", false) and not "fotoplatz" in ausbau["fertig"]:
		return {"ok": false, "grund": "kein_fotoplatz"}
	var f: Dictionary = p["fahrzeug"]
	var vorher := fotostufe(p)
	var geordnet: Array = INSERAT_KANAELE.filter(func(k): return k in kanaele)
	f["kanaele"] = geordnet
	f["fotos"] = int(FOTOS[fotos]["anzahl"])
	f["beschreibung_vollstaendig"] = bool(b.get("beschreibung", false))
	if vorher != fotos:
		_schreibe("fotos_erstellt", {"fahrzeug": p["id"], "anzahl": int(FOTOS[fotos]["anzahl"]), "qualitaet": fotos})
	p["fotos"] = fotos
	_schreibe("inserat_gestaltet", {"fahrzeug": p["id"], "kanaele": geordnet, "fotos": fotos,
		"beschreibung": f["beschreibung_vollstaendig"]})
	return {"ok": true, "sichtbarkeit_promille": sichtbarkeit_promille(p)}


## Gesetzte Fotostufe, sonst aus der Zahl der Fotos (geerbte und alte Autos).
static func fotostufe(p: Dictionary) -> String:
	var anzahl := int(p["fahrzeug"]["fotos"])
	return p.get("fotos", "keine" if anzahl == 0 else ("handy" if anzahl < 10 else "sorgfaeltig"))


func sichtbarkeit_promille(p: Dictionary) -> int:
	var sicht: Dictionary = modell["verkaufswahrscheinlichkeit"]["sichtbarkeit"]
	var f: Dictionary = p["fahrzeug"]
	var summe := 0.0
	for k in f["kanaele"]:
		summe += float(sicht["kanal"].get(k, 0.0))
	var wert := minf(float(sicht["summe_deckel"]), summe)
	if int(f["fotos"]) >= int(sicht["fotos_gut_ab_anzahl"]):
		wert *= float(sicht["faktor_fotos_gut"])
	elif int(f["fotos"]) > 0:
		wert *= float(sicht["faktor_wenige_fotos"])
	else:
		wert *= float(sicht["faktor_ohne_fotos"])
	if not f["beschreibung_vollstaendig"]:
		wert *= float(sicht["faktor_beschreibung_unvollstaendig"])
	if p.get("fotos", "") == "profi":
		wert *= PROFI_PROMILLE / 1000.0
	return floori(wert * 1000 + 0.5)


func _werbung(b: Dictionary) -> Dictionary:
	if not konfig.get("inserate", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var stufe: Variant = b.get("stufe")
	if typeof(stufe) not in [TYPE_INT, TYPE_FLOAT] or int(stufe) < 0 or int(stufe) >= WERBUNG.size():
		return {"ok": false, "grund": "stufe_unbekannt"}
	if int(stufe) == int(werbung["stufe"]):
		return {"ok": false, "grund": "unveraendert"}
	_werbung_abrechnen()
	werbung["stufe"] = int(stufe)
	_schreibe("werbung_geaendert", {"stufe": int(stufe), "kosten_eur_je_monat": int(WERBUNG[int(stufe)]["kosten_eur"])})
	return {"ok": true}


func _werbung_abrechnen() -> void:
	if int(werbung["tage"]) != 0 and int(werbung["stufe"]) != 0:
		var monat := int(modell["zeit"]["markttage_je_marktmonat"])
		var kosten := KernRechnen.teile_gerundet(int(WERBUNG[int(werbung["stufe"])]["kosten_eur"]) * 100 * int(werbung["tage"]), monat)
		_buche(-kosten)
		werbung["kosten_cent"] = int(werbung["kosten_cent"]) + kosten
		_schreibe("werbung_abgerechnet", {"stufe": int(werbung["stufe"]), "markttage": int(werbung["tage"]), "betrag_eur": eur(kosten)})
	werbung["tage"] = 0


func _inserate_tag() -> void:
	if int(werbung["stufe"]) != 0:
		werbung["tage"] = int(werbung["tage"]) + 1
	if markttag % int(modell["zeit"]["markttage_je_marktmonat"]) != 0:
		return
	_werbung_abrechnen()
	var gebuehren: Dictionary = modell["nebenkosten"]["inseratsgebuehr_eur_je_marktmonat"]
	var summe := 0
	var anzahl := 0
	for p in _nach_nummer(bestand):
		if p["inserat_cent"] == null:
			continue
		var betrag := 0
		for k in p["fahrzeug"]["kanaele"]:
			betrag += KernKalkulation.cent(float(gebuehren.get(k, 0)))
		if betrag != 0:
			summe += betrag
			anzahl += 1
	if summe != 0:
		_buche(-summe)
		_schreibe("inseratsgebuehren_gezahlt", {"fahrzeuge": anzahl, "betrag_eur": eur(summe)})


func inserate_ansicht() -> Dictionary:
	var autos: Array = []
	for p in _nach_nummer(bestand):
		autos.append({"id": p["id"], "kanaele": (p["fahrzeug"]["kanaele"] as Array).duplicate(), "fotos": fotostufe(p),
			"beschreibung": p["fahrzeug"]["beschreibung_vollstaendig"], "sichtbarkeit_promille": sichtbarkeit_promille(p),
			"inseriert": p["inserat_cent"] != null})
	return {"autos": autos, "werbung": int(werbung["stufe"]), "werbung_kosten_cent": int(werbung["kosten_cent"])}


# ------------------------------------------------------------------ Bank und Zusatzprodukte (AP31)
static func _verkaufsplus_neu() -> Dictionary:
	return {"bank": false, "produkte": [], "erloes_cent": 0, "vermittelt": 0, "zusatz": 0}


## Erloesspanne, Aufwand und Abschlussquote in Promille; die Garantie kommt aus K1.
func produkt_daten(produkt: String) -> Dictionary:
	if produkt == "garantie":
		var g: Dictionary = modell["gewaehrleistung"]["garantieprodukt"]
		return {"erloes_eur": [int(g["erloes_eur"][0]), int(g["erloes_eur"][1])], "monate": [],
			"aufwand_promille": int(round(float(g["eigener_aufwand_anteil"]) * 1000)),
			"quote_promille": int(round(float(g["abschlussquote"]) * 1000))}
	return ZUSATZ[produkt]


func _bankpartner(_b: Dictionary) -> Dictionary:
	if not konfig.get("verkaufsprodukte", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	if verkaufsplus["bank"]:
		return {"ok": false, "grund": "schon_partner"}
	if verkauft.size() < int(BANK["mindest_verkaeufe"]):
		return {"ok": false, "grund": "zu_wenig_umsatz"}
	verkaufsplus["bank"] = true
	_schreibe("bankpartner_vereinbart", {"bank": BANK["ort"], "verkaeufe": verkauft.size()})
	return {"ok": true}


func _zusatzprodukt(b: Dictionary) -> Dictionary:
	if not konfig.get("verkaufsprodukte", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var produkt := str(b.get("produkt", ""))
	if not produkt in PRODUKTE:
		return {"ok": false, "grund": "produkt_unbekannt"}
	var an := bool(b.get("an", true))
	var liste: Array = verkaufsplus["produkte"]
	if (produkt in liste) == an:
		return {"ok": false, "grund": "unveraendert"}
	if an:
		liste.append(produkt)
	else:
		liste.erase(produkt)
	_schreibe("verkaufsangebot_geaendert", {"produkt": produkt, "an": an})
	return {"ok": true}


## Nach dem Kaufvertrag: Finanzierung oder Leasing ueber die Bank, dann die angebotenen Zusatzprodukte.
func _verkaufsplus_abschluss(p: Dictionary, kid: String) -> void:
	var f: Dictionary = p["fahrzeug"]
	if verkaufsplus["bank"]:
		var fin: Dictionary = modell["finanzierung"]
		if KernZufall.zufall(seed, "finanzierung", kid, markttag, 0) < float(fin["vermittlungsquote"]):
			var lo := int(fin["vermittlungsprovision_eur"][0])
			var hi := int(fin["vermittlungsprovision_eur"][1])
			var provision := (lo + int(KernZufall.zufall(seed, "finanzierung", kid, markttag, 1) * (hi - lo + 1))) * 100
			var laufzeit: int = BANK["laufzeiten"][int(KernZufall.zufall(seed, "finanzierung", kid, markttag, 2) * 3)]
			_buche(provision)
			verkaufsplus["erloes_cent"] = int(verkaufsplus["erloes_cent"]) + provision
			verkaufsplus["vermittelt"] = int(verkaufsplus["vermittelt"]) + 1
			if float(f["alter_jahre"]) <= int(BANK["leasing_hoechstalter"]) \
					and KernZufall.zufall(seed, "finanzierung", kid, markttag, 3) * 1000 < int(BANK["leasing_promille"]):
				_schreibe("leasing_vermittelt", {"fahrzeug": p["id"], "kunde": kid, "laufzeit_monate": laufzeit,
					"provision_eur": eur(provision)})
			else:
				_schreibe("finanzierung_vermittelt", {"fahrzeug": p["id"], "kunde": kid, "laufzeit_monate": laufzeit,
					"provision_eur": eur(provision), "schlussrate_eur": 0})
	var monat := int(_tag()["monat"])
	for i in PRODUKTE.size():
		var produkt: String = PRODUKTE[i]
		if not produkt in verkaufsplus["produkte"]:
			continue
		var d := produkt_daten(produkt)
		if not (d["monate"] as Array).is_empty() and not monat in d["monate"]:
			continue
		if KernZufall.zufall(seed, "zusatz", kid, markttag, 2 * i) * 1000 >= int(d["quote_promille"]):
			continue
		var lo := int(d["erloes_eur"][0])
		var hi := int(d["erloes_eur"][1])
		var erloes := (lo + int(KernZufall.zufall(seed, "zusatz", kid, markttag, 2 * i + 1) * (hi - lo + 1))) * 100
		var aufwand := KernRechnen.teile_gerundet(erloes * int(d["aufwand_promille"]), 1000)
		_buche(erloes - aufwand)
		verkaufsplus["erloes_cent"] = int(verkaufsplus["erloes_cent"]) + erloes - aufwand
		verkaufsplus["zusatz"] = int(verkaufsplus["zusatz"]) + 1
		_schreibe("zusatzprodukt_verkauft", {"fahrzeug": p["id"], "kunde": kid, "produkt": produkt,
			"erloes_eur": eur(erloes), "eigener_aufwand_eur": eur(aufwand)})


func verkaufsplus_ansicht() -> Dictionary:
	var produkte := {}
	for produkt in PRODUKTE:
		var d := produkt_daten(produkt)
		produkte[produkt] = {"an": produkt in verkaufsplus["produkte"], "erloes_eur": (d["erloes_eur"] as Array).duplicate(),
			"aufwand_promille": int(d["aufwand_promille"]), "quote_promille": int(d["quote_promille"]),
			"monate": (d["monate"] as Array).duplicate()}
	return {"bank": verkaufsplus["bank"], "verkaeufe": verkauft.size(), "mindest_verkaeufe": int(BANK["mindest_verkaeufe"]),
		"produkte": produkte, "erloes_cent": int(verkaufsplus["erloes_cent"]), "vermittelt": int(verkaufsplus["vermittelt"]),
		"zusatz": int(verkaufsplus["zusatz"])}


# ------------------------------------------------------------------ Mitarbeiter (AP30)
static func _personal_neu() -> Dictionary:
	return {"stellen": [], "bewerber": [], "zaehler": 0, "pfusch": 0, "jonas": false}


func _mitarbeiter(mid: Variant) -> Variant:
	if mid == null or str(mid) == "" or not konfig.get("mitarbeiter", false):
		return null
	return _suche(personal["stellen"], mid)


func in_einarbeitung(m: Dictionary) -> bool:
	return markttag - int(m["seit"]) < int(KernAusbauDaten.ROLLEN[m["rolle"]]["einarbeitung_markttage"])


## Fertigkeitsstufe aus der Arbeitshistorie (K10 lernkurve): Schwelle, Nacharbeitsquote, Vielfalt.
static func stufe(m: Dictionary) -> int:
	var st := 1
	var vielfalt: int = (m["vielfalt"] as Array).size() + int(m["vielfalt_alt"])
	var l: Dictionary = KernAusbauDaten.LERNEN
	for i in range(1, 5):
		if int(m["vorgaenge"]) >= int(l["schwelle"][i]) and vielfalt >= int(l["vielfalt_min"][i]) \
				and int(m["nacharbeit"]) * 1000 <= int(l["nacharbeit_max_promille"][i]) * int(m["vorgaenge"]):
			st = i + 1
		else:
			break
	return st


func stellen(rolle: String) -> Array:
	return (personal["stellen"] as Array).filter(func(m): return m["rolle"] == rolle)


## K1: jeder Verkaeufer hebt die Verkaufschance am Hof um 25 Prozent, zusammen hoechstens 50; in der Einarbeitung zur Haelfte.
func verkaeufer_promille() -> int:
	var summe := 0
	for m in stellen("verkaeufer"):
		summe += int(PERSONAL["verkaeufer_promille"]) / (2 if in_einarbeitung(m) else 1)
	return mini(summe, int(PERSONAL["verkaeufer_deckel_promille"]))


func _fehler(art: String, m: Dictionary, anlass: String) -> bool:
	var schwelle: int = int(KernAusbauDaten.FEHLER[art]["promille"][stufe(m) - 1]) * int(STIMMUNG_FEHLER_PROZENT[int(m["stimmung"]) - 1]) \
		* (2 if in_einarbeitung(m) else 1)
	return KernZufall.zufall(seed, "mitarbeiterfehler", anlass, markttag, 0) * 100000 < schwelle


func _spanne(art: String, feld: String, anlass: String) -> int:
	var lo := int(KernAusbauDaten.FEHLER[art][feld][0])
	var hi := int(KernAusbauDaten.FEHLER[art][feld][1])
	return lo + int(KernZufall.zufall(seed, "fehler_" + feld, anlass, markttag, 0) * (hi - lo + 1))


## Arbeitsvorgang verbuchen (K10): hoechstens einer je Fahrzeug und Bauteil, sechs je Markttag.
func _vorgang(m: Dictionary, vorgang: String, fahrzeug: String, vielfalt: String, ergebnis: String) -> void:
	if int(m["tag"][0]) != markttag:
		m["tag"] = [markttag, 0]
	var schluessel := fahrzeug + "|" + vielfalt
	var zaehlt: bool = not schluessel in m["erledigt"] and int(m["tag"][1]) < 6
	if zaehlt:
		m["tag"][1] = int(m["tag"][1]) + 1
		m["vorgaenge"] = int(m["vorgaenge"]) + 1
		m["erledigt"].append(schluessel)
		if not vielfalt in m["vielfalt"]:
			m["vielfalt"].append(vielfalt)
	_schreibe("arbeitsvorgang_verbucht", {"mitarbeiter": m["id"], "vorgang": vorgang, "fahrzeug": fahrzeug,
		"ergebnis": ergebnis, "zaehlt_fuer_fertigkeit": zaehlt})


func _werkstatt_mit_personal(buehnen: int) -> void:
	var arbeiter: Array = ["inhaber"]
	for m in stellen("mechaniker"):
		arbeiter.append(m["id"])
	var grenze := arbeiter.size() if buehnen < 0 else mini(buehnen, arbeiter.size())
	var frei := arbeiter.duplicate()
	var n := 0
	var liste := _nach_nummer(werkstatt)
	if konfig.get("kundenwerkstatt", false):  # Kundenauftraege haben einen Termin und gehen vor (AP34)
		liste = _nach_nummer(kundenwerkstatt["laufend"]) + liste
	for w in liste:
		if n >= grenze:
			break
		n += 1
		var wer: String = w.get("mitarbeiter", "inhaber")
		if not wer in frei:
			wer = frei[0]
		frei.erase(wer)
		if wer != w.get("mitarbeiter", "inhaber"):
			if wer == "inhaber":
				w.erase("mitarbeiter")
			else:
				w["mitarbeiter"] = wer
				var kunde: bool = not w.has("fahrzeug")
				_schreibe("aufgabe_zugewiesen", {"mitarbeiter": wer, "aufgabe": "kundenauftrag" if kunde else "reparatur",
					"fahrzeug": w["id"] if kunde else w["fahrzeug"], "tag": spieltag()})
		var m: Variant = _mitarbeiter(w.get("mitarbeiter"))
		if m != null and in_einarbeitung(m) and markttag % 2 == 1:
			continue
		w["rest_markttage"] -= 1
		if w["rest_markttage"] <= 0:
			if str(w["id"]).begins_with("c"):
				_kundenauftrag_fertig(w)
			else:
				_werkstatt_fertig(w)
	# freie Mechaniker arbeiten Kundenauftraege ab (K10 Werkstattbeitrag): hoechstens kostendeckend, nie Gewinn;
	# mit der echten Kundenwerkstatt (AP34) entfaellt diese Pauschale
	for wer in ([] if konfig.get("kundenwerkstatt", false) else frei):
		var m: Variant = _mitarbeiter(wer)
		if m != null and not in_einarbeitung(m):
			var gehalt := mini(int(m["gehalt_eur"]), int(KernAusbauDaten.ROLLEN["mechaniker"]["gehalt_eur"]))
			m["kunden_cent"] = int(m["kunden_cent"]) + KernRechnen.teile_gerundet(gehalt * 100 * (100 + int(PERSONAL["aufschlag_prozent"])),
				100 * int(modell["zeit"]["markttage_je_marktmonat"]))
			m["kunden_tage"] = int(m["kunden_tage"]) + 1


## Freigabe eines Mechaniker-Auftrags: Zielstufe oder -1, wenn der Werkstattmeister Nacharbeit anordnet.
func _mechaniker_fertig(w: Dictionary, m: Dictionary, p: Dictionary, ziel: int) -> int:
	var leute := stellen("werkstattmeister")
	var meister: Variant = leute[0] if not leute.is_empty() else null
	var bauteil: String = w["bauteil"]
	if not w.get("nachgearbeitet", false) and _fehler("nacharbeit_noetig", m, w["id"]):
		m["nacharbeit"] = int(m["nacharbeit"]) + 1
		if meister != null:
			var kosten: int = _spanne("nacharbeit_noetig", "kosten_eur", w["id"]) * 100
			var tage := _spanne("nacharbeit_noetig", "zusatztage", w["id"])
			_buche(-kosten)
			p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
			w["rest_markttage"] = tage
			w["nachgearbeitet"] = true
			_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "reparatur", "folge": "nacharbeit",
				"kosten_eur": eur(kosten)})
			_vorgang(meister, "qualitaetsfreigabe", p["id"], bauteil, "zurueckgewiesen")
			_vorgang(m, "reparatur", p["id"], bauteil, "nacharbeit")
			return -1
		_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "reparatur", "folge": "unbemerkt",
			"kosten_eur": eur(0)})
		_vorgang(m, "reparatur", p["id"], bauteil, "mangelhaft")
		return maxi(ziel, 3)
	if meister != null:
		_vorgang(meister, "qualitaetsfreigabe", p["id"], bauteil, "freigegeben")
	_vorgang(m, "reparatur", p["id"], bauteil, "erledigt")
	return ziel


func _freier_aufbereiter() -> String:
	if not konfig.get("mitarbeiter", false):
		return "nicht_vorgesehen"
	var leute := stellen("aufbereiter")
	if leute.is_empty():
		return "kein_aufbereiter"
	if konfig.get("ausbau", false) and not "waschplatz_befestigt" in ausbau["fertig"]:
		return "kein_arbeitsplatz"
	var belegt: Array = []
	for q in bestand:
		if q.has("aufbereitung_auftrag"):
			belegt.append(q["aufbereitung_auftrag"].get("mitarbeiter", ""))
	for m in leute:
		if not m["id"] in belegt:
			return m["id"]
	return "aufbereiter_belegt"


func _aufbereiter_fertig(m: Dictionary, p: Dictionary, auftrag: Dictionary) -> void:
	var anlass: String = p["id"] + "|" + auftrag["umfang"]
	var ergebnis := "erledigt"
	if _fehler("politur_durchgeschliffen", m, anlass):
		var kosten: int = _spanne("politur_durchgeschliffen", "kosten_eur", anlass) * 100
		_buche(-kosten)
		p["reparatur_cent"] = int(p["reparatur_cent"]) + kosten
		m["nacharbeit"] = int(m["nacharbeit"]) + 1
		ergebnis = "nacharbeit"
		_schreibe("mitarbeiter_fehler", {"mitarbeiter": m["id"], "vorgang": "aufbereitung", "folge": "lack_nachbessern",
			"kosten_eur": eur(kosten)})
	_vorgang(m, "aufbereitung", p["id"], p["fahrzeug"]["segment"], ergebnis)


## K1: 10 Prozent vom Rohertrag, mindestens 100 EUR, an den Verkaeufer mit den wenigsten Vorgaengen.
func _provision(p: Dictionary, rohertrag: int) -> void:
	var m: Variant = null
	for x in stellen("verkaeufer"):
		if m == null or int(x["vorgaenge"]) < int(m["vorgaenge"]):
			m = x
	if m == null:
		return
	m["provision_cent"] = int(m["provision_cent"]) + maxi(int(PERSONAL["provision_min_eur"]) * 100,
		KernRechnen.teile_gerundet(maxi(0, rohertrag) * int(PERSONAL["provision_prozent"]), 100))
	_vorgang(m, "verkauf", p["id"], p["fahrzeug"]["segment"], "verkauft")


func _neuer_mitarbeiter(rolle: String, name: String, gehalt_eur: int, vorgaenge: int = 0, nacharbeit: int = 0,
		vielfalt_alt: int = 0) -> Dictionary:
	personal["zaehler"] = int(personal["zaehler"]) + 1
	var m := {"id": "m%d" % int(personal["zaehler"]), "rolle": rolle, "name": name, "gehalt_eur": gehalt_eur,
		"seit": markttag, "vorgaenge": vorgaenge, "nacharbeit": nacharbeit, "vielfalt_alt": vielfalt_alt,
		"vielfalt": [], "erledigt": [], "tag": [markttag, 0], "stimmung": 3, "tage": 0, "provision_cent": 0,
		"kuendigungsbereit_seit": null, "letzter_markttag": null, "kunden_cent": 0, "kunden_tage": 0}
	personal["stellen"].append(m)
	_schreibe("mitarbeiter_eingestellt", {"mitarbeiter": m["id"], "rolle": rolle, "gehalt_eur": gehalt_eur, "tag": spieltag()})
	return m


func _hofleitung_einsetzen(standort: String) -> void:
	var z := KernZufall.zufall(seed, "hofleitung", standort, markttag, 0)
	var name: String = VORNAMEN[int(z * VORNAMEN.size())] + " " + NACHNAMEN[int(z * 1000) % NACHNAMEN.size()]
	var m := _neuer_mitarbeiter("hofleitung", name, int(KernAusbauDaten.ROLLEN["hofleitung"]["gehalt_eur"]), 200, 8, 6)
	m["standort"] = standort


func _ausschreiben(b: Dictionary) -> Dictionary:
	if not konfig.get("mitarbeiter", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var rolle := str(b.get("rolle", ""))
	if not rolle in EINSTELLBAR or (rolle == "einkaeufer" and not konfig.get("einkauf", false)):
		return {"ok": false, "grund": "rolle_unbekannt"}
	if not rang_frei("festanstellung"):
		return {"ok": false, "grund": "rang_zu_niedrig"}
	for x in personal["bewerber"]:
		if x["rolle"] == rolle:
			return {"ok": false, "grund": "schon_ausgeschrieben"}
	var kosten := int(PERSONAL["anzeige_eur"]) * 100
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	var r: Dictionary = KernAusbauDaten.ROLLEN[rolle]
	var angebot := int(b.get("gehalt_eur", r["gehalt_eur"]))
	var lo := int(r["spanne_eur"][0])
	var hi := int(r["spanne_eur"][1])
	_buche(-kosten)
	_schreibe("stelle_ausgeschrieben", {"rolle": rolle, "gehalt_angebot_eur": angebot, "tag": spieltag()})
	var anzahl := 1 if angebot < lo else 1 + int(KernZufall.zufall(seed, "bewerber", rolle, markttag, 0) * 3)
	var neu: Array = []
	for i in anzahl:
		personal["zaehler"] = int(personal["zaehler"]) + 1
		var bid := "b%d" % int(personal["zaehler"])
		var z: Array = []
		for k in 5:
			z.append(KernZufall.zufall(seed, "bewerber", bid, markttag, k))
		var name: String = VORNAMEN[int(z[0] * VORNAMEN.size())] + " " + NACHNAMEN[int(z[1] * NACHNAMEN.size())]
		var erfahrung := int(z[2] * 16)
		if rolle == "aufbereiter" and not personal["jonas"]:
			personal["jonas"] = true
			name = "Jonas Wiegand"
			erfahrung = 1
		var vorgaenge := mini(199, erfahrung * 15)
		var nacharbeit := vorgaenge * (20 + int(z[3] * 120)) / 1000
		var x := {"id": bid, "rolle": rolle, "name": name, "erfahrung_jahre": erfahrung, "vorgaenge": vorgaenge,
			"nacharbeit": nacharbeit, "vielfalt_alt": mini(8, erfahrung / 2 + 1), "vielfalt": [],
			"angebot_eur": angebot, "bis_markttag": markttag + int(PERSONAL["bewerber_markttage"])}
		var st := stufe(x)
		x["wunsch_eur"] = (lo + (hi - lo) * (st - 1) / 4 + int(z[4] * 200) + 25) / 50 * 50
		personal["bewerber"].append(x)
		neu.append(bid)
		_schreibe("bewerbung_erhalten", {"bewerber": bid, "rolle": rolle, "erfahrung_jahre": erfahrung,
			"gehaltswunsch_eur": x["wunsch_eur"], "arbeitshistorie": ["vorgaenge_%d" % vorgaenge, "nacharbeit_%d" % nacharbeit]})
	return {"ok": true, "kosten_cent": kosten, "bewerber": neu}


func _einstellen(b: Dictionary) -> Dictionary:
	if not konfig.get("mitarbeiter", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var x: Variant = _suche(personal["bewerber"], b.get("bewerber"))
	if x == null:
		return {"ok": false, "grund": "bewerber_unbekannt"}
	if not rang_frei("festanstellung"):
		return {"ok": false, "grund": "rang_zu_niedrig"}
	var gehalt := int(b.get("gehalt_eur", maxi(int(x["wunsch_eur"]), int(x["angebot_eur"]))))
	if gehalt < int(x["wunsch_eur"]):
		return {"ok": false, "grund": "angebot_zu_niedrig"}
	var rolle: String = x["rolle"]
	if stellen(rolle).size() >= int(PERSONAL["max"].get(rolle, 99)):
		return {"ok": false, "grund": "stelle_besetzt"}
	var mit_ausbau: bool = konfig.get("ausbau", false)
	if rolle == "mechaniker" and mit_ausbau and stellen("mechaniker").size() >= ausbau_summe("hebebuehnen") - 1:
		return {"ok": false, "grund": "kein_arbeitsplatz"}
	if rolle == "aufbereiter" and mit_ausbau and not "waschplatz_befestigt" in ausbau["fertig"]:
		return {"ok": false, "grund": "kein_arbeitsplatz"}
	personal["bewerber"].erase(x)
	var m := _neuer_mitarbeiter(rolle, x["name"], gehalt, int(x["vorgaenge"]), int(x["nacharbeit"]), int(x["vielfalt_alt"]))
	return {"ok": true, "mitarbeiter": m["id"]}


func _kuendigen(b: Dictionary) -> Dictionary:
	var m: Variant = _mitarbeiter(b.get("mitarbeiter"))
	if m == null:
		return {"ok": false, "grund": "mitarbeiter_unbekannt"}
	if m["rolle"] == "hofleitung":
		return {"ok": false, "grund": "unverzichtbar"}
	if m["letzter_markttag"] != null:
		return {"ok": false, "grund": "schon_gekuendigt"}
	m["letzter_markttag"] = markttag + int(PERSONAL["kuendigungsfrist_markttage"])
	_schreibe("mitarbeiter_gekuendigt", {"mitarbeiter": m["id"], "von": "inhaber", "grund": "inhaber_entscheidung",
		"letzter_tag": int(m["letzter_markttag"]) / faktor + 1})
	return {"ok": true, "letzter_markttag": m["letzter_markttag"]}


func _gehalt_aendern(b: Dictionary) -> Dictionary:
	var m: Variant = _mitarbeiter(b.get("mitarbeiter"))
	if m == null:
		return {"ok": false, "grund": "mitarbeiter_unbekannt"}
	var neu := int(b.get("gehalt_eur", 0))
	if neu <= 0:
		return {"ok": false, "grund": "betrag_ungueltig"}
	var alt := int(m["gehalt_eur"])
	m["gehalt_eur"] = neu
	_schreibe("gehalt_verhandelt", {"mitarbeiter": m["id"], "alt_eur": alt, "gefordert_eur": neu, "neu_eur": neu,
		"ergebnis": "erhoeht" if neu > alt else ("gesenkt" if neu < alt else "gleich")})
	return {"ok": true}


## Lohnabrechnung (K1): Fixum anteilig nach Markttagen, Arbeitgeberaufschlag, Provision; dazu Kundenauftraege.
func _lohn(m: Dictionary) -> void:
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	if int(m["kunden_cent"]) != 0:
		_buche(int(m["kunden_cent"]))
		_schreibe("kundenwerkstatt_abgerechnet", {"mitarbeiter": m["id"], "markttage": int(m["kunden_tage"]),
			"erloes_eur": eur(int(m["kunden_cent"]))})
		m["kunden_cent"] = 0
		m["kunden_tage"] = 0
	if int(m["tage"]) == 0 and int(m["provision_cent"]) == 0:
		return
	var fixum := KernRechnen.teile_gerundet(int(m["gehalt_eur"]) * 100 * int(m["tage"]), monat)
	var aufschlag := KernRechnen.teile_gerundet(fixum * int(PERSONAL["aufschlag_prozent"]), 100)
	var provision := int(m["provision_cent"])
	_buche(-(fixum + aufschlag + provision))
	_schreibe("lohn_gezahlt", {"mitarbeiter": m["id"], "fixum_eur": eur(fixum), "provision_eur": eur(provision),
		"arbeitgeberaufschlag_eur": eur(aufschlag), "monat": "monat_%d" % ((markttag - 1) / monat + 1)})
	m["tage"] = 0
	m["provision_cent"] = 0


func _mitarbeiter_stimmung(m: Dictionary) -> void:
	var lo := int(KernAusbauDaten.ROLLEN[m["rolle"]]["spanne_eur"][0])
	var hi := int(KernAusbauDaten.ROLLEN[m["rolle"]]["spanne_eur"][1])
	var gehalt := int(m["gehalt_eur"])
	var teile := [["gehalt_im_markt", -2 if gehalt < lo else (1 if gehalt > hi else 0)],
		["pausenraum_vorhanden", 1 if "sozialraum" in ausbau["fertig"] else 0],
		["pfusch_angeordnet", -2 if int(personal["pfusch"]) > 0 and m["rolle"] in ["mechaniker", "werkstattmeister"] else 0]]
	var summe := 3
	var ursache := "zeit"
	for t in teile:
		summe += int(t[1])
		if int(t[1]) != 0 and ursache == "zeit":
			ursache = t[0]
	var neu := clampi(summe, 1, 5)
	if neu != int(m["stimmung"]):
		_schreibe("mitarbeiterstimmung_geaendert", {"mitarbeiter": m["id"], "von": STIMMUNGEN[int(m["stimmung"]) - 1],
			"nach": STIMMUNGEN[neu - 1], "ursache": ursache})
		m["stimmung"] = neu
	if neu > 1:
		m["kuendigungsbereit_seit"] = null
	elif m["kuendigungsbereit_seit"] == null:
		m["kuendigungsbereit_seit"] = markttag
	elif markttag - int(m["kuendigungsbereit_seit"]) >= int(PERSONAL["kuendigungsfrist_markttage"]) \
			and m["letzter_markttag"] == null and m["rolle"] != "hofleitung":
		m["letzter_markttag"] = markttag + int(PERSONAL["kuendigungsfrist_markttage"])
		_schreibe("mitarbeiter_gekuendigt", {"mitarbeiter": m["id"], "von": "mitarbeiter", "grund": "kuendigungsbereit",
			"letzter_tag": int(m["letzter_markttag"]) / faktor + 1})


func _personal_tag() -> void:
	personal["bewerber"] = (personal["bewerber"] as Array).filter(func(x): return int(x["bis_markttag"]) >= markttag)
	for m in (personal["stellen"] as Array).duplicate():
		m["tage"] = int(m["tage"]) + 1
		var einarbeitung := int(KernAusbauDaten.ROLLEN[m["rolle"]]["einarbeitung_markttage"])
		if markttag - int(m["seit"]) == einarbeitung:
			_schreibe("mitarbeiter_eingearbeitet", {"mitarbeiter": m["id"], "dauer_tage": (einarbeitung + faktor - 1) / faktor})
		if m["letzter_markttag"] != null and markttag >= int(m["letzter_markttag"]):
			_lohn(m)
			personal["stellen"].erase(m)
			for w in werkstatt + kundenwerkstatt["laufend"]:
				if w.get("mitarbeiter", "") == m["id"]:
					w.erase("mitarbeiter")
	if markttag % int(modell["zeit"]["markttage_je_marktmonat"]) == 0:
		for m in personal["stellen"]:
			_lohn(m)
			_mitarbeiter_stimmung(m)
		personal["pfusch"] = 0


## Fuer das Personal-Fenster: Mitarbeiter mit Stufe, Stimmung, Einarbeitung; Bewerber mit Lebenslauf.
func personal_ansicht() -> Dictionary:
	var leute: Array = []
	var lohn := 0
	for m in personal["stellen"]:
		lohn += KernRechnen.teile_gerundet(int(m["gehalt_eur"]) * 100 * (100 + int(PERSONAL["aufschlag_prozent"])), 100)
		leute.append({"id": m["id"], "rolle": m["rolle"], "name": m["name"], "gehalt_eur": int(m["gehalt_eur"]),
			"stufe": stufe(m), "stimmung": STIMMUNGEN[int(m["stimmung"]) - 1], "vorgaenge": int(m["vorgaenge"]),
			"nacharbeit": int(m["nacharbeit"]), "einarbeitung": in_einarbeitung(m),
			"letzter_markttag": m["letzter_markttag"], "standort": m.get("standort", ""),
			"spanne_eur": (KernAusbauDaten.ROLLEN[m["rolle"]]["spanne_eur"] as Array).duplicate()})
	var bewerber: Array = []
	for x in personal["bewerber"]:
		bewerber.append({"id": x["id"], "rolle": x["rolle"], "name": x["name"], "erfahrung_jahre": int(x["erfahrung_jahre"]),
			"vorgaenge": int(x["vorgaenge"]), "nacharbeit": int(x["nacharbeit"]), "stufe": stufe(x),
			"wunsch_eur": int(x["wunsch_eur"]), "bis_markttag": int(x["bis_markttag"])})
	return {"mitarbeiter": leute, "bewerber": bewerber, "verkaeufer_promille": verkaeufer_promille(), "lohn_monat_cent": lohn}


# ------------------------------------------------------------------ Zum Verkaeufer fahren (AP22)
func _angebot_besuchen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	if a.get("besucht", false):
		return {"ok": false, "grund": "schon_besucht"}
	var minuten := int(b.get("wegzeit_minuten", 0))
	if minuten < 0:
		return {"ok": false, "grund": "minuten_ungueltig"}
	if _fake_vor_ort(a, "besichtigung"):
		return {"ok": true, "zurueckgezogen": true}
	a["besucht"] = true
	_schreibe("besichtigung_vereinbart", {"angebot": a["id"], "ort": a["fahrzeug"]["einkaufsquelle"],
		"tag": spieltag(), "wegzeit_minuten": minuten})
	return {"ok": true}


# ------------------------------------------------------------------ Spielfigur (AP20)
func _spielfigur(b: Dictionary) -> Dictionary:
	if charakter != null or markttag != 0:
		return {"ok": false, "grund": "schon_festgelegt"}
	var vorname := str(b.get("vorname", "")).strip_edges()
	var nachname := str(b.get("nachname", "")).strip_edges()
	if vorname.length() < 1 or vorname.length() > 30 or nachname.length() < 1 or nachname.length() > 30:
		return {"ok": false, "grund": "name_ungueltig"}
	if not b.get("anrede") in ANREDEN or not HERKUENFTE.has(b.get("herkunft")) or not b.get("startauto") in STARTAUTOS:
		return {"ok": false, "grund": "auswahl_ungueltig"}
	var aussehen: Variant = aussehen_pruefen(b.get("aussehen", {}))
	if aussehen == null:
		return {"ok": false, "grund": "aussehen_ungueltig"}
	var wirkung: Dictionary = HERKUENFTE[b["herkunft"]]
	if wirkung.has("diagnose_stufe"):
		diagnose["stufe"] = maxi(int(diagnose["stufe"]), int(wirkung["diagnose_stufe"]))
	if wirkung.has("ruf_kaeufer"):
		ruf_kaeufer += int(wirkung["ruf_kaeufer"])
	if wirkung.has("erspartes_cent"):
		kasse_cent += int(wirkung["erspartes_cent"])
	charakter = {"vorname": vorname, "nachname": nachname, "anrede": b["anrede"],
		"aussehen": aussehen,
		"herkunft": b["herkunft"], "startauto": b["startauto"], "lack": str(b.get("lack", "silber"))}
	_schreibe("spielfigur_festgelegt", {"herkunft": b["herkunft"], "startauto": b["startauto"]})
	return {"ok": true}


## Gepruefte Kopie des Aussehens, null bei einem unbekannten Wert.
static func aussehen_pruefen(a: Variant) -> Variant:
	if not a is Dictionary or not (a as Dictionary).has_all(AUSSEHEN_PFLICHT.keys()):
		return null
	var grenzen := AUSSEHEN_PFLICHT.merged(AUSSEHEN_MEHR)
	var aus := {}
	for k: String in grenzen:
		if not a.has(k):
			continue
		if not a[k] is int or int(a[k]) < int(grenzen[k][0]) or int(a[k]) > int(grenzen[k][1]):
			return null
		aus[k] = int(a[k])
	return aus


## Aussehen der Spielfigur spaeter aendern (AP175): nur Darstellung, keine Wirkung, kein Ereignis.
func _aussehen(b: Dictionary) -> Dictionary:
	if charakter == null:
		return {"ok": false, "grund": "keine_figur"}
	var aussehen: Variant = aussehen_pruefen(b.get("aussehen"))
	if aussehen == null:
		return {"ok": false, "grund": "aussehen_ungueltig"}
	charakter = (charakter as Dictionary).merged({"aussehen": aussehen}, true)
	return {"ok": true}


# ------------------------------------------------------------------ Zulassungsstelle und Schrottplatz (AP18)
func haendlerkennzeichen_gilt() -> bool:
	return haendlerkennzeichen_bis != null and markttag <= int(haendlerkennzeichen_bis)


func _haendlerkennzeichen(_b: Dictionary) -> Dictionary:
	if haendlerkennzeichen_gilt():
		return {"ok": false, "grund": "schon_vorhanden"}
	var kosten := KernKalkulation.cent(float(HAENDLERKENNZEICHEN["gebuehr_eur"] + HAENDLERKENNZEICHEN["versicherung_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	var dauer := int(HAENDLERKENNZEICHEN["marktmonate"]) * int(modell["zeit"]["markttage_je_marktmonat"])
	haendlerkennzeichen_bis = markttag + dauer - 1
	_schreibe("haendlerkennzeichen_erteilt", {"ort": ZULASSUNG_ORT, "kosten_eur": eur(kosten),
		"gueltig_bis_tag": int(haendlerkennzeichen_bis) / faktor + 1})
	return {"ok": true, "kosten_cent": kosten, "gueltig_bis_markttag": haendlerkennzeichen_bis}


func schrott_gebot_cent(fid: String) -> int:
	var p: Variant = _suche(bestand, fid)
	if p == null:
		return 0
	return KernKalkulation.cent(float(KernBewertung.marktwert(p["fahrzeug"], _tag(), markt, modell, kanon)["schrottwert_eur"]))


func _verschrotten(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var sperre := _blockiert(p)
	if sperre != "":
		return {"ok": false, "grund": sperre}
	var erloes := schrott_gebot_cent(p["id"])
	_buche(erloes)
	bestand.erase(p)
	_schreibe("fahrzeug_verschrottet", {"fahrzeug": p["id"], "ort": SCHROTT_ORT, "erloes_eur": eur(erloes),
		"standtage": (markttag - int(p["eingang_markttag"]) + faktor - 1) / faktor,
		"verlust_eur": eur(int(p["ek_cent"]) + int(p["reparatur_cent"]) - erloes)})
	return {"ok": true, "erloes_cent": erloes}


# ------------------------------------------------------------------ Regionalbank (Spiegel von spiel_ref)
func kreditlinie_cent() -> int:
	var tag := _tag()
	var wert := 0
	for p in bestand:
		wert += KernKalkulation.cent(float(KernBewertung.marktwert(p["fahrzeug"], tag, markt, modell, kanon)["marktwert_eur"]))
	var linie := KernRechnen.teile_gerundet(wert * int(round(float(modell["finanzierung"]["kreditlinie_anteil_bestandswert"]) * 1000)), 1000)
	if konfig.get("immobilien", false):  # Grundschuld auf eigene Grundstuecke (AP28)
		linie += KernRechnen.teile_gerundet(grundbesitz_cent() * int(IMMO["beleihung_promille"]), 1000)
	return linie


func kreditschuld_cent() -> int:
	return int(kredit["schuld_cent"]) if kredit != null else 0


func _zinssatz_promille() -> int:
	return int(round(float(modell["finanzierung"]["betriebsmittelkredit_zins_jahr"]) * 1000))


func _kredit_aufnehmen(b: Dictionary) -> Dictionary:
	var betrag := int(b.get("betrag_cent", 0))
	if betrag <= 0:
		return {"ok": false, "grund": "betrag_ungueltig"}
	_schreibe("kredit_angefragt", {"betrag_eur": eur(betrag), "laufzeit_monate": 12, "zweck": "betriebsmittel",
		"berater": "sibel_arlan"})
	if kreditschuld_cent() + betrag > kreditlinie_cent():
		_schreibe("kredit_abgelehnt", {"betrag_eur": eur(betrag), "grund": "sicherheit_reicht_nicht"})
		return {"ok": true, "gewaehrt": false, "grund": "sicherheit_reicht_nicht"}
	if kredit == null:
		zaehler["kredit"] = int(zaehler.get("kredit", 0)) + 1
		kredit = {"id": "k%d" % int(zaehler["kredit"]), "schuld_cent": 0, "zins_offen_cent": 0, "zinsen_gezahlt_cent": 0}
	kredit["schuld_cent"] = int(kredit["schuld_cent"]) + betrag
	_buche(betrag)
	_schreibe("kredit_gewaehrt", {"kredit": kredit["id"], "betrag_eur": eur(betrag),
		"zinssatz_prozent": _zinssatz_promille() * 10, "rate_eur": 0, "laufzeit_monate": 12, "sicherheit": "fahrzeugbriefe"})
	return {"ok": true, "gewaehrt": true, "schuld_cent": int(kredit["schuld_cent"])}


func _kredit_tilgen(b: Dictionary) -> Dictionary:
	if kredit == null:
		return {"ok": false, "grund": "kein_kredit"}
	var betrag := mini(int(b.get("betrag_cent", 0)), int(kredit["schuld_cent"]))
	if betrag <= 0:
		return {"ok": false, "grund": "betrag_ungueltig"}
	var rest := int(kredit["schuld_cent"]) - betrag
	var faellig := betrag + (int(kredit["zins_offen_cent"]) if rest == 0 else 0)
	if faellig > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-faellig)
	kredit["schuld_cent"] = rest
	if rest == 0:
		kredit["zinsen_gezahlt_cent"] = int(kredit["zinsen_gezahlt_cent"]) + int(kredit["zins_offen_cent"])
		_schreibe("kredit_abgeloest", {"kredit": kredit["id"], "gezahlte_zinsen_eur": eur(int(kredit["zinsen_gezahlt_cent"])),
			"tag": spieltag()})
		kredit = null
	return {"ok": true, "schuld_cent": rest, "gezahlt_cent": faellig}


func _kredit_zinsen() -> int:
	if kredit == null:
		return 0
	var jahr := int(modell["zeit"]["markttage_je_marktjahr"])
	kredit["zins_offen_cent"] = int(kredit["zins_offen_cent"]) + KernRechnen.teile_gerundet(int(kredit["schuld_cent"]) * _zinssatz_promille(), 1000 * jahr)
	if markttag % int(modell["zeit"]["markttage_je_marktmonat"]) != 0:
		return 0
	var zins := int(kredit["zins_offen_cent"])
	_buche(-zins)
	kredit["zinsen_gezahlt_cent"] = int(kredit["zinsen_gezahlt_cent"]) + zins
	kredit["zins_offen_cent"] = 0
	_schreibe("kreditrate_gezahlt", {"kredit": kredit["id"], "rate_eur": eur(zins), "zinsanteil_eur": eur(zins),
		"restschuld_eur": eur(int(kredit["schuld_cent"]))})
	return zins


func _aufbereitung_fertig(p: Dictionary) -> void:
	var auftrag: Dictionary = p["aufbereitung_auftrag"]
	p.erase("aufbereitung_auftrag")
	var cfg: Dictionary = modell["aufbereitung"]
	var umfang := str(auftrag["umfang"])
	var f: Dictionary = p["fahrzeug"]
	var mit: Variant = _mitarbeiter(auftrag.get("mitarbeiter"))
	if mit != null:
		_aufbereiter_fertig(mit, p, auftrag)
	for bt in cfg["umfang"][umfang]["hebt_optikstufen"]:
		var alt := int(f["zustand"].get(bt, 2))
		f["zustand"][bt] = maxi(int(cfg["beste_erreichbare_stufe"][umfang]), alt - int(cfg["stufen_hebung"][umfang]))
	f["aufbereitung"] = umfang
	var nachher := KernKalkulation.cent(KernBewertung.marktwert(f, _tag(), markt, modell, kanon)["marktwert_eur"])
	var vorher := int(auftrag["wert_vorher_cent"])
	var dauer := int(auftrag["dauer"])
	_schreibe("aufbereitung_abgeschlossen", {"fahrzeug": p["id"], "kosten_eur": eur(int(auftrag["kosten_cent"])),
		"dauer_tage": (dauer + faktor - 1) / faktor,
		"preiswirkung_prozent": KernRechnen.teile_gerundet((nachher - vorher) * 10000, vorher) if vorher != 0 else 0})


## Probefahrt als Pruefstufe, Spiegel von spiel_ref.Spiel._probefahrt.
func _probefahrt(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	if _fake_vor_ort(a, "probefahrt"):
		return {"ok": true, "zurueckgezogen": true}
	if not konfig["pruefstufen_getrennt"]:
		return {"ok": false, "grund": "probefahrt_nicht_vorgesehen"}
	if a.get("probefahrt", false):
		return {"ok": false, "grund": "schon_probegefahren"}
	if a["fahrzeug"]["einkaufsquelle"] in OHNE_PROBEFAHRT:
		return {"ok": false, "grund": "keine_probefahrt"}
	var selbst: Variant = b.get("selbst")
	if selbst != null:
		if not selbst is Array:
			return {"ok": false, "grund": "bauteil_unbekannt"}
		for x in selbst:
			if not PROBEFAHRT_TREFFER.has(x):
				return {"ok": false, "grund": "bauteil_unbekannt"}
	var kosten := 0
	if not a["fahrzeug"].get("hu_gueltig", true) and not haendlerkennzeichen_gilt():
		kosten = KernKalkulation.cent(float(modell["nebenkosten"]["kurzzeitkennzeichen_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if kosten != 0:
		_buche(-kosten)
	var nr := _nummer(a["id"])
	var deckt: Array = []
	if selbst == null:
		for bt in PROBEFAHRT_TREFFER:
			if KernMarkt.gleichverteilt([seed, "probefahrt", nr, bt]) * 100 < float(_mit_bonus(PROBEFAHRT_TREFFER[bt])):
				deckt.append(bt)
	else:
		deckt = (selbst as Array).duplicate()
		deckt.append("elektrik")
	a["probefahrt"] = true
	a["geprueft_bauteile"] = _vereinige(a.get("geprueft_bauteile", []), deckt)
	var befunde: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in deckt and int(a["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
			befunde.append(bt)
	_schreibe("probefahrt_durchgefuehrt", {"fahrzeug": a["id"], "mit": "spieler" if selbst != null else "verkaeufer",
		"zweck": "eigene_pruefung", "auffaelligkeiten": befunde})
	for schritt in ["kaltstart", "probefahrt"]:  # K9: die Probefahrt beginnt mit dem Kaltstart
		_mangelhinweise_suchen(a, schritt)
	return {"ok": true, "befunde": befunde, "geprueft": _vereinige([], deckt), "kosten_cent": kosten}


## preismodell.fixkosten fuer den Haendlerrang, ohne Angestellte (Spiegel von spiel_ref).
func fixkosten_je_markttag_cent() -> int:
	var monat := KernKalkulation.fixkosten_je_marktmonat(modell, konfig["haendlerrang"])
	return KernKalkulation.cent(monat / float(modell["zeit"]["markttage_je_marktmonat"]))


func stellplatz_grenze() -> Variant:
	var grenze: Variant = ausbau_summe("stellplaetze") if konfig.get("ausbau", false) else konfig["stellplaetze"]
	if grenze != null and konfig.get("immobilien", false):
		grenze = int(grenze) + abstellplaetze()
	return grenze


## Autos auf dem Hof (und seinen Abstellflaechen); Autos in einem Zweigbetrieb zaehlen dort (AP29).
func am_hof() -> int:
	var n := 0
	for p in bestand:
		if not p.has("standort") and not p.has("lager"):
			n += 1
	return n


func hof_voll() -> bool:
	var grenze: Variant = stellplatz_grenze()
	return grenze != null and am_hof() >= int(grenze)


## Hat ein Mitbewerber das Angebot zuerst gehabt? (preismodell.wettbewerb, Spiegel von spiel_ref._schon_weg)
func _schon_weg(a: Dictionary) -> bool:
	var cfg: Dictionary = modell["wettbewerb"]
	var mw := int(a["marktwert_cent"]) / 100.0
	if mw <= 0.0:
		return false
	var grenze: float = KernKalkulation.max_einkaufspreis(a["fahrzeug"], _tag(), markt, standardmarkt, modell, kanon,
		{"aufbereitung": "standard"})["max_einkaufspreis_eur"]
	var vorteil := maxf(0.0, (grenze - int(a["forderung_cent"]) / 100.0) / mw)
	var p_weg := minf(float(cfg["abgriff_deckel"]), float(cfg["abgriff_je_prozentpunkt_unter_grenze"]) * vorteil * 100.0)
	return KernMarkt.gleichverteilt([seed, "wettbewerb", _nummer(a["id"])]) < p_weg


# ------------------------------------------------------------------ Diagnose-Meisterschaft (K9, AP17)
static func _diagnose_neu() -> Dictionary:
	return {"stufe": 1, "besichtigungen": 0, "kaeufe": 0, "fenster": [], "serie": 0}


## Trefferwahrscheinlichkeit plus Diagnosebonus, hoechstens 97 (nichts ist sicher).
func _mit_bonus(treffer: int) -> int:
	var bonus: int = DIAGNOSEBONUS[int(diagnose["stufe"]) - 1] if konfig.get("diagnose", false) else 0
	return mini(97, int(treffer) + bonus) if bonus != 0 else int(treffer)


## Betrugsmuster, die am Fahrzeug stecken und noch nicht aufgedeckt sind (feste Reihenfolge).
static func betrug_offen(f: Dictionary) -> Array:
	var muster: Array = []
	if f.get("tacho_manipuliert", false) and not f.get("tacho_nachgewiesen", false):
		muster.append("tachomanipulation")
	if str(f.get("unfall", "keine")) != "keine" and not f.get("unfall_offengelegt", true):
		muster.append("unfall_verschwiegen")
	return muster


static func _hinweis_art(hid: String) -> String:
	var muster := hid.substr(0, hid.rfind("_"))
	return _hinweistabelle(muster)[hid.substr(hid.rfind("_") + 1).to_int() - 1][2]


static func _hinweistabelle(muster: String) -> Array:
	if BETRUGSHINWEISE.has(muster):
		return BETRUGSHINWEISE[muster]
	return KernAusbauDaten.BETRUG["muster"][muster]["hinweise"]


## AP54, Spiegel von spiel_ref.mangelarten: die Mangelart aus K9 hinter jeder Baugruppe ab Stufe 3. Nur lesen.
func mangelarten(a: Dictionary) -> Array:
	var aus: Array = []
	if not konfig.get("mangelhinweise", false):
		return aus
	var nr := _nummer(a["id"])
	for bt in KernBewertung.STANDARDZUSTAND:
		var arten: Array = KernAusbauDaten.MANGELARTEN.get(bt, [])
		if arten.is_empty() or int(a["fahrzeug"]["zustand"].get(bt, 2)) < 3:
			continue
		var i := mini(arten.size() - 1, int(KernMarkt.gleichverteilt([seed, "mangelart", nr, bt]) * arten.size()))
		var m: Dictionary = (arten[i] as Dictionary).duplicate(true)
		m["bauteil"] = bt
		aus.append(m)
	return aus


## AP54, Spiegel von spiel_ref._mangelhinweise_suchen.
func _mangelhinweise_suchen(a: Dictionary, schritt: String) -> void:
	var nr := _nummer(a["id"])
	for m in mangelarten(a):
		var liste: Array = m["hinweise"]
		for i in liste.size():
			var hid := "%s_%d" % [m["id"], i + 1]
			if liste[i][0] != schritt or hid in a.get("mangelhinweise", []):
				continue
			if KernMarkt.gleichverteilt([seed, "mangelhinweis", nr, hid]) * 100 < float(_mit_bonus(int(liste[i][1]))):
				var erster := true
				for h in a.get("mangelhinweise", []):
					if str(h).begins_with(str(m["id"]) + "_"):
						erster = false
				if not a.has("mangelhinweise"):
					a["mangelhinweise"] = []
				a["mangelhinweise"].append(hid)
				if erster:
					_schreibe("mangel_entdeckt", {"fahrzeug": a["id"], "bauteil": m["bauteil"], "mangel": m["mangel"],
						"schwere": m["schwere"], "entdeckt_durch": schritt})


func _hinweise_suchen(a: Dictionary, schritt: String) -> Array:
	var f: Dictionary = a["fahrzeug"]
	var nr := _nummer(a["id"])
	var neu: Array = []
	for muster in _muster_offen(a):
		var liste: Array = _hinweistabelle(muster)
		for i in liste.size():
			var hid := "%s_%d" % [muster, i + 1]
			if liste[i][0] != schritt or hid in a.get("hinweise", []):
				continue
			if KernMarkt.gleichverteilt([seed, "hinweis", nr, hid]) * 100 < float(_mit_bonus(liste[i][1])):
				if not a.has("hinweise"):
					a["hinweise"] = []
				a["hinweise"].append(hid)
				neu.append(hid)
				_schreibe("hinweis_erkannt", {"fahrzeug": a["id"], "hinweis": hid, "art": liste[i][2],
					"pruefschritt": schritt, "vor_kauf": true})
	for muster in _muster_offen(a):
		if a.get("zurueckgezogen", false):
			break
		var eigene: Array = []
		var messbar := false
		for h in a.get("hinweise", []):
			if str(h).begins_with(muster + "_"):
				eigene.append(h)
				if _hinweis_art(h) == "messbar":
					messbar = true
		if not BETRUGSHINWEISE.has(muster):  # AP39: ein messbarer Hinweis oder zwei Hinweise
			if messbar or eigene.size() >= 2:
				_betrug_nachgewiesen(a, muster, schritt)
		elif messbar or (muster == "unfall_verschwiegen" and eigene.size() >= 2):
			_betrug_nachgewiesen(a, muster, schritt)
		elif muster == "tachomanipulation" and eigene.size() >= 2 and not a.get("verdacht_tacho", false):
			a["verdacht_tacho"] = true
			_schreibe("tachomanipulation_vermutet", {"fahrzeug": a["id"], "hinweise": eigene, "pruefstufe": pruefstufe(a)})
	return neu


func _betrug_nachgewiesen(a: Dictionary, muster: String, schritt: String) -> void:
	if not BETRUGSHINWEISE.has(muster):
		_betrug_neu_nachgewiesen(a, muster)
		return
	var f: Dictionary = a["fahrzeug"]
	var h: Dictionary = modell["historie"]
	var faktor := 1.0
	if muster == "tachomanipulation":
		f["tacho_nachgewiesen"] = true
		faktor = float(h["tachomanipulation"]["faktor_nach_nachweis"])
		var echt: int = int(f["km_echt"]) if f.get("km_echt") != null and int(f["km_echt"]) != 0 else int(f["km"])
		_schreibe("tachomanipulation_nachgewiesen", {"fahrzeug": a["id"], "beweis": schritt, "vor_kauf": true,
			"abweichung_km": echt - int(f["km"])})
	else:
		f["unfall_offengelegt"] = true
		var bagatelle: bool = f["unfall"] == "bagatelle" and float(f.get("unfall_reparaturkosten_eur", 0.0)) \
			<= float(h["unfall_deklariert"]["bagatellgrenze_reparaturkosten_eur"])
		faktor = 1.0 if bagatelle else float(h["unfall_deklariert"].get(f["unfall"], 1.0))
		_schreibe("unfallschaden_verschwiegen_entdeckt", {"fahrzeug": a["id"], "schwere": f["unfall"],
			"quelle": schritt, "vor_kauf": true})
	if not a.has("betrug_erkannt"):
		a["betrug_erkannt"] = []
	a["betrug_erkannt"].append(muster)
	var zehntausendstel := int(round(faktor * 10000.0))
	a["forderung_cent"] = KernRechnen.teile_gerundet(int(a["forderung_cent"]) * zehntausendstel, 10000)
	a["marktwert_cent"] = KernRechnen.teile_gerundet(int(a["marktwert_cent"]) * zehntausendstel, 10000)


# ------------------------------------------------------------------ Nebenquests (K4, AP41, wie spiel_ref)
func _nebenquests_tag() -> void:
	var stufen: Array = []
	for x in modell["fortschritt_referenz"]["stufen"]:
		stufen.append(x["id"])
	var spielbar: Array = quests.get("nebenquests_spielbar", []).duplicate()
	if konfig.get("nebenquest_ereignisse", false):  # AP53
		spielbar.append_array(quests.get("nebenquests_spielbar_ereignisse", []))
	for q in quests["nebenquests"]:
		var qid: String = q["id"]
		if not nebenquests.has(qid):
			if not qid in spielbar:
				continue
			var rang: int = stufen.find(q.get("rang_min", "")) if q.get("rang_min", "") in stufen else 0
			if rang_index() < rang or not _erfuellt(q["freischaltung"]):
				continue
			nebenquests[qid] = {"status": "angeboten", "seit": spieltag(), "ab_nr": 0, "schritte": []}
			_schreibe("auftrag_angeboten", {"auftrag": qid, "art": q["art"], "anlass": q["anlass_de"],
				"auftraggeber": q["auftraggeber"], "frist_tage": int(q["dauer_spieltage"]), "praemie_eur": _nebenquest_praemie(q)})
			continue
		var z: Dictionary = nebenquests[qid]
		if z["status"] == "angeboten":
			if spieltag() - int(z["seit"]) >= NEBENQUEST_ANGEBOT_SPIELTAGE:
				z["status"] = "verfallen"
				_schreibe("auftrag_abgelehnt", {"auftrag": qid, "grund": "verfallen"})
		elif z["status"] == "angenommen":
			var seit: Array = []
			for e in protokoll.ereignisse:
				if int(e["nr"]) > int(z["ab_nr"]):
					seit.append(e)
			for i in (q["schritte"] as Array).size():
				var st: Dictionary = q["schritte"][i]
				if not st["id"] in z["schritte"] and KernTrigger.erfuellt(st["trigger"], seit, statistiken, spieltag()):
					z["schritte"].append(st["id"])
					_schreibe("auftragsschritt_erfuellt", {"auftrag": qid, "schritt": i + 1,
						"von_schritten": (q["schritte"] as Array).size(), "fahrzeug": ""})
			if KernTrigger.erfuellt(q["abschluss"], seit, statistiken, spieltag()):
				z["status"] = "erfuellt"
				var praemie := KernKalkulation.cent(float(_nebenquest_praemie(q)))
				if praemie != 0:
					_buche(praemie)
				_schreibe("auftrag_erfuellt", {"auftrag": qid, "praemie_eur": eur(praemie),
					"dauer_tage": spieltag() - int(z["seit"]), "reputationswirkung": "keine"})
			elif spieltag() - int(z["seit"]) > int(q["dauer_spieltage"]):
				z["status"] = "gescheitert"
				_schreibe("auftrag_gescheitert", {"auftrag": qid, "grund": "frist", "folge": ""})


static func _nebenquest_praemie(q: Dictionary) -> int:
	return mini(int(q.get("belohnung_eur", 0)), int(q.get("belohnungsdeckel_eur", 0)))


func _nebenquest(b: Dictionary) -> Dictionary:
	if not konfig.get("nebenquests", false) or quests.is_empty():
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var qid := str(b.get("auftrag", ""))
	if not nebenquests.has(qid) or nebenquests[qid]["status"] != "angeboten":
		return {"ok": false, "grund": "nicht_angeboten"}
	var z: Dictionary = nebenquests[qid]
	var q: Dictionary = {}
	for x in quests["nebenquests"]:
		if x["id"] == qid:
			q = x
	if b.get("annehmen", false):
		z["status"] = "angenommen"
		z["seit"] = spieltag()
		z["ab_nr"] = protokoll.ereignisse.size()
		_schreibe("auftrag_angenommen", {"auftrag": qid, "frist_tage": int(q["dauer_spieltage"]), "tag": spieltag()})
	else:
		z["status"] = "abgelehnt"
		_schreibe("auftrag_abgelehnt", {"auftrag": qid, "grund": "spieler"})
	return {"ok": true}


func nebenquests_ansicht() -> Dictionary:
	var aus := {"angeboten": [], "laufend": [], "erledigt": []}
	for q in quests.get("nebenquests", []):
		if not nebenquests.has(q["id"]):
			continue
		var z: Dictionary = nebenquests[q["id"]]
		var schritte: Array = []
		for st in q["schritte"]:
			schritte.append({"id": st["id"], "erfuellt": st["id"] in z["schritte"]})
		var eintrag := {"id": q["id"], "status": z["status"], "seit": int(z["seit"]), "frist": int(q["dauer_spieltage"]),
			"schritte": schritte, "praemie_eur": _nebenquest_praemie(q)}
		if z["status"] == "angeboten":
			aus["angeboten"].append(eintrag)
		elif z["status"] == "angenommen":
			aus["laufend"].append(eintrag)
		else:
			aus["erledigt"].append(eintrag)
	return aus


# ------------------------------------------------------------------ Betrugsmuster (K9, AP39, wie spiel_ref)
func _betrug_erzeugen(f: Dictionary, nr: int) -> String:
	if f.get("wasserschaden", false):
		f["wasserschaden"] = false
		return "wasserschaden"
	var u := KernMarkt.gleichverteilt([seed, "betrugsmuster", nr]) * 100
	var summe := 0
	for m in ["papiere_gefaelscht", "strohmann_haendler", "fake_inserat_vorkasse"]:
		summe += int(KernAusbauDaten.BETRUG["muster"][m]["haeufigkeit_prozent"].get(f["einkaufsquelle"], 0))
		if u < summe:
			return m
	return ""


func _muster_offen(a: Dictionary) -> Array:
	var muster := betrug_offen(a["fahrzeug"])
	if a.get("betrug", "") != "" and not a["betrug"] in a.get("betrug_erkannt", []):
		muster.append(a["betrug"])
	return muster


func _fake_vor_ort(a: Dictionary, schritt: String) -> bool:
	if not konfig.get("betrugsmuster", false) or a.get("betrug", "") != "fake_inserat_vorkasse" \
			or "fake_inserat_vorkasse" in a.get("betrug_erkannt", []):
		return false
	_betrug_nachgewiesen(a, "fake_inserat_vorkasse", schritt)
	return true


func _betrug_neu_nachgewiesen(a: Dictionary, muster: String) -> void:
	if not a.has("betrug_erkannt"):
		a["betrug_erkannt"] = []
	a["betrug_erkannt"].append(muster)
	var eigene: Array = []
	for h in a.get("hinweise", []):
		if str(h).begins_with(muster + "_"):
			eigene.append(h)
	if muster == "wasserschaden":
		a["fahrzeug"]["wasserschaden"] = true
		var faktor := int(round(float(modell["historie"]["wasserschaden_faktor"]) * 10000.0))
		a["forderung_cent"] = KernRechnen.teile_gerundet(int(a["forderung_cent"]) * faktor, 10000)
		a["marktwert_cent"] = KernRechnen.teile_gerundet(int(a["marktwert_cent"]) * faktor, 10000)
		_schreibe("wasserschaden_entdeckt", {"fahrzeug": a["id"], "hinweise": eigene, "tage_nach_kauf": 0})
	elif muster == "strohmann_haendler":
		var g: Dictionary = modell["gewaehrleistung"]
		var satz := int(round(float(g["ruecklage_satz_vom_verkaufspreis"]) * 1000.0))
		var nachlass := maxi(KernKalkulation.cent(float(g["ruecklage_min_eur"])), mini(KernKalkulation.cent(float(g["ruecklage_max_eur"])),
			KernRechnen.teile_gerundet(int(a["forderung_cent"]) * satz, 1000)))
		a["forderung_cent"] = maxi(0, int(a["forderung_cent"]) - nachlass)
		_schreibe("angebot_angefragt", {"angebot": a["id"], "frage": "name_im_brief", "antwort_glaubwuerdig": false})
	else:
		if muster == "papiere_gefaelscht":
			_schreibe("papiere_gefaelscht_entdeckt", {"fahrzeug": a["id"], "merkmal": "papiere_passen_nicht", "vor_kauf": true})
			_schreibe("anzeige_erstattet", {"gegen": "verkaeufer", "sachverhalt": "urkundenfaelschung", "fahrzeug": a["id"]})
		else:
			_schreibe("fake_inserat_erkannt", {"angebot": a["id"], "indizien": eigene, "gemeldet": true})
		a["zurueckgezogen"] = true
		if a in angebote:
			angebote.erase(a)


func _betrug_folge_planen(fid: String, a: Dictionary) -> void:
	var r: Dictionary = KernAusbauDaten.BETRUG["regeln"]
	var spanne: Array = r["wasserschaden_spaetfolge_spieltage"] if a["betrug"] == "wasserschaden" else r["papiere_polizei_spieltage"]
	var von := int(spanne[0])
	var bis := int(spanne[1])
	var tage := von + mini(bis - von, int(KernMarkt.gleichverteilt([seed, "betrug_folge", _nummer(a["id"])]) * (bis - von + 1)))
	betrug_folgen.append({"fahrzeug": fid, "muster": a["betrug"], "kauftag": spieltag(), "spieltag": spieltag() + tage})


func _betrug_tag() -> void:
	var r: Dictionary = KernAusbauDaten.BETRUG["regeln"]
	var rest: Array = []
	for x in betrug_folgen:
		if int(x["spieltag"]) > spieltag():
			rest.append(x)
			continue
		var p: Variant = _suche(bestand, x["fahrzeug"])
		var v: Variant = null
		for w in verkauft:
			if w["id"] == x["fahrzeug"]:
				v = w
				break
		if p != null and _blockiert(p) != "":
			var spaeter: Dictionary = x.duplicate(true)
			spaeter["spieltag"] = spieltag() + 1
			rest.append(spaeter)
			continue
		var tage := spieltag() - int(x["kauftag"])
		if x["muster"] == "wasserschaden":
			if p != null:
				p["fahrzeug"]["wasserschaden"] = true
			elif v != null:
				_buche(-KernRechnen.teile_gerundet(int(v["vk_cent"]) * int(r["wasserschaden_reklamation_promille"]), 1000))
				_ruf_aendern(int(r["wasserschaden_ruf"]), "wasserschaden", "wasserschaden_entdeckt")
			_schreibe("wasserschaden_entdeckt", {"fahrzeug": x["fahrzeug"], "hinweise": [], "tage_nach_kauf": tage})
		else:
			if p != null:
				bestand.erase(p)
			elif v != null:
				_buche(-int(v["vk_cent"]))
				_ruf_aendern(int(r["papiere_ruf"]), "papiere_gefaelscht", "papiere_gefaelscht_entdeckt")
			_schreibe("papiere_gefaelscht_entdeckt", {"fahrzeug": x["fahrzeug"], "merkmal": "fahndung", "vor_kauf": false})
			_schreibe("anzeige_erstattet", {"gegen": "verkaeufer", "sachverhalt": "hehlerei", "fahrzeug": x["fahrzeug"]})
	betrug_folgen = rest


func _pruefschritt(b: Dictionary) -> Dictionary:
	if not konfig.get("diagnose", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	var schritt := str(b.get("schritt", ""))
	var betrug: bool = konfig.get("betrugsmuster", false)
	var art: Variant = null
	if PRUEFSCHRITTE.has(schritt):
		art = PRUEFSCHRITTE[schritt]
	elif betrug and KernAusbauDaten.BETRUG["schritte"].has(schritt):
		art = KernAusbauDaten.BETRUG["schritte"][schritt]
	if art == null:
		return {"ok": false, "grund": "schritt_unbekannt"}
	if schritt in a.get("schritte", []):
		return {"ok": false, "grund": "schon_geprueft"}
	var werkstatt: Array = ["lackschichtmessung", "fehlerspeicher", "unterbodenpruefung"] if betrug \
		else ["lackschichtmessung", "fehlerspeicher"]
	if schritt in werkstatt and a["fahrzeug"]["einkaufsquelle"] in OHNE_WERKSTATT:
		return {"ok": false, "grund": "kein_zugriff"}
	if betrug and not schritt in KernAusbauDaten.BETRUG["regeln"]["vor_ort_schritte_ohne_besuch"] \
			and _fake_vor_ort(a, schritt):
		return {"ok": true, "zurueckgezogen": true, "befunde": [], "hinweise": [], "kosten_cent": 0}
	var kosten := KernKalkulation.cent(float(art["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if kosten != 0:
		_buche(-kosten)
	var r := _schritt_ausfuehren(a, schritt, art["treffer"])
	r["ok"] = true
	r["kosten_cent"] = kosten
	return r


func _schritt_ausfuehren(a: Dictionary, schritt: String, treffer: Dictionary) -> Dictionary:
	var nr := _nummer(a["id"])
	var deckt: Array = []
	for bt in treffer:
		if KernMarkt.gleichverteilt([seed, schritt, nr, bt]) * 100 < float(_mit_bonus(treffer[bt])):
			deckt.append(bt)
	var schritte: Array = (a.get("schritte", []) as Array).duplicate()
	schritte.append(schritt)
	a["schritte"] = schritte
	if not deckt.is_empty():
		a["geprueft_bauteile"] = _vereinige(a.get("geprueft_bauteile", []), deckt)
	var befunde: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in deckt and int(a["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
			befunde.append(bt)
	var vorher: Array = (a.get("betrug_erkannt", []) as Array).duplicate()
	var hinweise := _hinweise_suchen(a, schritt)
	_mangelhinweise_suchen(a, schritt)
	if schritt == "papierpruefung":
		_schreibe("papiere_geprueft", {"fahrzeug": a["id"], "dokumente": ["zb1", "zb2", "serviceheft", "hu_bericht"],
			"widersprueche": hinweise.size(), "dauer_minuten": int(PRUEFSCHRITTE[schritt]["minuten"])})
	elif schritt == "nachfrage_telefon":
		_schreibe("angebot_angefragt", {"angebot": a["id"], "frage": "halter_historie_besichtigung",
			"antwort_glaubwuerdig": hinweise.is_empty()})
	elif PRUEFSCHRITTE.has(schritt) or KernAusbauDaten.BETRUG["schritte"].has(schritt):
		var neu: Array = []
		for m in a.get("betrug_erkannt", []):
			if not m in vorher:
				neu.append(m)
		var sdef: Dictionary = PRUEFSCHRITTE[schritt] if PRUEFSCHRITTE.has(schritt) else KernAusbauDaten.BETRUG["schritte"][schritt]
		_schreibe("gegenprobe_durchgefuehrt", {"fahrzeug": a["id"], "muster": neu[0] if not neu.is_empty() else "keins",
			"mittel": schritt, "ergebnis": "nachgewiesen" if not neu.is_empty() else "unauffaellig",
			"kosten_eur": int(sdef["kosten_eur"])})
	return {"befunde": befunde, "hinweise": hinweise, "geprueft": _vereinige([], deckt)}


func routine_frei(routine: String) -> bool:
	if not PRUEFROUTINEN.has(routine) or not konfig.get("diagnose", false):
		return false
	var r: Dictionary = PRUEFROUTINEN[routine]
	return int(diagnose["besichtigungen"]) >= int(r["besichtigungen"]) and int(diagnose["stufe"]) >= int(r["stufe"])


func _pruefroutine(b: Dictionary) -> Dictionary:
	if not konfig.get("diagnose", false):
		return {"ok": false, "grund": "nicht_vorgesehen"}
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	if _fake_vor_ort(a, "pruefroutine"):
		return {"ok": true, "zurueckgezogen": true}
	var routine := str(b.get("routine", ""))
	if not PRUEFROUTINEN.has(routine):
		return {"ok": false, "grund": "routine_unbekannt"}
	if not routine_frei(routine):
		return {"ok": false, "grund": "routine_gesperrt"}
	if a.get("geprueft", false):
		return {"ok": false, "grund": "schon_geprueft"}
	var kasse_vorher := kasse_cent
	var schritte := 2
	var befunde: Array = (_pruefen({"angebot": a["id"]})["befunde"] as Array).duplicate()
	befunde.append_array(_schritt_ausfuehren(a, "kaltstart", KALTSTART_TREFFER)["befunde"])
	if routine == "haus":
		schritte = 4
		if not a.get("probefahrt", false) and not a["fahrzeug"]["einkaufsquelle"] in OHNE_PROBEFAHRT:
			befunde.append_array(_probefahrt({"angebot": a["id"]}).get("befunde", []))
		if not "papierpruefung" in a.get("schritte", []):
			befunde.append_array(_schritt_ausfuehren(a, "papierpruefung", {})["befunde"])
	var r: Dictionary = PRUEFROUTINEN[routine]
	var kosten := kasse_vorher - kasse_cent
	_schreibe("pruefroutine_angewendet", {"routine": r["id"], "fahrzeug": a["id"], "schritte": schritte,
		"dauer_minuten": KernRechnen.teile_gerundet(int(r["minuten"]) * (100 - int(r["zeitgewinn_prozent"])), 100),
		"kosten_eur": eur(kosten)})
	var sortiert: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if bt in befunde:
			sortiert.append(bt)
	return {"ok": true, "befunde": sortiert, "hinweise": (a.get("hinweise", []) as Array).duplicate(), "kosten_cent": kosten}


func _diagnose_kauf(a: Dictionary) -> void:
	var f: Dictionary = a["fahrzeug"]
	var maengel := 0
	var erkannt := 0
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(f["zustand"].get(bt, 2)) >= 3:
			maengel += 1
			if bt in a.get("geprueft_bauteile", []):
				erkannt += 1
	var offen := _muster_offen(a)
	var aufgedeckt: int = (a.get("betrug_erkannt", []) as Array).size()
	var fenster: Array = (diagnose["fenster"] as Array).duplicate()
	fenster.append([erkannt + aufgedeckt, maengel + aufgedeckt + offen.size()])
	diagnose["fenster"] = fenster.slice(maxi(0, fenster.size() - DIAGNOSE_FENSTER))
	diagnose["kaeufe"] = int(diagnose["kaeufe"]) + 1
	diagnose["serie"] = 0 if not offen.is_empty() else int(diagnose["serie"]) + 1
	var stufe := diagnose_stufe_moeglich()
	if stufe > int(diagnose["stufe"]):
		diagnose["stufe"] = stufe
		_schreibe("meisterschaftsstufe_erreicht", {"bereich": "diagnose", "stufe": stufe,
			"diagnosebonus": DIAGNOSEBONUS[stufe - 1]})


## Erkannt gegen vorhanden ueber die letzten 20 Kaeufe in Prozent; null ohne Maengel im Fenster.
func hinweisquote() -> Variant:
	var erkannt := 0
	var gesamt := 0
	for x in diagnose["fenster"]:
		erkannt += int(x[0])
		gesamt += int(x[1])
	return KernRechnen.teile_gerundet(erkannt * 100, gesamt) if gesamt > 0 else null


func diagnose_stufe_moeglich() -> int:
	var quote: Variant = hinweisquote()
	var stufe := 1
	for regel in DIAGNOSE_STUFEN:
		if int(diagnose["kaeufe"]) >= int(regel[1]) and quote != null and int(quote) >= int(regel[2]):
			stufe = int(regel[0])
	if stufe == 4 and int(diagnose["serie"]) >= DIAGNOSE_SERIE_STUFE5:
		stufe = 5
	return maxi(stufe, int(diagnose["stufe"]))


## Fuer Anzeige: Stufe, Bonus, Quote, Serie, Besichtigungen, freie Routinen. Nur lesen.
func diagnose_ansicht() -> Dictionary:
	var routinen: Array = []
	for r in PRUEFROUTINEN:
		if routine_frei(r):
			routinen.append(r)
	return {"stufe": int(diagnose["stufe"]), "bonus": DIAGNOSEBONUS[int(diagnose["stufe"]) - 1],
		"hinweisquote": hinweisquote(), "kaeufe": int(diagnose["kaeufe"]), "serie": int(diagnose["serie"]),
		"besichtigungen": int(diagnose["besichtigungen"]), "routinen": routinen}


func _kaufen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	var preis := int(b.get("preis_cent", 0))
	if preis < int(a["forderung_cent"]):
		return {"ok": false, "grund": "preis_zu_niedrig"}
	if preis > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if hof_voll():
		return {"ok": false, "grund": "hof_voll"}
	if konfig["wettbewerb"] and (a.get("pruefstufen", []) as Array).is_empty() and _schon_weg(a):
		angebote.erase(a)
		_schreibe("kauf_abgelehnt", {"angebot": a["id"], "grund": "schon_verkauft",
			"geforderter_preis_eur": eur(int(a["forderung_cent"]))})
		return {"ok": true, "gekauft": false, "grund": "schon_verkauft"}
	if a.get("betrug", "") == "fake_inserat_vorkasse":
		# K9: Zahlung ohne Besichtigung - das Geld ist weg, ein Auto gab es nie (vollstaendig vermeidbar)
		angebote.erase(a)
		_buche(-preis)
		_schreibe("vorkasse_verloren", {"angebot": a["id"], "betrag_eur": eur(preis), "anzeige_erstattet": true})
		return {"ok": true, "gekauft": false, "grund": "vorkasse_verloren"}
	angebote.erase(a)
	_buche(-preis)
	if konfig.get("diagnose", false):
		_diagnose_kauf(a)
	_wochenbuch["einkaeufe"] += 1
	zaehler["fahrzeug"] += 1
	var fid := "f%d" % zaehler["fahrzeug"]
	var f: Dictionary = a["fahrzeug"].duplicate(true)
	f["einkaufspreis_eur"] = preis / 100.0
	f["kanaele"] = konfig["kanaele"].duplicate()
	f["fotos"] = int(konfig["fotos"])
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	_ohne_inserat(f)
	bestand.append({"id": fid, "fahrzeug": f, "ek_cent": preis, "reparatur_cent": 0, "standkosten_cent": 0,
		"eingang_markttag": markttag, "inserat_cent": null, "angebot": a["id"], "_woche": 0})
	markt.melde_kauf(f["segment"], markttag)
	if a.get("betrug", "") in ["wasserschaden", "papiere_gefaelscht"] and not a["betrug"] in a.get("betrug_erkannt", []):
		_betrug_folge_planen(fid, a)
	var mw: int = a["marktwert_cent"]
	_schreibe("fahrzeug_gekauft", {"fahrzeug": fid, "verkaeufer": a["id"], "quelle": f["einkaufsquelle"],
		"kaufpreis_eur": eur(preis), "marktwert_eur": eur(mw),
		"abschlag_prozent": KernRechnen.teile_gerundet((mw - preis) * 10000, mw) if mw != 0 else 0,
		"tag": spieltag()})
	if a.has("schaetzung_cent"):
		var sch := int(a["schaetzung_cent"])
		bestand[-1]["schaetzung_cent"] = sch
		_schreibe("wertschaetzung_aufgeloest", {"fahrzeug": fid, "geschaetzter_wert_eur": eur(sch), "marktwert_eur": eur(mw),
			"abweichung_prozent": KernRechnen.teile_gerundet((sch - mw) * 100, mw) if mw != 0 else 0})
	return {"ok": true, "fahrzeug": fid}


func _ablehnen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	angebote.erase(a)
	_schreibe("kauf_abgelehnt", {"angebot": a["id"], "grund": "nicht_interessant",
		"geforderter_preis_eur": eur(int(a["forderung_cent"]))})
	return {"ok": true}


func _schaetzen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	var wert := int(b.get("wert_cent", 0))
	if wert <= 0:
		return {"ok": false, "grund": "wert_ungueltig"}
	a["schaetzung_cent"] = wert
	var stufe := pruefstufe(a)
	_schreibe("wertschaetzung_abgegeben", {"fahrzeug": a["id"], "geschaetzter_wert_eur": eur(wert),
		"pruefstufe": stufe})
	return {"ok": true}


# ------------------------------------------------------------------ Anzeige-Hilfen (nur lesen, 03 Abschnitt 4)
## Spiegel von spiel_ref.Spiel.angebot_info: Grenzpreis, ein Risiko, Anzeigentext, Wegzeit.
func angebot_info(aid: String) -> Dictionary:
	var a: Variant = _suche(angebote, aid)
	if a == null:
		return {}
	var f: Dictionary = a["fahrzeug"]
	var nr := _nummer(a["id"])
	var grenze: float = KernKalkulation.max_einkaufspreis(f, _tag(), markt, standardmarkt, modell, kanon,
		{"aufbereitung": "standard"})["max_einkaufspreis_eur"]
	var mw := int(a["marktwert_cent"])
	var forderung := int(a["forderung_cent"])
	var je_monat := int(modell["zeit"]["markttage_je_marktmonat"])
	var intervall := int(modell["hu"]["intervall_monate"]) * je_monat
	var hu_monate := maxi(0, intervall - int(f["hu_markttage_seit"])) / je_monat
	var risiko: Variant = null
	var hu_weg: bool = not f["hu_gueltig"] or f["hu_ueberfaellig"]
	if hu_weg or hu_monate <= 3:
		risiko = {"art": "hu", "monate": 0 if hu_weg else hu_monate}
	elif mw != 0 and forderung * 100 < mw * 70:
		risiko = {"art": "preis"}
	elif f["einkaufsquelle"] == "import":
		risiko = {"art": "fern"}
	var kandidaten: Array = []
	if KernBewertung.zustandsstufe_gesamt(f) >= 4:
		kandidaten.append("bastlerfahrzeug")
	if f["scheckheft"]:
		kandidaten.append("scheckheftgepflegt")
	if f["unfall"] != "keine" and not f["unfall_offengelegt"]:
		kandidaten.append("unfallfrei_laut_vorbesitzer")
	if mw != 0 and forderung * 100 < mw * 70:
		kandidaten.append("preis_weit_unter_markt")
	if not f["hu_gueltig"]:
		kandidaten.append("tuev_kein_problem")
	if float(f["alter_jahre"]) >= 25:
		kandidaten.append("liebhaberfahrzeug")
	var neutral := ["gekauft_wie_gesehen", "vb_festpreis", "laeuft_einwandfrei", "km_laut_tacho"]
	var fueller: String = neutral[int(KernMarkt.gleichverteilt([seed, "anzeige", nr]) * neutral.size()) % neutral.size()]
	var floskeln: Array = kandidaten.slice(0, 2)
	if not fueller in kandidaten:
		floskeln.append(fueller)
	var wegzeit := _wegzeit(a)
	return {"angebot": a["id"], "grenze_cent": KernKalkulation.cent(grenze), "marktwert_cent": mw, "forderung_cent": forderung,
		"risiko": risiko, "floskeln": floskeln, "wegzeit_minuten": wegzeit, "quelle": f["einkaufsquelle"]}


## Der eine Satz zur naechsten Pruefstufe (K9 Abschnitt 9.3, inspektion.pruefgrenze): die naechste Stufe mit
## Kosten nach der aktuellen; sie lohnt, wenn (Schaetzfehler vorher - nachher) * Marktwert > Kosten.
static func naechste_pruefstufe(insp: Dictionary, marktwert_cent: int, aktuelle: String) -> Dictionary:
	var g: Dictionary = insp.get("pruefgrenze", {})
	var folge: Array = g.get("stufenfolge", [])
	var i := folge.find(aktuelle)
	if i < 0:
		return {}
	for st in folge.slice(i + 1):
		var kosten := float(g["kosten_je_stufe_eur"].get(st, 0))
		var gewinn := float(g["schaetzfehler_je_stufe"][aktuelle]) - float(g["schaetzfehler_je_stufe"][st])
		if kosten > 0 and gewinn > 0:
			return {"stufe": st, "kosten_cent": KernKalkulation.cent(kosten), "schwelle_cent": KernKalkulation.cent(kosten / gewinn),
				"lohnt": marktwert_cent / 100.0 * gewinn > kosten}
	return {}


## Was der Gespraechsbildschirm zeigt (03 Abschnitt 4.4), Spiegel von spiel_ref.Spiel.gespraech_ansicht.
const ALLE_BELEGE := ["ausstattungsvergleich", "bewertungsblatt", "historie", "kalkulationsblatt", "lackmessung",
	"profilmessung", "standzeitnachweis", "scheckheft", "hu_berichte", "gutachten", "werkstattrechnungen"]


func gespraech_ansicht(gid: String) -> Dictionary:
	var g: Variant = gespraech(gid)
	if g == null:
		return {}
	var s: KernGespraech = g["spiel"]
	var lage: Dictionary = g["lage"]
	var k: Dictionary = lage["kunde"]
	var stimmung_id := stimmung(s)
	var breite := 0.08 if s.bedarf_ermittelt else 0.25
	var runde := func(eur_wert: float) -> int: return int(floorf(eur_wert / 100.0 + 0.5)) * 10000
	var zugabe := s.naechste_zugabe()
	var preis := KernKalkulation.cent(s.preis)
	var z := auszeichnung(g["fahrzeug"], preis)
	var belege: Array = []
	for b in ALLE_BELEGE:
		belege.append({"id": b, "vorhanden": lage["belege_vorhanden"].has(b)})
	return {"verhandlung": gid, "status": g["status"], "typ": k["typ"] if s.bedarf_ermittelt else "",
		"leitfeld": k["leitfeld"] if s.bedarf_ermittelt else "", "stimmung": stimmung_id, "geduld": s.geduld,
		"geduld_start": int(k["geduld"]), "vertrauen": s.vertrauen,
		"budget_von_cent": runde.call(float(k["budget_eur"]) * (1.0 - breite)),
		"budget_bis_cent": runde.call(float(k["budget_eur"]) * (1.0 + breite)),
		"einwaende_offen": s.offen.duplicate(), "bedarf_ermittelt": s.bedarf_ermittelt, "belege": belege,
		"naechste_zugabe": {"id": zugabe[0], "aufwand_cent": KernKalkulation.cent(zugabe[1])} if not zugabe.is_empty() else null,
		"preis_cent": preis, "angebot_cent": KernKalkulation.cent(float(g["angebot"])) if g["angebot"] != null else null,
		"untergrenze_cent": KernKalkulation.cent(lage["untergrenze_eur"]),
		"spanne_cent": int(z.get("spanne_cent", 0)),
		"bleibt_cent": int(z.get("bleibt_cent", 0)) - KernKalkulation.cent(s.zugestaendnis_aufwand) if not z.is_empty() else 0}


## Kosten und Dauer eines Auftrags VOR der Entscheidung (03 Abschnitt 4.5, K10).
func werkstatt_angebot(fid: String, bauteil: String, qualitaet: String = "standard") -> Dictionary:
	var p: Variant = _suche(bestand, fid)
	if p == null or not KernBewertung.STANDARDZUSTAND.has(bauteil) or not modell["reparatur"]["qualitaetsfaktor"].has(qualitaet):
		return {}
	var r := KernBewertung.reparaturkosten(p["fahrzeug"], bauteil, qualitaet, "eigene_werkstatt", null, modell, kanon)
	return {"kosten_cent": KernKalkulation.cent(r["gesamt_eur"]), "stunden": maxi(1, ceili(r["stunden"])),
		"markttage": maxi(1, ceili(r["dauer_markttage"])), "stufe_nachher": int(r["stufe_nachher"])}


## Die zwei Ebenen beim Auszeichnen (V8), Spiegel von spiel_ref.Spiel.auszeichnung.
func auszeichnung(fid: String, preis_cent: int) -> Dictionary:
	var p: Variant = _suche(bestand, fid)
	if p == null or preis_cent <= 0:
		return {}
	var f: Dictionary = p["fahrzeug"]
	var tag := _tag()
	var bewertung := KernBewertung.marktwert(f, tag, markt, modell, kanon)
	var niveau: float = bewertung["inseratsniveau_eur"]
	var vk := preis_cent / 100.0
	var steuer := KernKalkulation.cent(KernKalkulation.differenzbesteuerung(int(p["ek_cent"]) / 100.0, vk, modell)["umsatzsteuer_eur"])
	var satz := _standort_satz(p, KernKalkulation.cent(KernKalkulation.standkosten(1, f, bewertung["marktwert_eur"], modell, kanon)["satz_eur_je_markttag"]))
	var ziel := int(modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"])
	var rest_tage := maxi(0, ziel - (markttag - int(p["eingang_markttag"])))
	var standkosten := int(p["standkosten_cent"]) + satz * rest_tage
	var gewaehr := KernKalkulation.cent(KernKalkulation.gewaehrleistungsrisiko(f, vk, true, modell)["ruecklage_eur"])
	var spanne := preis_cent - int(p["ek_cent"])
	var schwellen := {}
	for s in modell["preislabel"]["schwellen"]:
		schwellen[s["id"]] = s["bis_abweichung"]
	return {"preis_cent": preis_cent, "spanne_cent": spanne, "reparatur_cent": int(p["reparatur_cent"]),
		"steuer_cent": steuer, "standkosten_cent": standkosten, "gewaehrleistung_cent": gewaehr,
		"bleibt_cent": spanne - int(p["reparatur_cent"]) - steuer - standkosten - gewaehr,
		"label": KernHandel.preislabel(vk, niveau, modell)["label"], "niveau_cent": KernKalkulation.cent(niveau),
		"markt_von_cent": KernKalkulation.cent(niveau * (1.0 + float(schwellen["guter_preis"]))),
		"markt_bis_cent": KernKalkulation.cent(niveau * (1.0 + float(schwellen["fairer_preis"]))), "satz_cent": satz}


func _reparieren(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var bauteil: String = str(b.get("bauteil", ""))
	if not KernBewertung.STANDARDZUSTAND.has(bauteil):
		return {"ok": false, "grund": "bauteil_unbekannt"}
	if p.has("standort"):
		return {"ok": false, "grund": "nicht_am_hof"}
	if p.has("aufbereitung_auftrag"):
		return {"ok": false, "grund": "in_arbeit"}
	if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= 2:
		return {"ok": false, "grund": "nicht_noetig"}
	for w in werkstatt:
		if w["fahrzeug"] == p["id"] and w["bauteil"] == bauteil:
			return {"ok": false, "grund": "schon_beauftragt"}
	var qualitaet := str(b.get("qualitaet", "standard"))
	if not modell["reparatur"]["qualitaetsfaktor"].has(qualitaet):
		return {"ok": false, "grund": "qualitaet_unbekannt"}
	if qualitaet == "notloesung" and bauteil in modell["zustand"]["technikbauteile"] and konfig.get("mitarbeiter", false) \
			and (personal["stellen"] as Array).any(func(m): return m["rolle"] in ["mechaniker", "werkstattmeister"]):
		personal["pfusch"] = int(personal["pfusch"]) + 1  # K10: angeordneter Pfusch kostet die Handwerker Stimmung
	var r := KernBewertung.reparaturkosten(p["fahrzeug"], bauteil, qualitaet, "eigene_werkstatt", null, modell, kanon)
	var kosten := KernKalkulation.cent(r["gesamt_eur"])
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] += kosten
	zaehler["auftrag"] += 1
	var wid := "w%d" % zaehler["auftrag"]
	var stunden := maxi(1, ceili(r["stunden"]))
	var auftrag := {"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": kosten,
		"rest_markttage": maxi(1, ceili(r["dauer_markttage"])), "stunden": stunden}
	if qualitaet != "standard":
		auftrag["qualitaet"] = qualitaet
	werkstatt.append(auftrag)
	_schreibe("werkstattauftrag_erstellt", {"auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil,
		"qualitaetsstufe": qualitaet, "kosten_geplant_eur": eur(kosten), "dauer_geplant_stunden": stunden})
	_werkstatt_begonnen(wid)
	return {"ok": true, "auftrag": wid}


func _inserieren(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var preis := int(b.get("preis_cent", 0))
	if preis <= 0:
		return {"ok": false, "grund": "preis_ungueltig"}
	if p.has("lager"):
		return {"ok": false, "grund": "eingelagert"}  # K1 winterlager: kein Verkauf aus dem Lager
	p["inserat_cent"] = preis
	var niveau: float = KernBewertung.marktwert(p["fahrzeug"], _tag(), markt, modell, kanon)["inseratsniveau_eur"]
	_schreibe("fahrzeug_inseriert", {"fahrzeug": p["id"], "preis_eur": eur(preis), "kanal": konfig["kanal"],
		"preislabel": KernHandel.preislabel(preis / 100.0, niveau, modell)["label"], "markttag": markttag})
	return {"ok": true}


# ------------------------------------------------------------------ Schritt
func schritt() -> Array:
	var vorher := protokoll.ereignisse.size()
	markttag += 1
	var neuer_spieltag := markttag % faktor == 0
	if neuer_spieltag:
		uhr_minuten = int(TAGESUHR["beginn"])
	# 1. zeit
	if neuer_spieltag:
		_tag_abschliessen(spieltag() - 1)
		if not quests.is_empty() and (spieltag() - 1) % 7 == 0:
			_woche_abschliessen((spieltag() - 1) / 7)
		if not quests.is_empty() and (spieltag() - 1) % 84 == 0:
			_quartal_abschliessen((spieltag() - 1) / 84)
		if not quests.is_empty() and konfig.get("nebenquest_ereignisse", false):
			_buchhaltung_tag(spieltag() - 1)
		_schreibe("marktzeit_fortgeschritten", {"tag": spieltag(), "markttage": faktor, "faktor": faktor})
	var tag := _tag()
	var laufend := 0
	# 2. Fixkosten des Betriebs (V8)
	if konfig["fixkosten"]:
		var fix := fixkosten_je_markttag_cent()
		_buche(-fix)
		laufend += fix
	# 2b. Kreditzinsen (nur mit Kredit der Regionalbank)
	_kredit_zinsen()
	# 2c. Pacht, Grundsteuer und Bewertung (AP28)
	if konfig.get("immobilien", false):
		_immobilien_tag()
	# 2d. Hofleitung der Zweigbetriebe je Marktmonat (AP29)
	if konfig.get("zweigbetriebe", false) and not konfig.get("mitarbeiter", false):
		_zweig_monat()  # mit Mitarbeitern zahlt die Lohnabrechnung die Hofleitung
	# 2f. Inseratsgebuehren und Werbung je Marktmonat (AP32)
	if konfig.get("inserate", false):
		_inserate_tag()
	# 2g. Markenvertrag: Gebuehr, Kontingent, Quartalsziel (AP36)
	if konfig.get("markenvertrag", false):
		_marke_tag()
	# 2h. Winterlager in Spielzeit und Meldungen zu Marktwellen, je Spieltag (AP37)
	if neuer_spieltag and konfig.get("saisonplanung", false):
		_lager_tag()
		_marktwellen_tag()
	# 2i. Spaete Folgen uebersehener Betrugsmuster (AP39)
	if neuer_spieltag and konfig.get("betrugsmuster", false):
		_betrug_tag()
	# 2j. Nebenquests: anbieten, Schritte, Abschluss, Fristen (AP41)
	if neuer_spieltag and konfig.get("nebenquests", false) and not quests.is_empty():
		_nebenquests_tag()
	# 2e. Mitarbeiter: Lohntage, Einarbeitung, Abgang, Lohn und Stimmung je Marktmonat (AP30)
	if konfig.get("mitarbeiter", false):
		_personal_tag()
	# 3. bestand: Standkosten (eingelagerte zahlen Lagerkosten in Spielzeit, AP37)
	for p in _nach_nummer(bestand):
		if p.has("lager"):
			continue
		var wert: float = KernBewertung.marktwert(p["fahrzeug"], tag, markt, modell, kanon)["marktwert_eur"]
		var satz := _standort_satz(p, KernKalkulation.cent(KernKalkulation.standkosten(1, p["fahrzeug"], wert, modell, kanon)["satz_eur_je_markttag"]))
		_buche(-satz)
		laufend += satz
		p["standkosten_cent"] += satz
		p["_woche"] += satz
		if neuer_spieltag:
			var tage := mini(faktor, markttag - int(p["eingang_markttag"]))
			_schreibe("standkosten_verbucht", {"fahrzeug": p["id"], "markttage": tage,
				"satz_eur": eur(KernRechnen.teile_gerundet(p["_woche"], tage)), "betrag_eur": eur(p["_woche"])})
			p["_woche"] = 0
	# 4. werkstatt; mit Bau-Engine arbeitet je Hebebuehne ein Auftrag (AP26)
	var buehnen: int = ausbau_summe("hebebuehnen") if konfig.get("ausbau", false) else -1
	if konfig.get("mitarbeiter", false):
		_werkstatt_mit_personal(buehnen)
	else:
		var n := 0
		for w in _nach_nummer(werkstatt):
			if buehnen >= 0 and n >= buehnen:
				break
			n += 1
			w["rest_markttage"] -= 1
			if w["rest_markttage"] <= 0:
				_werkstatt_fertig(w)
	# 4b. Baustellen, je Spieltag (AP26)
	if neuer_spieltag and konfig.get("ausbau", false):
		_ausbau_tag()
	# 4c. Bau eines Zweigbetriebs, je Spieltag (AP29)
	if neuer_spieltag and konfig.get("zweigbetriebe", false):
		_zweig_tag()
	# 4d. Eigene Autohaeuser und Standort-Ausbau, je Spieltag (AP48)
	if neuer_spieltag and konfig.get("standortbau", false):
		_standortbau_tag()
	# 4a. Aufbereitung, nach Fahrzeugnummer
	for p in _nach_nummer(bestand):
		if p.has("aufbereitung_auftrag"):
			p["aufbereitung_auftrag"]["rest"] = int(p["aufbereitung_auftrag"]["rest"]) - 1
			if int(p["aufbereitung_auftrag"]["rest"]) <= 0:
				_aufbereitung_fertig(p)
	# 4b. gutachten
	for g in gutachten.duplicate():
		g["rest"] -= 1
		if g["rest"] <= 0:
			gutachten.erase(g)
			_gutachten_fertig(g["fahrzeug"])
	# 4b1. Pruefauftraege an Angeboten, in Listenreihenfolge
	for a in angebote.duplicate():
		if a.has("pruefauftrag"):
			a["pruefauftrag"]["rest"] = int(a["pruefauftrag"]["rest"]) - 1
			if int(a["pruefauftrag"]["rest"]) <= 0:
				_pruefauftrag_fertig(a)
	# 4b2. laufende Zertifizierung
	if pruefung != null:
		pruefung["rest"] = int(pruefung["rest"]) - 1
		if int(pruefung["rest"]) <= 0:
			_zertifizierung_fertig()
	# 4c. reklamationen, die heute faellig werden
	for r in reklamationen:
		if r["status"] == "geplant" and int(r["faellig_markttag"]) <= markttag:
			r["status"] = "offen"
			if r.get("grund", "") == "taeuschung":
				_ruf_aendern(RUF_RUECKABWICKLUNG, "rueckabwicklung", "reklamation_eingegangen")
			_schreibe("reklamation_eingegangen", {"reklamation": r["id"], "fahrzeug": r["fahrzeug"], "kunde": r["kunde"],
				"grund": r.get("grund", "batterie"), "tage_nach_verkauf": (markttag - int(r["verkauf_markttag"])) / faktor,
				"forderung_eur": eur(r["forderung_cent"])})
	# 5. angebote
	if neuer_spieltag:
		_neue_angebote()
		if konfig.get("kundenwerkstatt", false):  # Anfragen der Kunden (AP34)
			_kundenanfragen_tag()
		if konfig.get("rivalen", false):  # Rivalen handeln nach den neuen Angeboten (AP38)
			_rivalen_tag()
		if konfig.get("einkauf", false):  # Pakete und Einkaeufer (AP33)
			_pakete_tag()
			if konfig.get("mitarbeiter", false):
				_einkaeufer_tag()
	# 6. kunden
	for g in gespraeche.duplicate():
		if g["status"] == "offen" and markttag >= int(g["ablauf_markttag"]):
			_gespraech_ende(g, "kunde_abgesprungen", "keine_zeit")
	var in_werkstatt := {}
	for w in werkstatt:
		in_werkstatt[w["fahrzeug"]] = true
	for p in _nach_nummer(bestand):
		if p["inserat_cent"] == null or in_werkstatt.has(p["id"]) or p.has("gespraech") or p.has("aufbereitung_auftrag"):
			continue
		if konfig.get("ruhetag", false) and ist_ruhetag():
			break  # sonntags kommt kein Kunde
		var chance: float
		if ruf_kaeufer != 0:
			chance = KernHandel.verkaufswahrscheinlichkeit(p["fahrzeug"], p["inserat_cent"] / 100.0, tag,
				markt, modell, kanon, reputationsfaktor())["p"]
		else:
			chance = KernHandel.verkaufswahrscheinlichkeit(p["fahrzeug"], p["inserat_cent"] / 100.0, tag,
				markt, modell, kanon)["p"]
		if konfig.get("ruhetag", false):
			chance = chance * 7.0 / 6.0
		if p.has("standort"):  # Zweigbetrieb: eigene Nachfrage statt Kundenstrom des Hofs (AP29)
			var st: Dictionary = _standort(p["standort"])
			chance = chance * int(st["nachfrage_promille"]) / 1000.0
			if p["fahrzeug"]["segment"] in st["schwerpunkt"]:
				chance = chance * SCHWERPUNKT_PROMILLE / 1000.0
		else:
			if konfig.get("ausbau", false) and ausbau_summe("kundenstrom_prozent") != 0:
				chance = chance * (100 + ausbau_summe("kundenstrom_prozent")) / 100.0
			if konfig.get("mitarbeiter", false) and verkaeufer_promille() != 0:
				chance = chance * (1000 + verkaeufer_promille()) / 1000.0
		if konfig.get("verkaufsprodukte", false) and verkaufsplus["bank"]:
			chance = chance * int(BANK["nachfrage_promille"]) / 1000.0
		if konfig.get("inserate", false):
			if p.get("fotos", "") == "profi":
				chance = chance * PROFI_PROMILLE / 1000.0
			if int(werbung["stufe"]) != 0:
				chance = chance * (1000 + int(WERBUNG[int(werbung["stufe"])]["promille"])) / 1000.0
		if konfig.get("markenvertrag", false) and marke["vertrag"] == p["fahrzeug"]["marke"]:
			chance = chance * int(MARKENVERTRAG["markenvertrauen_promille"]) / 1000.0
		if konfig.get("rivalen", false) and rivalen_promille(p["fahrzeug"]["segment"]) != 1000:
			chance = chance * rivalen_promille(p["fahrzeug"]["segment"]) / 1000.0
		if KernZufall.zufall(seed, "kunden", p["id"], markttag, 0) >= chance:
			continue
		if konfig["verkaufsgespraech"] == "spieler" and not verhandlung.is_empty():
			_gespraech_beginnen(p)
			continue
		_verkaufe(p)
	# 7b. Ruf erholt sich langsam Richtung neutral
	if neuer_spieltag and ruf_kaeufer != 0 and (spieltag() - 1) % RUF_ERHOLUNG_SPIELTAGE == 0:
		_ruf_aendern(1 if ruf_kaeufer < 0 else -1, "zeit", "marktzeit_fortgeschritten")
	# 7c. Haendlerrang (AP35)
	if neuer_spieltag and konfig.get("rangaufstieg", false):
		_rang_pruefen()
	# 8. finanzen: Fruehwarnung, einmal je Spieltag
	if neuer_spieltag and laufend > 0:
		var schwelle := laufend * int(konfig["warnschwelle_markttage"])
		if kasse_cent < schwelle:
			# Bei negativer Kasse wird daraus 0 - darum gleich zu Pythons // (rundet anders).
			_schreibe("liquiditaetswarnung", {"liquiditaet_eur": eur(kasse_cent), "schwelle_eur": eur(schwelle),
				"tage_bis_zahlungsunfaehigkeit": maxi(0, kasse_cent / laufend),
				"vorschlaege": ["preise_senken", "an_grosshandel_abgeben", "einkauf_pausieren"]})
	var grenze := int(float(modell["finanzierung"]["zahlungsunfaehig_wenn_liquiditaet_unter"]) * 100)
	if neuer_spieltag and konfig["zahlungsunfaehigkeit"] and not pleite and kasse_cent < grenze:
		pleite = true
		_schreibe("zahlungsunfaehigkeit_eingetreten", {"liquiditaet_eur": eur(kasse_cent),
			"offene_forderungen_eur": eur(-kasse_cent), "tag": spieltag()})
	# 9. geschichte
	if not quests.is_empty():
		var k3: Variant = kapitel.get(3)
		if k3 != null and not rivale_preiskampf and spieltag() >= int(k3["begonnen"]) + 3:
			rivale_preiskampf = true
			_schreibe("rivale_aufgetreten", {"person": "vera_halm", "anlass": "preiskampf", "fahrzeug": "",
				"wirkung": "kleinwagen_kompakte_minus_6_prozent"})
		_pruefe_geschichte()
	return protokoll.ereignisse.slice(vorher)



func _verkaufe(p: Dictionary, vk: int = -1) -> void:
	var f: Dictionary = p["fahrzeug"]
	var markttage := markttag - int(p["eingang_markttag"])
	if vk < 0:
		var nachlass := KernHandel.verhandlungsnachlass(KernZufall.zufall(seed, "kunden", p["id"], markttag, 1),
			markttage, konfig["kundentyp"], modell)
		vk = KernKalkulation.cent(p["inserat_cent"] / 100.0 * (1.0 - nachlass))
	var steuer := KernKalkulation.cent(KernKalkulation.differenzbesteuerung(p["ek_cent"] / 100.0, vk / 100.0, modell)["umsatzsteuer_eur"])
	var ruecklage := KernKalkulation.cent(KernKalkulation.gewaehrleistungsrisiko(f, vk / 100.0, true, modell)["ruecklage_eur"])
	_buche(vk)
	_quartalsbuch["umsatz"] += vk
	_wochenbuch["verkaeufe"] += 1
	_buche(-steuer)
	_buche(-ruecklage)
	zaehler["kunde"] += 1
	var kid := "k%d" % zaehler["kunde"]
	var rohertrag: int = vk - int(p["ek_cent"]) - int(p["reparatur_cent"])
	var bleibt: int = rohertrag - steuer - int(p["standkosten_cent"]) - ruecklage
	if konfig.get("mitarbeiter", false) and not p.has("standort"):
		_provision(p, rohertrag)
	bestand.erase(p)
	markt.melde_verkauf(f["segment"], f["region"], markttag)
	if not quests.is_empty() and kapitel.has(3) and not reklamationen.any(func(r): return r.get("grund", "batterie") == "batterie"):
		reklamationen.append({"id": "r1", "fahrzeug": p["id"], "kunde": "k%d" % zaehler["kunde"],
			"verkauf_markttag": markttag, "faellig_markttag": markttag + 7 * faktor,
			"forderung_cent": ruecklage, "status": "geplant"})
	verkauft.append({"id": p["id"], "kunde": kid, "vk_cent": vk, "ek_cent": p["ek_cent"],
		"reparatur_cent": p["reparatur_cent"], "standkosten_cent": p["standkosten_cent"], "steuer_cent": steuer,
		"ruecklage_cent": ruecklage, "rohertrag_cent": rohertrag, "bleibt_uebrig_cent": bleibt, "markttage": markttage})
	_schreibe("fahrzeug_verkauft", {"fahrzeug": p["id"], "kunde": kid, "verkaufspreis_eur": eur(vk),
		"einkaufspreis_eur": eur(p["ek_cent"]), "standtage": (markttage + faktor - 1) / faktor, "markttage": markttage,
		"rohertrag_eur": eur(rohertrag), "differenzbesteuerung": true, "kanal": konfig["kanal"]})
	if konfig.get("verkaufsprodukte", false):
		_verkaufsplus_abschluss(p, kid)
	if konfig.get("markenvertrag", false):
		_marke_verkauf(p, vk)
	if konfig.get("sammlungen", false):
		_album_verkauf(p)


## AP55, Spiegel von spiel_ref._albumfeld.
func _albumfeld(album: Dictionary, f: Dictionary) -> String:
	if album["quelle"] == "baujahrzehnt":
		var jahr := int(float(int(quests.get("referenzjahr", 2026))) - float(f["alter_jahre"]))
		return "jahrzehnt_%d" % (jahr / 10 * 10)
	return str(f.get(album["quelle"], ""))


## AP55: gefuellte Albumfelder je Achse aus dem Protokoll (nur lesen).
func album_gefuellt() -> Dictionary:
	var aus := {}
	for e in protokoll.ereignisse:
		if e["id"] == "albumfeld_gefuellt":
			if not aus.has(e["parameter"]["achse"]):
				aus[e["parameter"]["achse"]] = []
			aus[e["parameter"]["achse"]].append(e["parameter"]["feld"])
	return aus


## AP55, Spiegel von spiel_ref._album_verkauf.
func _album_verkauf(p: Dictionary) -> void:
	if _alben == null:
		_alben = album_gefuellt()
	for album in KernAusbauDaten.ALBEN:
		var feld := _albumfeld(album, p["fahrzeug"])
		if not _alben.has(album["achse"]):
			_alben[album["achse"]] = []
		var voll: Array = _alben[album["achse"]]
		if not feld in album["felder"] or feld in voll:
			continue
		voll.append(feld)
		_schreibe("albumfeld_gefuellt", {"achse": album["achse"], "feld": feld, "fahrzeug": p["id"], "tag": spieltag()})
		if voll.size() == (album["felder"] as Array).size():
			_schreibe("albumset_abgeschlossen", {"achse": album["achse"], "felder": voll.size(), "belohnung": "dekoration"})


## AP55, Spiegel von spiel_ref.sammlungen_ansicht.
func sammlungen_ansicht() -> Array:
	var voll := album_gefuellt()
	var aus: Array = []
	for a in KernAusbauDaten.ALBEN:
		var gefuellt: Array = []
		for x in a["felder"]:
			if x in voll.get(a["achse"], []):
				gefuellt.append(x)
		aus.append({"id": a["id"], "achse": a["achse"], "felder": a["felder"], "gefuellt": gefuellt})
	return aus


func _tag_abschliessen(tag_nr: int) -> void:
	var ein: int = _tagesbuch["einnahmen"]
	var aus: int = _tagesbuch["ausgaben"]
	protokoll.schreibe(tag_nr, markttag, "tag_abgeschlossen", {"tag": tag_nr, "einnahmen_eur": eur(ein),
		"ausgaben_eur": eur(aus), "ergebnis_eur": eur(ein - aus), "liquiditaet_eur": eur(kasse_cent)})
	_tagesbuch = {"einnahmen": 0, "ausgaben": 0}


# ------------------------------------------------------------------ Geschichte (K4)
func _hof_uebernehmen() -> void:
	var tag := _tag()
	var ids: Array = []
	for g in quests["geerbte_fahrzeuge"]:
		var werte: Dictionary = g["fahrzeug"].duplicate(true)
		var zustand: Dictionary = KernBewertung.STANDARDZUSTAND.duplicate()
		for bt in werte.get("zustand", {}):
			zustand[bt] = werte["zustand"][bt]
		werte["zustand"] = zustand
		werte["alter_jahre"] = float(int(quests["referenzjahr"]) - int(g["baujahr"]))
		werte["region"] = konfig["region"]
		werte["einkaufsquelle"] = "nachlass"
		werte["kanaele"] = konfig["kanaele"].duplicate()
		werte["fotos"] = int(konfig["fotos"])
		werte["historie_offengelegt"] = true
		werte["beschreibung_vollstaendig"] = true
		var f := KernBewertung.fahrzeug(werte)
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		zaehler["fahrzeug"] += 1
		var fid := "f%d" % zaehler["fahrzeug"]
		ids.append(fid)
		bestand.append({"id": fid, "fahrzeug": f, "ek_cent": KernKalkulation.cent(mw * 0.75), "reparatur_cent": 0,
			"standkosten_cent": 0, "eingang_markttag": markttag, "inserat_cent": null, "angebot": "", "_woche": 0,
			"geerbt": g["id"]})
	_schreibe("hof_uebernommen", {"hof": "autohaus_dornegg", "stellplaetze": 7, "hebebuehnen": 1,
		"geerbte_fahrzeuge": ids, "altlasten": ["vorgang_teichmann"]})


func _geerbt(wagen: String) -> Variant:
	for p in bestand:
		if p.get("geerbt", "") == wagen:
			return p
	return null


## Pruefung zum Geprueften Haus (K4 Akt 5, Vorschlag Claude). Spiegel von spiel_ref.Spiel._zertifizierung.
func _zertifizierung(b: Dictionary) -> Dictionary:
	var z: Variant = b.get("zertifikat")
	if z != "geprueftes_haus":
		return {"ok": false, "grund": "zertifikat_unbekannt"}
	if not kapitel.has(5):
		return {"ok": false, "grund": "noch_nicht_moeglich"}
	if z in zertifikate:
		return {"ok": false, "grund": "schon_erworben"}
	if pruefung != null:
		return {"ok": false, "grund": "pruefung_laeuft"}
	var kosten := int(konfig["zertifizierung_kosten_cent"])
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	pruefung = {"zertifikat": z, "rest": int(konfig["zertifizierung_dauer_spieltage"]) * faktor, "kosten_cent": kosten}
	return {"ok": true}


## Was die Innung heute bemaengeln wuerde - Qualitaet statt Zaehler (K7 zertifikate).
func pruefungsmaengel() -> Array:
	var maengel: Array = []
	if taeuschungen > 0:
		maengel.append("taeuschung_im_verkauf")
	for r in reklamationen:
		if r["status"] == "offen":
			maengel.append("reklamation_offen")
			break
	for p in bestand:
		if not p.get("papiere_geprueft", false) and markttag - int(p["eingang_markttag"]) >= 7 * faktor:
			maengel.append("papiere_ungeprueft")
			break
	if verkauft.is_empty():
		maengel.append("keine_verkaeufe")
	else:
		var summe := 0
		for v in verkauft:
			summe += int(v["markttage"])
		if summe > int(konfig["zertifizierung_max_standtage"]) * verkauft.size():
			maengel.append("standzeit_zu_lang")
	return maengel


func _zertifizierung_fertig() -> void:
	var pr: Dictionary = pruefung
	pruefung = null
	var maengel := pruefungsmaengel()
	_schreibe("zertifizierung_geprueft", {"zertifikat": pr["zertifikat"], "bestanden": maengel.is_empty(), "maengel": maengel})
	if maengel.is_empty():
		zertifikate.append(pr["zertifikat"])
		_schreibe("zertifikat_erworben", {"zertifikat": pr["zertifikat"],
			"nachweise": ["offenlegung", "reklamationen", "papiere", "standzeit"], "kosten_eur": eur(int(pr["kosten_cent"]))})


func _papiere_pruefen(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	if p.get("papiere_geprueft", false):
		return {"ok": false, "grund": "schon_geprueft"}
	p["papiere_geprueft"] = true
	var luecken := int(p["fahrzeug"].get("historienluecken", 0))
	_schreibe("papiere_geprueft", {"fahrzeug": p["id"], "dokumente": ["zulassung", "serviceheft", "hu_berichte"],
		"widersprueche": luecken, "dauer_minuten": 30})
	if luecken != 0:
		_schreibe("historienluecke_gefunden", {"fahrzeug": p["id"], "von_datum": 0, "bis_datum": 0,
			"fehlende_belege": ["serviceheft"]})
	_pruefe_altlast()
	return {"ok": true, "luecken": luecken}


func _gutachten(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	if p.get("gutachten", false):
		return {"ok": false, "grund": "schon_beauftragt"}
	for g in gutachten:
		if g["fahrzeug"] == p["id"]:
			return {"ok": false, "grund": "schon_beauftragt"}
	var stufe: Dictionary = modell["einkauf"]["pruefstufen"]["gutachten"]
	var kosten := KernKalkulation.cent(float(stufe["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] += kosten
	var dauer := maxi(1, int(stufe["dauer_markttage"]))
	gutachten.append({"fahrzeug": p["id"], "rest": dauer})
	_schreibe("gutachten_beauftragt", {"fahrzeug": p["id"], "gutachter": "ilka_marosch", "kosten_eur": eur(kosten),
		"dauer_tage": dauer})
	return {"ok": true}


func _gutachten_fertig(fid: String) -> void:
	var p: Variant = _suche(bestand, fid)
	if p == null:
		return
	var f: Dictionary = p["fahrzeug"]
	p["gutachten"] = true
	var maengel: Array = []
	var note := 0
	for bt in KernBewertung.STANDARDZUSTAND:
		var s := int(f["zustand"].get(bt, 2))
		note = maxi(note, s)
		if s >= 3:
			maengel.append(bt)
	if f.get("unfall", "keine") != "keine":
		maengel.append("unfall_" + str(f["unfall"]))
	_schreibe("gutachten_erhalten", {"fahrzeug": fid, "zustandsnote": KernBewertung.zustandsstufe_gesamt(f),
		"maengel": maengel, "merkantiler_minderwert_eur": 0})
	_pruefe_altlast()


func _pruefe_altlast() -> void:
	var p: Variant = _geerbt("wagen_4")
	if p == null or not (p.get("papiere_geprueft", false) and p.get("gutachten", false)):
		return
	for e in protokoll.ereignisse:
		if e["id"] == "altlast_entdeckt":
			return
	_schreibe("altlast_entdeckt", {"altlast": "vorgang_teichmann", "art": "verschwiegener_unfall",
		"fahrzeug": p["id"], "person": "rolf_teichmann"})


func _option(auftrag: String, entscheidung: String, wahl: String) -> Variant:
	for a in quests["hauptquest"]["akte"] + quests["nebenquests"]:
		if a["id"] != auftrag:
			continue
		for e in a.get("entscheidungen", []):
			if e["id"] != entscheidung:
				continue
			for o in e["optionen"]:
				if o["id"] == wahl:
					return o
	return null


func _entscheiden(b: Dictionary) -> Dictionary:
	if quests.is_empty():
		return {"ok": false, "grund": "ohne_geschichte"}
	var auftrag: String = b.get("auftrag", "")
	var entscheidung: String = b.get("entscheidung", "")
	var wahl: String = b.get("wahl", "")
	var o: Variant = _option(auftrag, entscheidung, wahl)
	if o == null:
		return {"ok": false, "grund": "option_unbekannt"}
	if konfig.get("nebenquests", false) and auftrag.begins_with("nq_") \
			and nebenquests.get(auftrag, {}).get("status", "") != "angenommen":
		return {"ok": false, "grund": "auftrag_nicht_angenommen"}
	var schluessel := auftrag + "." + entscheidung
	if entscheidungen.has(schluessel):
		return {"ok": false, "grund": "schon_entschieden"}
	var kosten := KernKalkulation.cent(float(o.get("kosten_eur", 0)))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if kosten != 0:
		_buche(-kosten)
	entscheidungen[schluessel] = wahl
	entscheidungen[entscheidung] = wahl
	var rueckholbar := true
	for f in o.get("folgen", []):
		rueckholbar = rueckholbar and bool(f.get("rueckholbar", true))
	_schreibe("quest_entscheidung_getroffen", {"auftrag": auftrag, "entscheidung": entscheidung, "wahl": wahl,
		"rueckholbar": rueckholbar})
	match entscheidung:
		"wagen_vier":
			var p: Variant = _geerbt("wagen_4")
			if p != null and wahl == "offenlegen":
				p["fahrzeug"]["unfall_offengelegt"] = true
			elif p != null and wahl == "grosshandel":
				_an_grosshandel(p)
			elif wahl == "verschweigen":
				taeuschungen += 1
		"teichmann":
			_schreibe("altlast_bereinigt", {"altlast": "vorgang_teichmann", "weg": wahl, "kosten_eur": eur(kosten)})
		"wegwahl":
			_schreibe("wegwahl_getroffen", {"kapitel": 5, "weg": wahl, "folgen": []})
	return {"ok": true}


func _an_grosshandel(p: Dictionary) -> void:
	var gh: Dictionary = modell["grosshandel"]
	var mw: float = KernBewertung.marktwert(p["fahrzeug"], _tag(), markt, modell, kanon)["marktwert_eur"]
	var erloes := KernKalkulation.cent(maxf(0.0, mw * float(gh["gebot_anteil_am_marktwert"]) - float(gh["abzug_fix_eur"])))
	_buche(erloes)
	bestand.erase(p)
	_schreibe("fahrzeug_an_grosshandel_abgegeben", {"fahrzeug": p["id"], "erloes_eur": eur(erloes),
		"standtage": (markttag - int(p["eingang_markttag"]) + faktor - 1) / faktor,
		"verlust_eur": eur(int(p["ek_cent"]) + int(p["reparatur_cent"]) - erloes)})


func _szene_gesehen(b: Dictionary) -> Dictionary:
	var szene: String = b.get("szene", "")
	if quests.is_empty() or not quests["hauptquest"].get("drehbuch_ausloeser", {}).has(szene):
		return {"ok": false, "grund": "szene_unbekannt"}
	if szene in gesehen:
		return {"ok": false, "grund": "schon_gesehen"}
	gesehen.append(szene)
	_schreibe("szene_gespielt", {"person": b.get("person", ""), "szene": szene, "stufe": 0,
		"entscheidung": entscheidungen.get(b.get("entscheidung", ""), "")})
	if szene == "s4_altes_angebot":
		_schreibe("rivalenangebot_erhalten", {"person": "vera_halm", "art": "gespraech", "betrag_eur": 0, "bedingungen": []})
	if szene == "s6_chronik":
		var verk := verkauft.size()
		var quote := KernRechnen.teile_gerundet((verk - taeuschungen) * 100, verk) if verk != 0 else 100
		_schreibe("epilog_erreicht", {"weg": entscheidungen.get("wegwahl", ""), "jahre": (spieltag() - 1) / 336 + 1,
			"haendlerrang": "hinterhof", "ehrlichkeitsquote_prozent": quote})
	return {"ok": true}


func _reklamation_bearbeiten(b: Dictionary) -> Dictionary:
	var r: Variant = null
	for x in reklamationen:
		if x["id"] == b.get("reklamation"):
			r = x
	if r == null or r["status"] != "offen":
		return {"ok": false, "grund": "reklamation_unbekannt"}
	var loesung: String = b.get("loesung", "")
	if not loesung in ["nacherfuellung", "ablehnen"]:
		return {"ok": false, "grund": "loesung_unbekannt"}
	if r.get("grund", "") == "taeuschung" and loesung != "nacherfuellung":
		return {"ok": false, "grund": "rueckabwicklung_zwingend"}
	r["status"] = "erledigt"
	var kosten: int = int(r["forderung_cent"]) if loesung == "nacherfuellung" else 0
	if r.get("grund", "") == "taeuschung":
		_buche(-kosten)
	_schreibe("reklamation_bearbeitet", {"reklamation": r["id"], "loesung": loesung, "kosten_eur": eur(kosten),
		"kunde_zufrieden": loesung == "nacherfuellung"})
	return {"ok": true}


# ------------------------------------------------------------------ Verkaufsgespraech (K2)
func _gespraech_beginnen(p: Dictionary) -> void:
	zaehler["gespraech"] += 1
	var nr: int = zaehler["gespraech"]
	var lage := KernVerhandlungLage.lage_aus_fahrzeug(p["fahrzeug"], int(p["ek_cent"]), int(p["reparatur_cent"]),
		int(p["standkosten_cent"]), int(p["inserat_cent"]), markttag - int(p["eingang_markttag"]), nr, seed + "|verkauf",
		markt, _tag(), modell, kanon, verhandlung)
	var gid := "v%d" % nr
	var g := {"id": gid, "fahrzeug": p["id"], "status": "offen", "lage": lage,
		"spiel": KernGespraech.new(lage, "spieler", verhandlung, modell),
		"ablauf_markttag": markttag + int(konfig["kunde_wartet_markttage"]), "angebot": null}
	p["gespraech"] = gid
	gespraeche.append(g)
	var k: Dictionary = lage["kunde"]
	_schreibe("kunde_erschienen", {"kunde": gid, "kundentyp": k["typ"], "interesse_fahrzeug": p["id"],
		"budget_eur": eur(KernKalkulation.cent(k["budget_eur"])), "wissen": str(k["wissen"]), "tag": spieltag()})
	_schreibe("verhandlung_begonnen", {"verhandlung": gid, "gegenueber": k["typ"], "rolle": "verkauf",
		"fahrzeug": p["id"], "startpreis_eur": eur(int(p["inserat_cent"])),
		"marktwert_eur": eur(KernKalkulation.cent(lage["marktwert_eur"]))})


func _gespraech_ende(g: Dictionary, art: String, grund: String) -> void:
	g["status"] = art
	var p: Variant = _suche(bestand, g["fahrzeug"])
	if p != null:
		p.erase("gespraech")
	if art == "kunde_abgesprungen":
		_schreibe("kunde_abgesprungen", {"verhandlung": g["id"], "gegenueber": g["lage"]["kunde"]["typ"], "grund": grund})
	else:
		var angebot: float = 0.0 if g["angebot"] == null else float(g["angebot"])
		_schreibe("kunde_gehen_gelassen", {"verhandlung": g["id"], "kunde": g["id"], "grund": grund,
			"letztes_angebot_eur": eur(KernKalkulation.cent(angebot)),
			"untergrenze_eur": eur(KernKalkulation.cent(g["lage"]["untergrenze_eur"]))})


func gespraech(gid: String) -> Variant:
	for g in gespraeche:
		if g["id"] == gid:
			return g
	return null


func _gespraech_zug(b: Dictionary) -> Dictionary:
	var g: Variant = gespraech(str(b.get("verhandlung", "")))
	if g == null or g["status"] != "offen":
		return {"ok": false, "grund": "gespraech_unbekannt"}
	var s: KernGespraech = g["spiel"]
	match str(b.get("zug", "")):
		"bedarf":
			if s.bedarf_ermittelt:
				return {"ok": false, "grund": "schon_gefragt"}
			s.bedarf()
		"praesentation":
			if g.get("praesentiert", false):
				return {"ok": false, "grund": "schon_praesentiert"}
			g["praesentiert"] = true
			var vorher: Array = s.offen.duplicate()
			s.praesentation()
			for eid in vorher:
				if not eid in s.offen:
					_schreibe("einwand_vorweggenommen", {"verhandlung": g["id"], "einwand": eid, "beleg": "mappe"})
		"antwort":
			if s.offen.is_empty():
				return {"ok": false, "grund": "kein_einwand"}
			var eid: String = s.offen[0]
			var o: Variant = null
			for x in s.katalog[eid]["antwortoptionen"]:
				if x["id"] == b.get("option"):
					o = x
			if o == null or not s.option_waehlbar(o, eid):
				return {"ok": false, "grund": "antwort_nicht_moeglich"}
			s.wirkung_anwenden(eid, o)
			if o["wirkung"].has("offenlegung") and o["wirkung"]["offenlegung"] == false:
				taeuschungen += 1
			if int(o["wirkung"].get("ruf_kaeufer", 0)) != 0:
				g["ruf"] = int(g.get("ruf", 0)) + int(o["wirkung"]["ruf_kaeufer"])
			_schreibe("einwand_behandelt", {"verhandlung": g["id"], "einwand": eid, "weg": o["art"], "antwort": o["id"],
				"wirkung": o["guete"], "beleg_vorhanden": str(o["wirkung"].get("braucht_beleg", "")) != "",
				"eigener_aufwand_eur": eur(KernKalkulation.cent(float(o["wirkung"].get("eigener_aufwand_eur", 0.0)))),
				"erledigt": not eid in s.offen})
		"uebergehen":
			if s.offen.is_empty() or s.katalog[s.offen[0]]["hart"]:
				return {"ok": false, "grund": "nicht_moeglich"}
			s._schliesse(s.offen[0])
		"zugabe":
			var vorher_aufwand := s.zugestaendnis_aufwand
			if not s.freie_zugabe():
				return {"ok": false, "grund": "budget_erschoepft"}
			_schreibe("zugestaendnis_gemacht", {"verhandlung": g["id"], "zugestaendnis": "zugabe",
				"eigener_aufwand_eur": eur(KernKalkulation.cent(s.zugestaendnis_aufwand - vorher_aufwand)),
				"wahrgenommener_wert_eur": 0})
		"forderung":
			s.runden += 1
			g["angebot"] = s.kundenforderung()
			var kosten: Array = s.kern["geduld_kosten_je_runde"]
			s.geduld -= int(kosten[mini(s.runden - 1, kosten.size() - 1)])
			_schreibe("gegenangebot_erhalten", {"verhandlung": g["id"], "preis_eur": eur(KernKalkulation.cent(g["angebot"])),
				"stimmung": stimmung(s), "hinweis": ""})
		"annehmen":
			if g["angebot"] == null:
				return {"ok": false, "grund": "kein_angebot"}
			s.nachlass += maxf(0.0, s.preis - float(g["angebot"]))
			s.preis = float(g["angebot"])
			s.vertrauen = mini(10, s.vertrauen + 1)
			g["angebot"] = null
		"halten":
			if g["angebot"] == null:
				return {"ok": false, "grund": "kein_angebot"}
			s.vertrauen = maxi(0, s.vertrauen - 1)
			s.geduld -= 1
			g["angebot"] = null
		"abschliessen":
			var ab := s.abschliessbar()
			if not ab[0]:
				return {"ok": false, "grund": ab[1]}
			var alt: Variant = g.get("altwagen")
			if alt != null and alt["status"] == "vereinbart" and int(alt["anrechnung_cent"]) > KernKalkulation.cent(s.preis):
				return {"ok": false, "grund": "anrechnung_ueber_preis"}
			return _gespraech_abschluss(g)
		"inzahlung_bewerten":
			if not g["lage"]["kunde"]["hat_altfahrzeug"]:
				return {"ok": false, "grund": "kein_altfahrzeug"}
			if g.has("altwagen"):
				return {"ok": false, "grund": "schon_bewertet"}
			_altwagen_bewerten(g)
		"inzahlung_anbieten":
			var a: Variant = g.get("altwagen")
			if a == null or a["status"] == "vereinbart":
				return {"ok": false, "grund": "nicht_bewertet" if a == null else "schon_vereinbart"}
			var betrag := int(b.get("betrag_cent", 0))
			if betrag <= 0:
				return {"ok": false, "grund": "betrag_ungueltig"}
			if betrag > KernKalkulation.cent(s.preis):
				return {"ok": false, "grund": "anrechnung_ueber_preis"}
			if stellplatz_grenze() != null and am_hof() > int(stellplatz_grenze()):
				return {"ok": false, "grund": "hof_voll"}
			var mw_alt: int = a["marktwert_cent"]
			_schreibe("inzahlungnahme_angeboten", {"fahrzeug": a["id"], "kunde": g["id"], "angebot_eur": eur(betrag),
				"marktwert_eur": eur(mw_alt),
				"abschlag_prozent": KernRechnen.teile_gerundet((mw_alt - betrag) * 100, mw_alt) if mw_alt != 0 else 0})
			if betrag >= int(a["erwartung_cent"]):
				a["status"] = "vereinbart"
				a["anrechnung_cent"] = betrag
				s.vertrauen = mini(10, s.vertrauen + 1)
			elif int(a["angebote"]) > 0:
				s.geduld -= 1
			a["angebote"] = int(a["angebote"]) + 1
		"aufgeben":
			_gespraech_ende(g, "gehen_gelassen", "spieler")
			return {"ok": true}
		_:
			return {"ok": false, "grund": "zug_unbekannt"}
	if s.geduld <= 0:
		_gespraech_ende(g, "kunde_abgesprungen", "geduld_erschoepft")
	return {"ok": true}


static func stimmung(s: KernGespraech) -> String:
	for stufe in s.vd["stimmungsstufen"]:
		if int(stufe["vertrauen_bereich"][0]) <= s.vertrauen and s.vertrauen <= int(stufe["vertrauen_bereich"][1]):
			return stufe["id"]
	return ""


func _gespraech_abschluss(g: Dictionary) -> Dictionary:
	var s: KernGespraech = g["spiel"]
	var lage: Dictionary = g["lage"]
	var p: Dictionary = _suche(bestand, g["fahrzeug"])
	var vk := KernKalkulation.cent(s.preis)
	g["status"] = "abgeschlossen"
	p.erase("gespraech")
	var zugaben: Array = s.benutzt.get("_freie_zugaben", {}).keys()
	zugaben.sort()
	var mw := KernKalkulation.cent(lage["marktwert_eur"])
	_schreibe("verhandlung_geschlossen", {"verhandlung": g["id"], "ergebnis_preis_eur": eur(vk),
		"abweichung_marktwert_prozent": KernRechnen.teile_gerundet((vk - mw) * 10000, mw) if mw != 0 else 0,
		"zugestaendnisse": zugaben, "nachlass_eur": eur(KernKalkulation.cent(s.nachlass)), "runden": s.runden})
	var aufwand := KernKalkulation.cent(s.zugestaendnis_aufwand)
	if aufwand != 0:
		_buche(-aufwand)
		p["reparatur_cent"] += aufwand
	_verkaufe(p, vk)
	if not s.offenlegung:
		_taeuschung_folgen(g, p, vk)
	if int(g.get("ruf", 0)) != 0:
		_ruf_aendern(int(g["ruf"]), "verkaufsgespraech", "verhandlung_geschlossen")
	if g.has("altwagen") and g["altwagen"]["status"] == "vereinbart":
		_altwagen_uebernehmen(g)
	return {"ok": true, "preis_cent": vk}


func _ruf_aendern(delta: int, ursache: String, quelle: String) -> void:
	var von := ruf_kaeufer
	ruf_kaeufer = clampi(von + delta, -15, 15)
	if ruf_kaeufer != von:
		_schreibe("reputation_geaendert", {"achse": "kaeufer", "von": von, "nach": ruf_kaeufer, "ursache": ursache,
			"quelle_ereignis": quelle})


func reputationsfaktor() -> float:
	return 1.0 + ruf_kaeufer / 100.0


## Ein verschwiegener Mangel und seine Folgen, Spiegel von spiel_ref.Spiel._taeuschung_folgen.
func _taeuschung_folgen(g: Dictionary, p: Dictionary, vk: int) -> void:
	var s: KernGespraech = g["spiel"]
	var f: Dictionary = p["fahrzeug"]
	var technik: Array = modell["zustand"]["technikbauteile"]
	var bauteil: String = technik[0]
	for bt in technik:
		if int(f["zustand"].get(bt, 2)) > int(f["zustand"].get(bauteil, 2)):
			bauteil = bt
	if str(f.get("unfall", "keine")) != "keine":
		bauteil = "karosserie"
	_schreibe("mangel_verschwiegen", {"fahrzeug": p["id"], "bauteil": bauteil, "kunde": g["id"],
		"vorteil_eur": eur(KernKalkulation.cent(s.taeuschung_vorteil)), "offenlegungspflichtig": true})
	if s.taeuschung_entdeckt():
		var anteil := float(verhandlung["gespraechskern"].get("rueckabwicklung_kostenanteil_vom_preis", 0.18))
		var nr := 1
		for r in reklamationen:
			if r.get("grund", "") == "taeuschung":
				nr += 1
		reklamationen.append({"id": "rt%d" % nr, "fahrzeug": p["id"], "kunde": g["id"], "verkauf_markttag": markttag,
			"faellig_markttag": markttag + 7 * faktor, "forderung_cent": KernKalkulation.cent(vk / 100.0 * anteil),
			"status": "geplant", "grund": "taeuschung"})


## Inzahlungnahme (K2, Vorschlag Claude): Spiegel von spiel_ref.Spiel._altwagen_bewerten.
func _altwagen_bewerten(g: Dictionary) -> void:
	var nr := int(str(g["id"]).substr(1))
	var tag := _tag()
	var f := KernHandel.erzeuge_angebot(seed + "|altwagen", nr, tag, konfig["region"], modell, kanon, "",
		_segmentgewichte())
	f["einkaufsquelle"] = "inzahlungnahme"
	var mehr := 2 + int(KernMarkt.gleichverteilt([seed, "altwagen", nr, "alter"]) * 4)
	f["alter_jahre"] = float(f["alter_jahre"]) + mehr
	f["km"] = int(f["km"]) + mehr * 15000
	var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
	var grenze: float = KernKalkulation.max_einkaufspreis(f, tag, markt, standardmarkt, modell, kanon,
		{"aufbereitung": "keine"})["max_einkaufspreis_eur"]
	var u := KernMarkt.gleichverteilt([seed, "altwagen", nr, "erwartung"])
	g["altwagen"] = {"id": str(g["id"]) + "-alt", "fahrzeug": f, "marktwert_cent": KernKalkulation.cent(mw),
		"vorschlag_cent": maxi(0, KernKalkulation.cent(grenze)), "erwartung_cent": KernKalkulation.cent(mw * (0.55 + 0.25 * u)),
		"status": "bewertet", "anrechnung_cent": 0, "angebote": 0}


func _altwagen_uebernehmen(g: Dictionary) -> void:
	var a: Dictionary = g["altwagen"]
	var betrag: int = a["anrechnung_cent"]
	_buche(-betrag)
	_wochenbuch["einkaeufe"] += 1
	zaehler["fahrzeug"] += 1
	var fid := "f%d" % zaehler["fahrzeug"]
	var f: Dictionary = a["fahrzeug"].duplicate(true)
	f["einkaufspreis_eur"] = betrag / 100.0
	f["kanaele"] = konfig["kanaele"].duplicate()
	f["fotos"] = int(konfig["fotos"])
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	_ohne_inserat(f)
	bestand.append({"id": fid, "fahrzeug": f, "ek_cent": betrag, "reparatur_cent": 0, "standkosten_cent": 0,
		"eingang_markttag": markttag, "inserat_cent": null, "angebot": a["id"], "_woche": 0})
	markt.melde_kauf(f["segment"], markttag)
	_schreibe("inzahlungnahme_abgeschlossen", {"fahrzeug": fid, "kunde": g["id"], "anrechnung_eur": eur(betrag)})


# ------------------------------------------------------------------ Auktion (K9, Lindhafen)
func _auktion_betreten(b: Dictionary) -> Dictionary:
	var woche := (spieltag() - 1) / 7
	if int(auktion["woche"]) == woche:
		return {"ok": false, "grund": "diese_woche_schon"}
	var tag := _tag()
	var lose: Array = []
	var cfg: Dictionary = modell["einkauf"]["abschlag_erwartet"]
	for i in int(konfig["auktion_lose"]):
		zaehler["los"] += 1
		var nr: int = zaehler["los"]
		var f := KernHandel.erzeuge_angebot(seed + "|auktion", nr, tag, konfig["region"], modell, kanon, "",
			_segmentgewichte())
		f["einkaufsquelle"] = "haendlerauktion"
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		var u := KernMarkt.gleichverteilt([seed, "auktion", nr, "haendler"])
		var haendler := KernKalkulation.cent(mw * (1.0 - float(cfg["haendlerauktion"])) * (0.90 + 0.16 * u))
		var nordkranz := 0
		if f["segment"] in ["kleinwagen", "kompaktklasse"]:
			var u2 := KernMarkt.gleichverteilt([seed, "auktion", nr, "nordkranz"])
			nordkranz = KernKalkulation.cent(mw * (1.0 - float(cfg["haendlerauktion"])) * (0.96 + 0.10 * u2))
		lose.append({"id": "l%d" % nr, "fahrzeug": f, "marktwert_cent": KernKalkulation.cent(mw),
			"konkurrenz_cent": maxi(haendler, nordkranz), "bieter": "nordkranz" if nordkranz > haendler else "haendler",
			"status": "offen"})
	auktion = {"woche": woche, "lose": lose}
	if b.get("selbst_angereist", false):
		auktion["selbst_angereist"] = true
	_schreibe("auktion_betreten", {"auktion": "auktion_%d" % woche, "ort": "auktionshalle_lindhafen",
		"format": "offene_auktion", "lose": lose.size(), "besichtigung_erlaubt": true})
	return {"ok": true}


func _auktion_bieten(b: Dictionary) -> Dictionary:
	if hof_voll():
		return {"ok": false, "grund": "hof_voll"}
	var los: Variant = null
	for x in auktion["lose"]:
		if x["id"] == b.get("los"):
			los = x
	if los == null or los["status"] != "offen" or int(auktion["woche"]) != (spieltag() - 1) / 7:
		return {"ok": false, "grund": "los_unbekannt"}
	var limit := int(b.get("limit_cent", 0))
	if limit <= 0:
		return {"ok": false, "grund": "limit_ungueltig"}
	var konkurrenz: int = los["konkurrenz_cent"]
	var gewinnt := limit > konkurrenz
	var nk: Dictionary = modell["nebenkosten"]
	var zuschlag: int = mini(limit, konkurrenz + int(konfig["auktion_schritt_cent"])) if gewinnt else konkurrenz
	var kommission := KernKalkulation.cent(float(nk["auktion_kommission_fix_eur"]) + float(nk["auktion_kommission_anteil"]) * zuschlag / 100.0)
	var transport := int(konfig["auktion_transport_cent"])
	if auktion.get("selbst_angereist", false):
		transport = 0 if haendlerkennzeichen_gilt() else KernKalkulation.cent(float(modell["nebenkosten"]["kurzzeitkennzeichen_eur"]))
	if gewinnt and zuschlag + kommission + transport > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	los["status"] = "gewonnen" if gewinnt else "verloren"
	if konfig.get("nebenquest_ereignisse", false):  # AP53
		_schreibe("auktionsgebot_abgegeben", {"los": los["id"], "fahrzeug": los["id"],
			"gebot_eur": eur(zuschlag if gewinnt else limit), "runde": 1})
	_schreibe("auktionslimit_gesetzt", {"los": los["id"], "fahrzeug": los["id"], "limit_eur": eur(limit),
		"grundlage": "eigene_rechnung"})
	if los["bieter"] == "nordkranz":
		_schreibe("rivale_aufgetreten", {"person": "vera_halm", "anlass": "auktion", "fahrzeug": los["id"],
			"wirkung": "bietet_mit_limit"})
	if not gewinnt:
		_schreibe("auktion_verloren", {"los": los["id"], "eigenes_gebot_eur": eur(limit), "zuschlag_eur": eur(konkurrenz),
			"bieter": los["bieter"]})
		return {"ok": true, "gewonnen": false}
	var gesamt := zuschlag + kommission + transport
	_buche(-gesamt)
	_wochenbuch["einkaeufe"] += 1
	zaehler["fahrzeug"] += 1
	var fid := "f%d" % zaehler["fahrzeug"]
	var f: Dictionary = los["fahrzeug"].duplicate(true)
	f["einkaufspreis_eur"] = gesamt / 100.0
	f["kanaele"] = konfig["kanaele"].duplicate()
	f["fotos"] = int(konfig["fotos"])
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	_ohne_inserat(f)
	bestand.append({"id": fid, "fahrzeug": f, "ek_cent": gesamt, "reparatur_cent": 0, "standkosten_cent": 0,
		"eingang_markttag": markttag, "inserat_cent": null, "angebot": los["id"], "_woche": 0})
	markt.melde_kauf(f["segment"], markttag)
	_schreibe("auktion_gewonnen", {"los": los["id"], "fahrzeug": fid, "zuschlag_eur": eur(zuschlag),
		"kommission_eur": eur(kommission), "transport_eur": eur(transport)})
	return {"ok": true, "gewonnen": true, "fahrzeug": fid}


## AP53, Spiegel von spiel_ref._werkstatt_begonnen.
func _werkstatt_begonnen(wid: String) -> void:
	if konfig.get("nebenquest_ereignisse", false):
		_schreibe("werkstattauftrag_begonnen", {"auftrag": wid, "mitarbeiter": "inhaber", "hebebuehne": 1, "tag": spieltag()})


## AP53, Spiegel von spiel_ref._buchhaltung_tag: Liquiditaet, Bestandsaufnahme, Monatsabschluss aus dem Protokoll.
func _buchhaltung_tag(tag_nr: int) -> void:
	var letzt: Dictionary = {}
	for i in range(protokoll.ereignisse.size() - 1, -1, -1):
		if protokoll.ereignisse[i]["id"] == "tag_abgeschlossen":
			letzt = protokoll.ereignisse[i]
			break
	_schreibe("liquiditaet_aktualisiert", {"tag": tag_nr, "liquiditaet_eur": eur(kasse_cent),
		"veraenderung_eur": int(letzt["parameter"]["ergebnis_eur"]), "ursache": "tagesabschluss"})
	var bindung := 0
	var stand := 0
	for p in bestand:
		bindung += int(p["ek_cent"]) + int(p["reparatur_cent"])
		stand += int(p["standkosten_cent"])
	_schreibe("bestand_bewertet", {"tag": tag_nr, "fahrzeuge": bestand.size(), "bestandswert_eur": eur(bindung + stand),
		"kapitalbindung_eur": eur(bindung)})
	var je_monat := int(_welt["welt"]["kalender"]["tage_pro_monat"])
	if tag_nr % je_monat != 0:
		return
	var beginn := tag_nr - je_monat + 1
	var umsatz := 0
	var roh := 0
	var kosten := 0
	var weg := {}
	for i in range(protokoll.ereignisse.size() - 1, -1, -1):
		var e: Dictionary = protokoll.ereignisse[i]
		if int(e["tag"]) < beginn:
			break
		if int(e["tag"]) > tag_nr:
			continue
		if e["id"] == "fahrzeug_verkauft":
			umsatz += int(e["parameter"]["verkaufspreis_eur"])
			roh += int(e["parameter"]["rohertrag_eur"])
			weg[e["parameter"]["fahrzeug"]] = true
		elif e["id"] == "standkosten_verbucht":
			kosten += int(e["parameter"]["betrag_eur"])
	if konfig["fixkosten"]:
		kosten += eur(fixkosten_je_markttag_cent() * faktor * je_monat)
	var steuer := 0
	for x in verkauft:
		if weg.has(x["id"]):
			steuer += int(x["steuer_cent"])
	var d := KernKalender.datum(tag_nr, _welt, faktor)
	_schreibe("monatsabschluss_erstellt", {"monat": d["monatsname"], "jahr": int(d["jahr"]), "umsatz_eur": umsatz,
		"rohertrag_eur": roh, "kosten_eur": kosten, "steuer_eur": eur(steuer), "ergebnis_eur": roh - kosten, "fehler": 0})


func _woche_abschliessen(woche: int) -> void:
	_schreibe("woche_abgeschlossen", {"woche": woche, "ergebnis_eur": eur(_wochenbuch["ergebnis"]),
		"verkaeufe": _wochenbuch["verkaeufe"], "einkaeufe": _wochenbuch["einkaeufe"]})
	_wochenbuch = {"ergebnis": 0, "verkaeufe": 0, "einkaeufe": 0}


func _quartal_abschliessen(quartal: int) -> void:
	var umsatz: int = _quartalsbuch["umsatz"]
	var rendite := KernRechnen.teile_gerundet(int(_quartalsbuch["ergebnis"]) * 100, umsatz) if umsatz != 0 else 0
	_schreibe("quartal_abgeschlossen", {"quartal": quartal, "jahr": (spieltag() - 1) / 336 + 1,
		"umsatzrendite_prozent": rendite, "ziel_erreicht": false})
	_quartalsbuch = {"ergebnis": 0, "umsatz": 0}


func _erfuellt(bedingung: Dictionary) -> bool:
	return KernTrigger.erfuellt(bedingung, protokoll.ereignisse, statistiken, spieltag())


## Kapitel beginnen und enden nach den Triggern aus quests.json (K4, Leitregel 10).
func _pruefe_geschichte() -> void:
	var akte: Array = quests["hauptquest"]["akte"]
	for i in akte.size():
		var nr := i + 1
		var akt: Dictionary = akte[i]
		if not kapitel.has(nr):
			if nr > 1 and (not kapitel.has(nr - 1) or kapitel[nr - 1]["abgeschlossen"] == null):
				return
			if not _erfuellt(akt["freischaltung"]):
				return
			kapitel[nr] = {"begonnen": spieltag(), "abgeschlossen": null}
			_schreibe("kapitel_begonnen", {"kapitel": nr, "titel": akt["titel_de"], "neue_regel": akt["neue_regel_de"]})
		if kapitel[nr]["abgeschlossen"] == null:
			if not _erfuellt(akt["abschluss"]):
				return
			kapitel[nr]["abgeschlossen"] = spieltag()
			var gewaehlt: Array = []
			for e in akt["entscheidungen"]:
				var key: String = akt["id"] + "." + e["id"]
				if entscheidungen.has(key):
					gewaehlt.append(entscheidungen[key])
			_schreibe("kapitel_abgeschlossen", {"kapitel": nr, "dauer_tage": spieltag() - int(kapitel[nr]["begonnen"]),
				"entscheidungen": gewaehlt})


static func kapitel_der_szene(szene: String) -> int:
	if szene.begins_with("p_"):
		return 1
	if szene.length() > 2 and szene[0] == "s" and szene[1].is_valid_int() and szene[2] == "_":
		return int(szene[1])
	return 7


## Faellige Szenen in Drehbuchreihenfolge; liest nur, aendert nichts.
func faellige_szenen() -> Array:
	if quests.is_empty():
		return []
	var epilog := false
	for e in protokoll.ereignisse:
		if e["id"] == "epilog_erreicht":
			epilog = true
	var aus: Array = []
	var ausloeser: Dictionary = quests["hauptquest"]["drehbuch_ausloeser"]
	for szene in ausloeser:
		if szene in gesehen:
			continue
		var k := kapitel_der_szene(szene)
		if (k == 7 and not epilog) or (k < 7 and not kapitel.has(k)):
			continue
		if _erfuellt(ausloeser[szene]):
			aus.append(szene)
	return aus


## Kopie fuer die Darstellung (04 Abschnitt 3.2: nur lesen).
func zustand() -> Dictionary:
	return {"markttag": markttag, "spieltag": spieltag(), "kasse_cent": kasse_cent,
		"angebote": angebote.duplicate(true), "bestand": bestand.duplicate(true),
		"werkstatt": werkstatt.duplicate(true), "verkauft": verkauft.duplicate(true),
		"entscheidungen": entscheidungen.duplicate(), "gesehen": gesehen.duplicate(),
		"kapitel": kapitel.duplicate(true), "gutachten": gutachten.duplicate(true),
		"reklamationen": reklamationen.duplicate(true)}
