class_name Kalkulation
extends RefCounted
## Anzeige der beiden Zahlen, um die sich das Spiel dreht (Vorgabe V8), fuer die 3D-Graubox:
##   1. Rohertrag je Fahrzeug  - das Erfolgserlebnis beim Verkauf
##   2. Deckungsbeitrag        - was nach Steuer, Standkosten und Gewaehrleistung uebrig bleibt
## Erst die Fixkosten des Betriebs machen daraus den Gewinn (rund 1 Prozent vom Umsatz).
##
## REINE ANZEIGE (M1, ap_golden_wirtschaft): Hier wird nichts selbst gerechnet. Steuer, Standkosten,
## Gewaehrleistung und Fixkosten kommen aus dem Regelkern (KernKalkulation, daten/kern/preismodell.json),
## der gegen die Python-Referenz auf den Cent geprueft ist. Aus fahrzeuge_graubox.json kommen nur die
## Fahrzeugdaten der Szene und die Anzeigeschwellen fuer die Standzeitfarbe.

const REFERENZJAHR := 2026  ## wie quests.json referenzjahr: Alter = Referenzjahr - Baujahr
const REGION := "walbek"
const RANG := "hinterhof"


## Graubox-Fahrzeug -> Kernfahrzeug (Typ-IDs der Graubox sind Kanon-Segmente, ap_graubox_kanon).
static func kern_fahrzeug(f: Dictionary) -> Dictionary:
	return KernBewertung.fahrzeug({"segment": String(f.get("typ", "kompaktklasse")), "region": REGION,
		"alter_jahre": float(maxi(0, REFERENZJAHR - int(f.get("baujahr", REFERENZJAHR)))), "km": int(f.get("km", 0))})


static func fuer_fahrzeug(f: Dictionary) -> Dictionary:
	var modell: Dictionary = Daten.k("preismodell")
	var kanon := KernBewertung.kanon_tabellen(Daten.k("kanon"), KernSpiel.SPIELMODUS)  # AP115: auch die neuen Segmente
	var kern := kern_fahrzeug(f)
	var vk := float(f.get("preis_eur", 0))
	var ek := float(f.get("einkauf_eur", 0))
	var reparatur := float(f.get("reparatur_eur", 0))
	var aufbereitung := float(f.get("aufbereitung_eur", 0))
	var standtage := float(f.get("standzeit_markttage", 0))  # Markttage (Kanon welt.marktzeit)
	var sk := KernKalkulation.standkosten(standtage, kern, vk, modell, kanon)
	var steuer: float = KernKalkulation.differenzbesteuerung(ek, vk, modell)["umsatzsteuer_eur"]
	var gewaehrleistung: float = KernKalkulation.gewaehrleistungsrisiko(kern, vk, true, modell)["ruecklage_eur"]
	var marge := vk - ek
	var rohertrag := marge - reparatur - aufbereitung
	var deckungsbeitrag: float = rohertrag - steuer - sk["gesamt_eur"] - gewaehrleistung
	return {
		"verkaufspreis": vk,
		"einkauf": ek,
		"reparatur": reparatur,
		"aufbereitung": aufbereitung,
		"standzeit_markttage": standtage,
		"standkosten": sk["gesamt_eur"],
		"standkosten_tag": sk["satz_eur_je_markttag"],
		"steuer": steuer,
		"gewaehrleistung": gewaehrleistung,
		"marge": marge,
		"rohertrag": rohertrag,
		"rohertrag_prozent": (rohertrag / vk * 100.0) if vk > 0 else 0.0,
		"deckungsbeitrag": deckungsbeitrag,
		"deckungsbeitrag_prozent": (deckungsbeitrag / vk * 100.0) if vk > 0 else 0.0,
		"selbstkosten": ek + reparatur + aufbereitung + sk["gesamt_eur"],
		"gewinnschwelle": ek + reparatur + aufbereitung + sk["gesamt_eur"] + gewaehrleistung,
	}


