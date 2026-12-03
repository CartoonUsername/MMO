class_name KernHandel
extends RefCounted
## Angebote, Verkaufswahrscheinlichkeit, Zahlungsbereitschaft und Nachlass (K1).
## Spiegel von tools/preissim.py (erzeuge_angebot, verkaufswahrscheinlichkeit,
## zahlungsbereitschaft, verhandlungsnachlass). Rechenreihenfolge wie dort.

# Gewichte in derselben Reihenfolge wie in preissim (die Reihenfolge entscheidet die Auswahl).
const SEGMENT_GEWICHT := {
	"kleinstwagen": 0.07, "kleinwagen": 0.19, "kompaktklasse": 0.24, "mittelklasse": 0.14,
	"obere_mittelklasse": 0.07, "oberklasse": 0.03, "suv_gelaendewagen": 0.13,
	"transporter": 0.08, "cabrio_roadster": 0.03, "sportwagen_coupe": 0.02}
const ANTRIEB_GEWICHT := {
	"benzin": 0.45, "diesel": 0.25, "mild_hybrid": 0.07, "vollhybrid": 0.07,
	"plugin_hybrid": 0.04, "elektro": 0.1, "autogas": 0.02}
const QUELLE_GEWICHT := {
	"privatinserat": 0.42, "haendlerauktion": 0.2, "inzahlungnahme": 0.12, "insolvenzposten": 0.03,
	"behoerdenverkauf": 0.03, "leasingrueckgabe": 0.08, "haendlerkollege": 0.06, "import": 0.04,
	"nachlass": 0.02}


static func dreieck(u: float, unten: float, modus: float, oben: float) -> float:
	if oben <= unten:
		return unten
	var schwelle := (modus - unten) / (oben - unten)
	if u < schwelle:
		return unten + sqrt(u * (oben - unten) * (modus - unten))
	return oben - sqrt((1 - u) * (oben - unten) * (oben - modus))


static func waehle(gewichte: Dictionary, u: float) -> String:
	var summe := 0.0
	for g in gewichte.values():
		summe += g
	var ziel := u * summe
	var laufend := 0.0
	for schluessel in gewichte:
		laufend += gewichte[schluessel]
		if ziel <= laufend:
			return schluessel
	return gewichte.keys()[-1]


## Zwei Nachkommastellen wie Pythons round(x, 2) - ausser bei exakten Gleichstaenden, die
## bei diesen Werten nicht vorkommen (die Golden-Vektoren pruefen das).
static func zwei_stellen(x: float) -> float:
	return floor(x * 100.0 + 0.5) / 100.0


static func _g(teile: Array) -> float:
	return KernMarkt.gleichverteilt(teile)


