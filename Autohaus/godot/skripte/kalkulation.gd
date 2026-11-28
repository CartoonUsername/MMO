class_name Kalkulation
extends RefCounted
## Rechnet die beiden Zahlen aus, um die sich das ganze Spiel dreht (Vorgabe V8):
##   1. Rohertrag je Fahrzeug  - das Erfolgserlebnis beim Verkauf (rund 10 Prozent vom Verkaufspreis)
##   2. Deckungsbeitrag        - was nach Steuern, Standkosten und Aufbereitung wirklich uebrig bleibt
## Erst die Fixkosten des Betriebs (Tagesabschluss) machen daraus den Gewinn - und der liegt
## realistisch bei etwa 1 Prozent vom Umsatz. Genau diesen Unterschied zeigen die Vorbilder nicht.
##
## Dieses Modell ist bewusst einfach gehalten; die genauen Formeln kommen aus Kapitel K1
## (Autohaus/daten/preismodell.json) und ersetzen es spaeter.


static func fuer_fahrzeug(f: Dictionary) -> Dictionary:
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	var vk := float(f.get("preis_eur", 0))
	var ek := float(f.get("einkauf_eur", 0))
	var reparatur := float(f.get("reparatur_eur", 0))
	var aufbereitung := float(f.get("aufbereitung_eur", 0))
	var standtage := float(f.get("standzeit_markttage", 0))  # Markttage (Kanon welt.marktzeit)
	var standkosten_tag := standkosten_je_tag(ek)

	var standkosten := standtage * standkosten_tag
	var marge := vk - ek
	var steuer := maxf(marge, 0.0) * float(k.get("differenzbesteuerung_anteil", 0.1596))
	var gewaehrleistung := vk * float(k.get("gewaehrleistungsruecklage_prozent_vk", 0.9)) / 100.0
	var rohertrag := marge - reparatur - aufbereitung
	var deckungsbeitrag := rohertrag - steuer - standkosten - gewaehrleistung

	return {
		"verkaufspreis": vk,
		"einkauf": ek,
		"reparatur": reparatur,
		"aufbereitung": aufbereitung,
		"standzeit_markttage": standtage,
		"standkosten": standkosten,
		"standkosten_tag": standkosten_tag,
		"steuer": steuer,
		"gewaehrleistung": gewaehrleistung,
		"marge": marge,
		"rohertrag": rohertrag,
		"rohertrag_prozent": (rohertrag / vk * 100.0) if vk > 0 else 0.0,
		"deckungsbeitrag": deckungsbeitrag,
		"deckungsbeitrag_prozent": (deckungsbeitrag / vk * 100.0) if vk > 0 else 0.0,
		"selbstkosten": ek + reparatur + aufbereitung + standkosten,
		"gewinnschwelle": ek + reparatur + aufbereitung + standkosten + gewaehrleistung,
	}


## Tagesbilanz ueber den gesamten Bestand: zeigt, wie die Fixkosten den Ertrag auffressen.
static func betrieb() -> Dictionary:
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	var fix: Dictionary = k.get("fixkosten_eur_pro_monat", {})
	var fix_monat := 0.0
	for wert in fix.values():
		fix_monat += float(wert)
	var fix_tag := fix_monat / 30.0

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
		standkosten_tag += standkosten_je_tag(r["einkauf"])
		erwarteter_rohertrag += r["rohertrag"]
		erwarteter_deckungsbeitrag += r["deckungsbeitrag"]
		if r["standzeit_markttage"] >= risiko:
			ueber_risiko += 1
		elif r["standzeit_markttage"] >= warnung:
			ueber_warnung += 1

	# Wie viele Fahrzeuge muss man im Monat verkaufen, um die Fixkosten zu decken?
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
		"fixkosten": fix,
		"kontostand": float(Daten.fahrzeuge.get("betrieb", {}).get("kontostand_eur", 0)),
	}


## Standkosten je Tag: fester Anteil plus ein Anteil des gebundenen Kapitals.
## Eine Pauschale von 25 Euro waere beim 1500-Euro-Auto unsinnig; siehe Quellenhinweis in der JSON.
static func standkosten_je_tag(einkaufswert: float) -> float:
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	var fix := float(k.get("standkosten_fix_eur_pro_tag", 8.0))
	var anteil := float(k.get("standkosten_anteil_prozent_pro_tag", 0.09))
	return fix + einkaufswert * anteil / 100.0


static func euro(betrag: float) -> String:
	var negativ := betrag < 0
	var zahl := absf(betrag)
	var text := "%.0f" % zahl
	var mit_punkt := ""
	var zaehler := 0
	for i in range(text.length() - 1, -1, -1):
		mit_punkt = text[i] + mit_punkt
		zaehler += 1
		if zaehler % 3 == 0 and i > 0:
			mit_punkt = "." + mit_punkt
	return ("-" if negativ else "") + mit_punkt + " €"


## Standzeit immer mit beiden Uhren (Kapitel 04 G7): "Tag 6 · 42 Markttage".
## Ein Spieltag umfasst 7 Markttage (Kanon welt.marktzeit); angebrochene Spieltage zaehlen mit.
static func standzeit_text(markttage: float) -> String:
	var m := int(markttage)
	return "Tag %d · %d Markttage" % [(m + 6) / 7, m]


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
