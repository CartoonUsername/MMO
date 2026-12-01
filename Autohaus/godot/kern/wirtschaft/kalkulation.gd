class_name KernKalkulation
extends RefCounted
## Steuer, Standkosten, Gewaehrleistung, Aufbereitung und Top-down-Einkaufsgrenze (K1).
## Spiegel von tools/preissim.py (differenzbesteuerung, standkosten, gewaehrleistungsrisiko,
## hu_erwartungskosten, aufbereitungswirkung, zielrohertrag, max_einkaufspreis).


## Geld auf Cent, halb weg von null - gleiche Regel wie tools/erzeuge_golden.cent().
static func cent(eur: float) -> int:
	var betrag := int(floor(absf(eur) * 100.0 + 0.5))
	return -betrag if eur < 0 else betrag


static func differenzbesteuerung(einkauf_eur: float, verkauf_eur: float, modell: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["steuern"]
	var marge := verkauf_eur - einkauf_eur
	var steuer: float
	if marge <= 0 and cfg["negative_marge_ergibt_null"]:
		steuer = 0.0
	else:
		steuer = marge * float(cfg["faktor_in_der_marge"])
	return {"marge_eur": marge, "umsatzsteuer_eur": steuer, "marge_nach_steuer_eur": marge - steuer}


## Fixkosten eines Betriebs ohne Angestellte je Marktmonat (preismodell.fixkosten): Betrieb plus Inhaberentnahme.
static func fixkosten_je_marktmonat(modell: Dictionary, rang: String) -> float:
	var cfg: Dictionary = modell["fixkosten"]
	var monat := 0.0
	for name in cfg["betrieb_eur_je_marktmonat"]:
		if not str(name).begins_with("_"):
			monat += float(cfg["betrieb_eur_je_marktmonat"][name][rang])
	return monat + float(cfg["inhaberentnahme_eur_je_marktmonat"][rang])


static func standkosten(markttage: float, f: Dictionary, wert_eur: float, modell: Dictionary,
		kanon: Dictionary, flaechenfaktor: float = 1.0) -> Dictionary:
	var cfg: Dictionary = modell["standkosten"]
	var stellplatz := float(modell["region"]["stellplatzkosten_eur_je_markttag"].get(f["region"], 9.0)) * flaechenfaktor
	var pflege := float(cfg["pflege_und_standschaeden_eur_je_markttag"])
	var alter := float(f["alter_jahre"])
	var acfg: Dictionary = modell["alterskurve"]
	var rate: float
	if alter <= 5:
		rate = acfg["verfall_jahr_2_bis_5"]
	elif alter <= 12:
		rate = acfg["verfall_jahr_6_bis_12"]
	else:
		rate = acfg["verfall_ab_jahr_13"]
	rate *= float(acfg["klassenfaktor"][kanon["segmente"][f["segment"]]["wertverlust_klasse"]])
	var zins := float(cfg["finanzierungszins_jahr"])
	var wertanteil := (rate + zins) * wert_eur / float(modell["zeit"]["markttage_je_marktjahr"])
	var satz := stellplatz + pflege + wertanteil
	satz = minf(float(cfg["satz_grenzen_eur"][1]), maxf(float(cfg["satz_grenzen_eur"][0]), satz))
	return {"satz_eur_je_markttag": satz, "gesamt_eur": satz * maxf(0.0, markttage),
		"stellplatz_eur": stellplatz, "pflege_eur": pflege, "wertanteil_eur": wertanteil}


static func gewaehrleistungsrisiko(f: Dictionary, verkaufspreis_eur: float, alle_offengelegt: bool,
		modell: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["gewaehrleistung"]
	var r: Dictionary = cfg["risikofaktor"]
	var risiko := float(r["grundwert"])
	risiko += float(r["je_jahr_ueber_acht"]) * maxf(0.0, float(f["alter_jahre"]) - 8)
	risiko += float(r["je_notloesung"]) * int(f["notloesungen"])
	for bauteil in modell["zustand"]["technikbauteile"]:
		var stufe := int(f["zustand"].get(bauteil, 2))
		if stufe == 3:
			risiko += float(r["je_technikbauteil_stufe3"])
		elif stufe >= 4:
			risiko += float(r["je_technikbauteil_stufe4"])
	if alle_offengelegt:
		risiko += float(r["alle_maengel_offengelegt"])
	risiko = minf(float(r["grenzen"][1]), maxf(float(r["grenzen"][0]), risiko))
	var grund := minf(float(cfg["ruecklage_max_eur"]), maxf(float(cfg["ruecklage_min_eur"]), float(cfg["ruecklage_satz_vom_verkaufspreis"]) * verkaufspreis_eur))
	var ruecklage := grund * risiko
	if f["gewaehrleistung_verkuerzt"]:
		ruecklage *= (1.0 - float(cfg["verkuerzung_senkt_ruecklage_um"]))
	return {"ruecklage_eur": ruecklage, "risikofaktor": risiko, "grundbetrag_eur": grund}


static func hu_erwartungskosten(f: Dictionary, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["hu"]
	var technik: Array = modell["zustand"]["technikbauteile"]
	var stufe := 0
	for b in technik:
		stufe = maxi(stufe, int(f["zustand"].get(b, 2)))
	var quote := float(cfg["durchfallquote_nach_zustandsstufe"][str(stufe)])
	var teuerste := 0.0
	for b in technik:
		if int(f["zustand"].get(b, 2)) > 2:
			teuerste = maxf(teuerste, KernBewertung.reparaturkosten(f, b, "standard", "eigene_werkstatt", null, modell, kanon)["gesamt_eur"])
	var nachbesserung := maxf(float(cfg["nachbesserung_pauschal_eur"]), teuerste)
	var erwartet := quote * (nachbesserung + float(cfg["nachpruefung_eur"]))
	return {"gebuehr_eur": float(cfg["kosten_eur"]), "durchfallquote": quote,
		"nachbesserung_erwartet_eur": erwartet, "gesamt_eur": float(cfg["kosten_eur"]) + erwartet}


## Die Wirkung rechnet wie preissim gegen den Standardmarkt "autohaus" am Spieltag 1.
static func aufbereitungswirkung(f: Dictionary, umfang: String, standardmarkt: KernMarkt,
		modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["aufbereitung"]
	var daten: Dictionary = cfg["umfang"][umfang]
	var kosten := float(daten["kosten_eur"]) * float(cfg["segment_kostenfaktor"][f["segment"]])
	var tag1 := KernBewertung.tag_aus_spieltag(1, modell)
	var vorher: float = KernBewertung.marktwert(f, tag1, standardmarkt, modell, kanon)["marktwert_eur"]
	var nachher_f: Dictionary = f.duplicate(true)
	if umfang != "keine":
		var hebung := int(cfg["stufen_hebung"][umfang])
		var beste := int(cfg["beste_erreichbare_stufe"][umfang])
		for b in daten["hebt_optikstufen"]:
			var alt := int(nachher_f["zustand"].get(b, 2))
			nachher_f["zustand"][b] = maxi(beste, alt - hebung)
	nachher_f["aufbereitung"] = umfang
	var nachher: float = KernBewertung.marktwert(nachher_f, tag1, standardmarkt, modell, kanon)["marktwert_eur"]
	nachher = minf(nachher, vorher * (1.0 + float(cfg["preiswirkung_deckel"])))
	return {"kosten_eur": kosten, "dauer_markttage": float(daten["dauer_markttage"]),
		"wert_vorher_eur": vorher, "wert_nachher_eur": nachher, "zustand_nachher": nachher_f["zustand"]}


static func zielrohertrag(marktwert_eur: float, modell: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["einkauf"]
	var betrag := float(cfg["zielrohertrag_grundbetrag_eur"]) + float(cfg["zielrohertrag_anteil_vom_marktwert"]) * marktwert_eur
	var g: Array = cfg["zielrohertrag_grenzen_prozent"]
	betrag = minf(float(g[1]) * marktwert_eur, maxf(float(g[0]) * marktwert_eur, betrag))
	return {"betrag_eur": betrag, "prozent": betrag / marktwert_eur if marktwert_eur > 0 else 0.0}


## Top-down-Einkaufsgrenze: EK = V - 1,19 * (Zielrohertrag + alle uebrigen Kosten).
static func max_einkaufspreis(f: Dictionary, tag: Dictionary, markt: KernMarkt, standardmarkt: KernMarkt,
		modell: Dictionary, kanon: Dictionary, optionen: Dictionary = {}) -> Dictionary:
	var aufbereitung: String = optionen.get("aufbereitung", "standard")
	var werkstatt: String = optionen.get("werkstatt", "eigene_werkstatt")
	var reparieren: bool = optionen.get("reparieren", true)
	var pruefstufe: String = optionen.get("pruefstufe", "sichtpruefung")
	var flaechenfaktor: float = optionen.get("flaechenfaktor", 1.0)
	var nach: Dictionary = f.duplicate(true)
	var reparatur_eur := 0.0
	var reparatur_markttage := 0.0
	if reparieren:
		for b in modell["zustand"]["technikbauteile"]:
			if int(nach["zustand"].get(b, 2)) > 2:
				var r := KernBewertung.reparaturkosten(nach, b, "standard", werkstatt, null, modell, kanon)
				reparatur_eur += r["gesamt_eur"]
				reparatur_markttage += r["dauer_markttage"]
				nach["zustand"][b] = int(modell["reparatur"]["zielstufe_nach_reparatur"])
	var wirkung := aufbereitungswirkung(nach, aufbereitung, standardmarkt, modell, kanon)
	for b in wirkung["zustand_nachher"]:
		nach["zustand"][b] = wirkung["zustand_nachher"][b]
	nach["aufbereitung"] = aufbereitung
	var aufbereitung_eur: float = wirkung["kosten_eur"]
	if optionen.get("eigener_aufbereiter", false):
		aufbereitung_eur *= float(modell["aufbereitung"]["kostenanteil_mit_eigenem_aufbereiter"])
	var v: float = KernBewertung.marktwert(nach, tag, markt, modell, kanon)["marktwert_eur"]
	var ziel: float = optionen.get("ziel_standzeit_markttage", float(modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"]))
	var satz: float = standkosten(1, nach, v, modell, kanon, flaechenfaktor)["satz_eur_je_markttag"]
	var standtage := ziel + reparatur_markttage + float(wirkung["dauer_markttage"])
	var standkosten_eur := satz * standtage
	var gewaehr: float = gewaehrleistungsrisiko(nach, v, true, modell)["ruecklage_eur"]
	var nk: Dictionary = modell["nebenkosten"]
	var pruefkosten := float(modell["einkauf"]["pruefstufen"][pruefstufe]["kosten_eur"])
	var hu_eur := 0.0 if f["hu_gueltig"] else float(hu_erwartungskosten(nach, modell, kanon)["gesamt_eur"])
	var nebenkosten := float(nk["transport_selbst_eur"]) + float(nk["inseratsgebuehr_eur_je_marktmonat"]["onlineboerse"]) * standtage / 28.0 + pruefkosten + hu_eur
	if f["einkaufsquelle"] == "haendlerauktion":
		nebenkosten += float(nk["auktion_kommission_fix_eur"])
	var ziel_eur: float
	if optionen.has("zielrohertrag_prozent"):
		ziel_eur = float(optionen["zielrohertrag_prozent"]) * v
	else:
		ziel_eur = zielrohertrag(v, modell)["betrag_eur"]
	var kosten := reparatur_eur + aufbereitung_eur + standkosten_eur + gewaehr + nebenkosten
	var hebel := 1.0 / (1.0 - float(modell["steuern"]["faktor_in_der_marge"]))
	var ek := v - hebel * (ziel_eur + kosten)
	return {"max_einkaufspreis_eur": ek, "handelbar": ek > 0, "marktwert_nach_arbeit_eur": v,
		"reparatur_eur": reparatur_eur, "aufbereitung_eur": aufbereitung_eur, "standkosten_eur": standkosten_eur,
		"standtage_erwartet": standtage, "gewaehrleistungsruecklage_eur": gewaehr, "nebenkosten_eur": nebenkosten,
		"zielrohertrag_eur": ziel_eur, "fahrzeug_nach_arbeit": nach}