## gewichte: Segmentmix (AP115, Schalter fahrzeugvielfalt, preismodell.einkauf); leer = SEGMENT_GEWICHT wie vor AP115.
static func erzeuge_angebot(seed: String, nummer: int, tag: Dictionary, region: String,
		modell: Dictionary, kanon: Dictionary, segment: String = "", gewichte: Dictionary = {}) -> Dictionary:
	var s := [seed, "angebot", nummer]
	var mix := SEGMENT_GEWICHT
	if not gewichte.is_empty():
		mix = {}
		for k in gewichte:
			if not str(k).begins_with("_"):
				mix[k] = float(gewichte[k])
	var seg := segment if segment != "" else waehle(mix, _g(s + ["segment"]))
	var moegliche: Array = []
	for m in kanon["marken"]:
		if seg in kanon["marken"][m]["segmente"]:
			moegliche.append(m)
	if moegliche.is_empty():
		moegliche = kanon["marken"].keys()
	var marke: String = moegliche[KernMarkt.samen(s + ["marke"]) % moegliche.size()]
	var antrieb := waehle(ANTRIEB_GEWICHT, _g(s + ["antrieb"]))
	var quelle := waehle(QUELLE_GEWICHT, _g(s + ["quelle"]))
	var lebensdauer := float(kanon["segmente"][seg]["typische_lebensdauer_jahre"])
	var u_alter := _g(s + ["alter"])
	var alter := 1.0 + pow(u_alter, 1.5) * (lebensdauer + 4)
	var km_streuung := 0.55 + 0.95 * _g(s + ["km"])
	var km := int(maxf(3000, float(modell["kilometer"]["normlaufleistung_je_jahr"]) * alter * km_streuung))
	var zustand: Dictionary = KernBewertung.STANDARDZUSTAND.duplicate()
	var verschleiss := minf(1.0, (alter / maxf(6.0, lebensdauer)) * (0.6 + 0.8 * _g(s + ["pflege"])))
	var i := 0
	for bauteil in KernBewertung.STANDARDZUSTAND:
		var u := _g(s + ["bauteil", bauteil])
		var schwelle := verschleiss * (0.9 + 0.4 * (float(i % 3) / 2.0))
		if u < schwelle * 0.12:
			zustand[bauteil] = 4
		elif u < schwelle * 0.55:
			zustand[bauteil] = 3
		elif u > 0.97 and alter < 4:
			zustand[bauteil] = 1
		i += 1
	var ausstattung := ["basis"]
	for gruppe in ["komfort", "sicherheit", "infotainment", "winter", "optik", "zugkraft"]:
		if _g(s + ["aus", gruppe]) < 0.38:
			ausstattung.append(gruppe)
	var batterie := "unbelegt"
	if _g(s + ["bat"]) < 0.3:
		batterie = "belegt_gut"
	elif _g(s + ["bat"]) < 0.75:
		batterie = "belegt_mittel"
	var f := KernBewertung.fahrzeug({
		"segment": seg, "marke": marke, "antrieb": antrieb, "alter_jahre": zwei_stellen(alter), "km": km,
		"zustand": zustand, "ausstattung": ausstattung, "region": region, "einkaufsquelle": quelle,
		"vorbesitzer": 1 + int(_g(s + ["vb"]) * 4),
		"hu_gueltig": _g(s + ["hu"]) > 0.22,
		"hu_markttage_seit": int(_g(s + ["hus"]) * 700),
		"scheckheft": _g(s + ["sh"]) < 0.35,
		"batteriezustand": batterie,
		"historienluecken": 1 if _g(s + ["lu"]) < 0.22 else 0,
	})
	var u_unfall := _g(s + ["unfall"])
	if u_unfall < 0.06:
		f["unfall"] = "schwer"; f["unfall_reparaturkosten_eur"] = 9000.0
	elif u_unfall < 0.14:
		f["unfall"] = "mittel"; f["unfall_reparaturkosten_eur"] = 4600.0
	elif u_unfall < 0.26:
		f["unfall"] = "leicht"; f["unfall_reparaturkosten_eur"] = 1800.0
	elif u_unfall < 0.34:
		f["unfall"] = "bagatelle"; f["unfall_reparaturkosten_eur"] = 450.0
	var tacho: Dictionary = modell["historie"]["tachomanipulation"]
	var rate := float(tacho.get("rate_" + quelle, 0.0))
	if _g(s + ["tacho"]) < rate:
		f["tacho_manipuliert"] = true
		f["km_echt"] = f["km"]
		var rueck: Array = tacho["typischer_rueckdreh_km"]
		f["km"] = maxi(3000, int(f["km"]) - int(float(rueck[0]) + _g(s + ["rd"]) * (float(rueck[1]) - float(rueck[0]))))
		f["historienluecken"] = int(f["historienluecken"]) + 1
	if _g(s + ["wasser"]) < 0.02:
		f["wasserschaden"] = true
	return f


static func vertrauensbonus(f: Dictionary, modell: Dictionary) -> float:
	var vb: Dictionary = modell["zahlungsbereitschaft"]["vertrauensbonus"]
	var vertrauen := 0.0
	if f["historie_offengelegt"]:
		vertrauen += float(vb["vollstaendige_offenlegung"])
	if f["gutachten_vorhanden"]:
		vertrauen += float(vb["gutachten_vorhanden"])
	if f["hu_gueltig"] and int(f["hu_markttage_seit"]) <= int(modell["historie"]["hu"]["frisch_bis_markttage"]):
		vertrauen += float(vb["hu_frisch"])
	if f["garantie_enthalten"]:
		vertrauen += float(vb["garantie_enthalten"])
	return minf(float(vb["deckel"]), vertrauen)