## Tagesbilanz ueber den gesamten Bestand: zeigt, wie die Fixkosten den Ertrag auffressen.
static func betrieb() -> Dictionary:
	var modell: Dictionary = Daten.k("preismodell")
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	var fix_monat := KernKalkulation.fixkosten_je_marktmonat(modell, RANG)
	# Ein Spieltag hat 7 Markttage; der Kopf zeigt "Kosten heute" je Spieltag.
	var fix_tag := fix_monat / float(modell["zeit"]["markttage_je_marktmonat"]) * float(modell["zeit"]["marktzeit_faktor"])

	var bestand := 0
	var bestandswert := 0.0
	var gebundenes_kapital := 0.0
	var standkosten_tag := 0.0
	var erwarteter_rohertrag := 0.0
	var erwarteter_deckungsbeitrag := 0.0
	var ueber_warnung := 0
	var ueber_risiko := 0
	var warnung := float(k.get("standzeit_warnung_tage", 56))
	var risiko := float(k.get("standzeit_risiko_tage", 90))

	for f in Daten.fahrzeuge.get("bestand", []):
		if float(f.get("preis_eur", 0)) <= 0:
			continue
		var r := fuer_fahrzeug(f)
		bestand += 1
		bestandswert += r["verkaufspreis"]
		gebundenes_kapital += r["einkauf"] + r["reparatur"] + r["aufbereitung"]
		standkosten_tag += r["standkosten_tag"] * float(modell["zeit"]["marktzeit_faktor"])
		erwarteter_rohertrag += r["rohertrag"]
		erwarteter_deckungsbeitrag += r["deckungsbeitrag"]
		if r["standzeit_markttage"] >= risiko:
			ueber_risiko += 1
		elif r["standzeit_markttage"] >= warnung:
			ueber_warnung += 1

	var db_schnitt := erwarteter_deckungsbeitrag / maxf(bestand, 1)
	return {
		"bestand": bestand,
		"bestandswert": bestandswert,
		"gebundenes_kapital": gebundenes_kapital,
		"fixkosten_monat": fix_monat,
		"fixkosten_tag": fix_tag,
		"standkosten_tag": standkosten_tag,
		"kosten_tag": fix_tag + standkosten_tag,
		"erwarteter_rohertrag": erwarteter_rohertrag,
		"erwarteter_deckungsbeitrag": erwarteter_deckungsbeitrag,
		"db_schnitt": db_schnitt,
		"noetige_verkaeufe_monat": fix_monat / db_schnitt if db_schnitt > 0 else 0.0,
		"ueber_warnung": ueber_warnung,
		"ueber_risiko": ueber_risiko,
		"fixkosten": _fixkosten_posten(modell),
		"kontostand": float(Daten.fahrzeuge.get("betrieb", {}).get("kontostand_eur", 0)),
	}


## Fixkosten nach Posten je Marktmonat, fuer die Aufschluesselung im Tagesabschluss.
static func _fixkosten_posten(modell: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["fixkosten"]
	var aus := {}
	for name in cfg["betrieb_eur_je_marktmonat"]:
		if not str(name).begins_with("_"):
			aus[name] = float(cfg["betrieb_eur_je_marktmonat"][name][RANG])
	aus["inhaberentnahme"] = float(cfg["inhaberentnahme_eur_je_marktmonat"][RANG])
	return aus


static func euro(betrag: float) -> String:
	return SpielAnzeige.eur(KernKalkulation.cent(betrag))


## Standzeit immer mit beiden Uhren (Kapitel 04 G7): "Tag 6 · 42 Markttage".
## Ein Spieltag umfasst 7 Markttage (Kanon welt.marktzeit); angebrochene Spieltage zaehlen mit.
static func standzeit_text(markttage: float) -> String:
	var m := int(markttage)
	return T.t("zeit.standzeit_beide_uhren.zeile", {"tag": (m + 6) / 7, "markttage": m})


static func standzeit_farbe(tage: float) -> Color:
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	var warnung := float(k.get("standzeit_warnung_tage", 56))
	var risiko := float(k.get("standzeit_risiko_tage", 90))
	if tage >= risiko:
		return Color(0.95, 0.35, 0.33)
	if tage >= warnung:
		return Color(0.98, 0.70, 0.28)
	if tage >= warnung * 0.55:
		return Color(0.93, 0.89, 0.42)
	return Color(0.52, 0.85, 0.52)