static func zahlungsbereitschaft(kundentyp: String, f: Dictionary, tag: Dictionary, budget_eur: Variant,
		passung: float, finanzierung: bool, m: KernMarkt, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["zahlungsbereitschaft"]
	var v: float = KernBewertung.marktwert(f, tag, m, modell, kanon)["marktwert_eur"]
	var aufschlag := float(cfg["aufschlag_kundentyp"].get(kundentyp, 0.0))
	var passungsbonus := float(cfg["passungsbonus_deckel"]) * maxf(0.0, minf(1.0, passung))
	var vb: Dictionary = cfg["vertrauensbonus"]
	var vertrauen := vertrauensbonus(f, modell)
	if f["tacho_nachgewiesen"] or (f["unfall"] != "keine" and not f["unfall_offengelegt"]):
		vertrauen += float(vb["verschweigen_aufgedeckt"])
	if f["gewaehrleistung_verkuerzt"]:
		vertrauen += float(vb["gewaehrleistung_verkuerzt"])
	var wert := v * (1.0 + aufschlag + passungsbonus + vertrauen)
	var grenze: Variant = null
	if budget_eur != null:
		grenze = float(budget_eur) * (float(cfg["budget_deckel_mit_finanzierung"]) if finanzierung else 1.0)
		wert = minf(wert, grenze)
	return {"zahlungsbereitschaft_eur": wert, "marktwert_eur": v, "budgetgrenze_eur": grenze}


static func verhandlungsnachlass(u: float, standtage: int, kundentyp: String, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["nachlass"]
	var wert := dreieck(u, float(cfg["min_prozent"]), float(cfg["modus_prozent"]), float(cfg["max_prozent"]))
	var schwellen: Array = []
	for s in cfg["zuschlag_standtage"]:
		if not str(s).begins_with("_"):
			schwellen.append(int(s))
	schwellen.sort()
	for schwelle in schwellen:
		if standtage >= schwelle:
			wert += float(cfg["zuschlag_standtage"][str(schwelle)])
	wert += float(cfg["zuschlag_kundentyp"].get(kundentyp, 0.0))
	return maxf(0.0, minf(float(cfg["harte_obergrenze_prozent"]), wert))


static func preislabel(inseratspreis_eur: float, inseratsniveau_eur: float, modell: Dictionary) -> Dictionary:
	if inseratsniveau_eur <= 0:
		return {"label": "fairer_preis", "abweichung": 0.0}
	var abweichung := (inseratspreis_eur - inseratsniveau_eur) / inseratsniveau_eur
	for stufe in modell["preislabel"]["schwellen"]:
		var grenze: Variant = stufe["bis_abweichung"]
		if grenze == null or abweichung <= float(grenze):
			return {"label": stufe["id"], "abweichung": abweichung}
	return {"label": "hoch", "abweichung": abweichung}


static func nachfrage_index(segment: String, region: String, tag: Dictionary, m: KernMarkt,
		modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var idx := m.index(segment, int(tag["markttag"]))
	var regionsniveau := float(modell["region"]["nachfrage_grundfaktor"].get(region, 1.0))
	var schwerpunkte: Array = kanon["regionen"].get(region, {}).get("nachfrage_schwerpunkt", [])
	var schwerpunkt := 1.0 + float(modell["region"]["schwerpunktzuschlag"]) * 2 if segment in schwerpunkte else 1.0
	var saison_nachfrage := 1.0 + (KernBewertung.saisonfaktor(segment, int(tag["monat"]), modell) - 1.0) \
		* float(modell["saison"]["nachfrage_amplitude_faktor"])
	var ursachenwirkung := 1.0 + (float(idx["wert"]) - 1.0) * float(modell["marktindex"]["wirkt_auf_nachfrage_faktor"])
	var saett := m.saettigung(segment, region, int(tag["markttag"]))
	var wert := float(modell["nachfrage"]["grundniveau"]) * regionsniveau * schwerpunkt * saison_nachfrage \
		* ursachenwirkung * m.trend(segment, int(tag["spieljahr"])) * saett
	return {"wert": maxf(0.15, wert), "ursachen": idx["ursachen"], "saettigung": saett}


static func preisklassenfaktor(preis_eur: float, modell: Dictionary) -> float:
	var punkte: Array = modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"]
	if preis_eur <= float(punkte[0][0]):
		return float(punkte[0][1])
	for i in range(punkte.size() - 1):
		var x1 := float(punkte[i][0])
		var y1 := float(punkte[i][1])
		var x2 := float(punkte[i + 1][0])
		var y2 := float(punkte[i + 1][1])
		if preis_eur <= x2:
			var anteil := (preis_eur - x1) / (x2 - x1) if x2 > x1 else 0.0
			return y1 + anteil * (y2 - y1)
	return float(punkte[-1][1])


static func p_ohne_abweichung(f: Dictionary, preis_eur: float, tag: Dictionary, m: KernMarkt,
		modell: Dictionary, kanon: Dictionary, reputation: float = 1.0) -> float:
	var cfg: Dictionary = modell["verkaufswahrscheinlichkeit"]
	var nachfrage := nachfrage_index(f["segment"], f["region"], tag, m, modell, kanon)
	var sicht: Dictionary = cfg["sichtbarkeit"]
	var summe := 0.0
	for k in f["kanaele"]:
		summe += float(sicht["kanal"].get(k, 0.0))
	var sichtbarkeit := minf(float(sicht["summe_deckel"]), summe)
	if int(f["fotos"]) >= int(sicht["fotos_gut_ab_anzahl"]):
		sichtbarkeit *= float(sicht["faktor_fotos_gut"])
	elif int(f["fotos"]) > 0:
		sichtbarkeit *= float(sicht["faktor_wenige_fotos"])
	else:
		sichtbarkeit *= float(sicht["faktor_ohne_fotos"])
	if not f["historie_offengelegt"]:
		sichtbarkeit *= float(sicht["faktor_historie_nicht_offengelegt"])
	if not f["beschreibung_vollstaendig"]:
		sichtbarkeit *= float(sicht["faktor_beschreibung_unvollstaendig"])
	var g: Array = cfg["reputationsfaktor_grenzen"]
	var rep := minf(float(g[1]), maxf(float(g[0]), reputation))
	return float(cfg["p0"]) * float(nachfrage["wert"]) * sichtbarkeit * rep \
		* preisklassenfaktor(preis_eur, modell) \
		* float(cfg["antriebsfaktor"].get(f["antrieb"], 1.0)) \
		* float(cfg["zustandsfaktor"][str(KernBewertung.zustandsstufe_gesamt(f))])


static func verkaufswahrscheinlichkeit(f: Dictionary, preis_eur: float, tag: Dictionary, m: KernMarkt,
		modell: Dictionary, kanon: Dictionary, reputation: float = 1.0) -> Dictionary:
	var cfg: Dictionary = modell["verkaufswahrscheinlichkeit"]
	var bewertung := KernBewertung.marktwert(f, tag, m, modell, kanon)
	var niveau: float = bewertung["inseratsniveau_eur"]
	if cfg.get("vertrauen_hebt_inseratsniveau", false):
		niveau *= 1.0 + vertrauensbonus(f, modell)
	var abweichung := (preis_eur - niveau) / niveau if niveau > 0 else 0.0
	var p_basis := p_ohne_abweichung(f, preis_eur, tag, m, modell, kanon, reputation)
	var p := p_basis * exp(-float(cfg["k"]) * abweichung)
	var untergrenze := float(cfg["p0"]) * float(cfg["p_untergrenze_anteil_von_p0"])
	if preis_eur > niveau * float(modell["exploitschutz"]["inseratspreis_deckel_faktor"]):
		p = untergrenze
	p = maxf(untergrenze, minf(float(cfg["p_deckel"]), p))
	return {"p": p, "abweichung": abweichung, "inseratsniveau_eur": niveau,
		"marktwert_eur": bewertung["marktwert_eur"], "label": preislabel(preis_eur, niveau, modell)["label"]}


## Inseratspreis, bei dem die erwartete Standzeit dem Ziel entspricht (preissim.inseratspreis_vorschlag,
## hier nur der Preis; die Prognose rechnet die Darstellung bei Bedarf mit verkaufswahrscheinlichkeit).
static func inseratspreis_vorschlag(f: Dictionary, tag: Dictionary, m: KernMarkt, modell: Dictionary,
		kanon: Dictionary, ziel_standzeit_markttage: int = 0) -> Dictionary:
	var bewertung := KernBewertung.marktwert(f, tag, m, modell, kanon)
	var niveau: float = bewertung["inseratsniveau_eur"]
	var cfg: Dictionary = modell["verkaufswahrscheinlichkeit"]
	var ziel := ziel_standzeit_markttage if ziel_standzeit_markttage != 0 else int(cfg["zielstandzeit_markttage"])
	var p_ziel := 1.0 / maxi(1, ziel)
	var p_basis := p_ohne_abweichung(f, niveau, tag, m, modell, kanon)
	var preis := niveau
	if p_basis > 0:
		var abweichung := -log(p_ziel / p_basis) / float(cfg["k"])
		abweichung = maxf(-0.25, minf(0.25, abweichung))
		preis = niveau * (1.0 + abweichung)
	return {"inseratspreis_eur": preis, "inseratsniveau_eur": niveau, "marktwert_eur": bewertung["marktwert_eur"],
		"label": preislabel(preis, niveau, modell)["label"]}
