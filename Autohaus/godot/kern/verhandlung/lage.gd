class_name KernVerhandlungLage
extends RefCounted
## Gespraechslagen fuer das Verkaufsgespraech (K2): Kunde, Posten, Einwaende, Untergrenze.
## Spiegel von tools/verhandlungssim.py (erzeuge_kunde, _posten, _einwandkandidaten,
## erzeuge_lagen). Eine Lage ist ein Dictionary mit denselben Feldern wie verhandlungssim.Lage.

const BELEGE_IMMER := ["historie", "kalkulationsblatt", "ausstattungsvergleich", "standzeitnachweis",
	"profilmessung", "lackmessung", "bewertungsblatt"]
const PRIVATTYPEN := ["schnaeppchenjaeger", "familie", "berufspendler", "erstkaeufer", "rentnerpaar",
	"enthusiast", "unentschlossener", "misstrauischer_pruefer", "rueckgabe_trickser", "oldtimer_sammler"]
const B2B_TYPEN := ["haendler_konkurrent", "exporthaendler"]


static func kanal_typen() -> Dictionary:
	return {
		"laufkunde": PRIVATTYPEN + ["handwerksbetrieb"],
		"onlineboerse_anfrage": PRIVATTYPEN + ["handwerksbetrieb", "pflegedienst", "firmenflotte", "fahrschule"],
		"telefonanfrage": PRIVATTYPEN + ["handwerksbetrieb"],
		"anzeigenblatt": ["rentnerpaar", "oldtimer_sammler", "erstkaeufer", "unentschlossener", "schnaeppchenjaeger"],
		"empfehlung": PRIVATTYPEN,
		"wiederkauf": PRIVATTYPEN + ["pflegedienst", "fahrschule", "handwerksbetrieb"],
		"flottenanfrage": ["firmenflotte", "fahrschule", "pflegedienst", "handwerksbetrieb"],
		"haendleranfrage": ["haendler_konkurrent"],
		"exportanfrage": ["exporthaendler"],
	}


static func _g(teile: Array) -> float:
	return KernMarkt.gleichverteilt(teile)


static func nach_id(liste: Array) -> Dictionary:
	var d := {}
	for e in liste:
		d[e["id"]] = e
	return d


static func belege(f: Dictionary, seed: String, nummer: int) -> Dictionary:
	var vorhanden := {}
	for b in BELEGE_IMMER:
		vorhanden[b] = true
	if f["scheckheft"]:
		vorhanden["scheckheft"] = true
	if f["hu_gueltig"]:
		vorhanden["hu_berichte"] = true
	if f["gutachten_vorhanden"]:
		vorhanden["gutachten"] = true
	if _g([seed, nummer, "werkstattrechnung"]) < 0.6:
		vorhanden["werkstattrechnungen"] = true
	return vorhanden


static func passung(f: Dictionary, kt: Dictionary, u: float) -> float:
	var grund := 0.25 + 0.5 * u
	if f["segment"] in kt["bevorzugte_segmente"]:
		grund = minf(1.0, grund + 0.35)
	return grund


static func erzeuge_kunde(seed: String, nummer: int, f: Dictionary, vd: Dictionary) -> Dictionary:
	var s := [seed, "kunde", nummer]
	var quellen := {}
	for q in vd["anfragequellen"]:
		quellen[q["id"]] = float(q["anteil_prozent"])
	var quelle := KernHandel.waehle(quellen, _g(s + ["quelle"]))
	var qd: Dictionary = nach_id(vd["anfragequellen"])[quelle]
	var alle := {}
	for k in vd["kundentypen"]:
		alle[k["id"]] = float(k["anteil_am_kundenstrom"])
	var erlaubt: Array = kanal_typen().get(quelle, alle.keys())
	var auswahl := {}
	for t in erlaubt:
		auswahl[t] = alle[t]
	var typ := KernHandel.waehle(auswahl, _g(s + ["typ"]))
	var kt: Dictionary = nach_id(vd["kundentypen"])[typ]
	var geduld := maxi(1, int(floor(float(kt["geduld"]) * float(qd["geduld_faktor"]) + 0.5)))
	var vertrauen := int(kt["vertrauen_start"])
	var besuch := 1
	if quelle in ["empfehlung", "wiederkauf"]:
		vertrauen += 2
	if _g(s + ["besuch"]) < 0.18:
		besuch = 2
		vertrauen = maxi(0, vertrauen - 1)
	var schwellen := {}
	for zg in vd["zusatzgeschaefte"]:
		schwellen[zg["id"]] = _g(s + ["zusatz", zg["id"]])
	return {"nummer": nummer, "typ": typ, "geduld": geduld, "vertrauen": vertrauen,
		"vertrauen_schwelle": int(kt["vertrauen_schwelle_abschluss"]), "wissen": int(kt["wissen"]),
		"preissensibilitaet": float(kt["preissensibilitaet"]), "verhandlungsmarge": float(kt["verhandlungsmarge"]),
		"budget_eur": float(f["einkaufspreis_eur"]), "passung": passung(f, kt, _g(s + ["passung"])),
		"leitfeld": kt["leitfeld"], "quelle": quelle, "hat_altfahrzeug": _g(s + ["altwagen"]) < 0.42,
		"besuch": besuch, "zusatz_schwellen": schwellen}


static func preismodell_typ(typ: String, vd: Dictionary) -> String:
	return vd["preismodell_kundentyp_schluessel"].get(typ, typ)


static func betragsfaktor(zb_grund_eur: float, vd: Dictionary) -> float:
	var cfg: Dictionary = vd["gespraechskern"]["betragsskalierung"]
	var roh := zb_grund_eur / float(cfg["referenzwert_eur"]) if float(cfg["referenzwert_eur"]) > 0 else 1.0
	return maxf(float(cfg["faktor_min"]), minf(float(cfg["faktor_max"]), roh))


static func posten(f: Dictionary, kunde: Dictionary, zb_grund: float, vd: Dictionary, modell: Dictionary,
		tag: Dictionary, faktor: float) -> Array:
	var liste: Array = []
	var nach := nach_id(vd["zuschlaege_abzuege"])
	var nimm := func(zid: String) -> void:
		var z: Dictionary = nach[zid]
		var betrag: Variant = z.get("betrag_eur")
		if betrag != null:
			betrag = float(betrag) * faktor
		if betrag == null and z.has("prozent"):
			betrag = float(z["prozent"]) * zb_grund
		if betrag != null and float(betrag) != 0.0:
			liste.append([zid, float(betrag), z["sichtbarkeit_vor_abschluss"]])
	if f["scheckheft"]:
		nimm.call("serviceheft_lueckenlos")
	else:
		nimm.call("scheckheft_fehlt_abzug")
	if f["hu_gueltig"] and int(f["hu_markttage_seit"]) <= 60:
		nimm.call("hu_frisch")
	var hu_restmonate := maxf(0.0, float(modell["hu"]["intervall_monate"]) - int(f["hu_markttage_seit"]) / 30.0) \
		if f["hu_gueltig"] else 0.0
	if hu_restmonate < 6:
		nimm.call("hu_laeuft_bald_ab")
	if int(f["vorbesitzer"]) <= 2:
		nimm.call("ein_halter_weniger_als_erwartet")
	else:
		nimm.call("vorbesitzer_ueber_erwartung")
	if f["gutachten_vorhanden"]:
		nimm.call("gutachten_liegt_vor")
	if "winter" in f["ausstattung"]:
		nimm.call("winterradsatz_dabei")
	elif int(tag["monat"]) >= 9 or int(tag["monat"]) <= 3:
		nimm.call("winterreifen_fehlen")
	if f["unfall"] in ["leicht", "mittel", "schwer"]:
		nimm.call("unfall_im_gutachten")
	if int(f["historienluecken"]) >= 1:
		nimm.call("historienluecke")
	if int(f["zustand"].get("reifen", 2)) >= 3:
		nimm.call("reifen_unter_drei_mm")
	if int(f["zustand"].get("lack", 2)) >= 3 or f["unfall"] != "keine":
		nimm.call("nachlackierung_gemessen")
	if int(f["notloesungen"]) >= 1:
		nimm.call("notloesung_sichtbar")
	if int(kunde["besuch"]) >= 2:
		nimm.call("zweiter_besuch_ohne_abschluss")
	if kunde["quelle"] == "wiederkauf":
		nimm.call("stammkundenbindung")
	return liste


static func einwandkandidaten(f: Dictionary, kunde: Dictionary, lage: Dictionary, vd: Dictionary,
		modell: Dictionary) -> Array:
	var kt: Dictionary = nach_id(vd["kundentypen"])[kunde["typ"]]
	var katalog := nach_id(vd["einwaende"])
	var label: String = KernHandel.preislabel(lage["schildpreis_eur"], lage["inseratsniveau_eur"], modell)["label"]
	var norm := float(modell["kilometer"]["normlaufleistung_je_jahr"]) * maxf(1.0, float(f["alter_jahre"]))
	var hu_restmonate := maxf(0.0, float(modell["hu"]["intervall_monate"]) - int(f["hu_markttage_seit"]) / 30.0) \
		if f["hu_gueltig"] else 0.0
	var kandidaten: Array = []
	var lfd := 0
	for eid in kt["einwaende"]:
		if not katalog.has(eid):
			continue
		if _erfuellt(katalog[eid]["ausloeser"], f, kunde, lage, label, norm, hu_restmonate):
			kandidaten.append({"id": eid, "hart": bool(katalog[eid]["hart"]),
				"u": _g([lage["seed"], lage["nummer"], "einwandfolge", eid]), "lfd": lfd})
			lfd += 1
	# Harte zuerst, dann nach Seed-Folge; stabil wie Pythons sort.
	kandidaten.sort_custom(func(a, b):
		if a["hart"] != b["hart"]:
			return a["hart"]
		if a["u"] != b["u"]:
			return a["u"] < b["u"]
		return a["lfd"] < b["lfd"])
	var hoechstens := 1 + int(_g([lage["seed"], lage["nummer"], "einwandzahl"]) * 4)
	var gewaehlt: Array = []
	for k in kandidaten.slice(0, mini(4, hoechstens)):
		gewaehlt.append(k["id"])
	var pf: Variant = vd["gespraechskern"].get("preisfrage_immer")
	if pf != null and not (kunde["typ"] in pf["ausser_kundentypen"]) and not (pf["einwand"] in gewaehlt) \
			and katalog.has(pf["einwand"]):
		gewaehlt.append(pf["einwand"])
	return gewaehlt


static func _erfuellt(a: Dictionary, f: Dictionary, kunde: Dictionary, lage: Dictionary, label: String,
		norm: float, hu_restmonate: float) -> bool:
	if a.get("immer", false):
		return true
	var treffer := false
	if a.has("preislabel_in") and label in a["preislabel_in"]:
		treffer = true
	if a.has("oder_preislabel_in") and label in a["oder_preislabel_in"]:
		treffer = true
	if a.has("oder_preissensibilitaet_ab") and kunde["preissensibilitaet"] >= float(a["oder_preissensibilitaet_ab"]):
		treffer = true
	if a.has("kundentyp_in") and kunde["typ"] in a["kundentyp_in"]:
		treffer = true
	if a.has("leitfeld") and kunde["leitfeld"] == a["leitfeld"]:
		treffer = true
	if a.has("scheckheft") and bool(f["scheckheft"]) == bool(a["scheckheft"]):
		treffer = true
	if a.has("km_ueber_normlaufleistung_anteil") and float(f["km"]) >= norm * float(a["km_ueber_normlaufleistung_anteil"]):
		treffer = true
	if a.has("oder_historienluecken_ab") and int(f["historienluecken"]) >= int(a["oder_historienluecken_ab"]):
		treffer = true
	if a.has("historienluecken_ab") and int(f["historienluecken"]) >= int(a["historienluecken_ab"]):
		treffer = true
	if a.has("vorbesitzer_ab") and int(f["vorbesitzer"]) >= int(a["vorbesitzer_ab"]):
		treffer = true
	if a.has("standtage_ab") and int(lage["standtage"]) >= int(a["standtage_ab"]):
		treffer = true
	if a.has("hu_restmonate_unter") and hu_restmonate < float(a["hu_restmonate_unter"]):
		treffer = true
	if a.has("zustand_reifen_ab") and int(f["zustand"].get("reifen", 2)) >= int(a["zustand_reifen_ab"]):
		treffer = true
	if a.has("zustand_lack_ab") and int(f["zustand"].get("lack", 2)) >= int(a["zustand_lack_ab"]):
		treffer = true
	if a.has("reparatur_ohne_beleg") and not lage["belege_vorhanden"].has("werkstattrechnungen"):
		treffer = true
	if a.has("kunde_hat_altfahrzeug") and kunde["hat_altfahrzeug"]:
		treffer = true
	if a.has("inzahlungnahme_angeboten") and kunde["hat_altfahrzeug"]:
		treffer = true
	if a.has("runde_ab"):
		treffer = true
	if a.has("schritt"):
		treffer = treffer or kunde["typ"] in a.get("kundentyp_in", [])
	return treffer


## Eine Gespraechslage wie verhandlungssim.erzeuge_lagen fuer die Nummer i.
static func erzeuge_lage(i: int, seed: String, markt: KernMarkt, standardmarkt: KernMarkt, modell: Dictionary,
		kanon: Dictionary, vd: Dictionary) -> Dictionary:
	var tag := KernBewertung.tag_aus_markttag(1 + int(_g([seed, i, "tag"]) * 336), modell)
	var f := KernHandel.erzeuge_angebot(seed, i, tag, "walbek", modell, kanon)
	if not KernBewertung.fahrbereit(f):
		for b in f["zustand"]:
			f["zustand"][b] = mini(3, int(f["zustand"][b]))
	var grenze := KernKalkulation.max_einkaufspreis(f, tag, markt, standardmarkt, modell, kanon)
	f = grenze["fahrzeug_nach_arbeit"]
	f["aufbereitung"] = "standard"
	var ek := maxf(400.0, float(grenze["max_einkaufspreis_eur"]) * (0.93 + 0.07 * _g([seed, i, "ek"])))
	f["einkaufspreis_eur"] = ek
	f["fotos"] = 12
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	f["kanaele"] = ["hof", "onlineboerse"]
	var bewertung := KernBewertung.marktwert(f, tag, markt, modell, kanon)
	var mw: float = bewertung["marktwert_eur"]
	var niveau: float = bewertung["inseratsniveau_eur"]
	var schild: float = KernHandel.inseratspreis_vorschlag(f, tag, markt, modell, kanon)["inseratspreis_eur"]
	var standtage := int(pow(_g([seed, i, "standtage"]), 1.4) * 95)
	var satz: float = KernKalkulation.standkosten(1, f, mw, modell, kanon)["satz_eur_je_markttag"]
	var gewaehr: float = KernKalkulation.gewaehrleistungsrisiko(f, schild, true, modell)["ruecklage_eur"]
	var ziel: float = KernKalkulation.zielrohertrag(mw, modell)["betrag_eur"]
	var mindest := ziel * float(vd["gespraechskern"]["mindestrohertrag_anteil_vom_zielrohertrag"])
	var hebel := 1.0 / (1.0 - float(modell["steuern"]["faktor_in_der_marge"]))
	var untergrenze := ek + hebel * (float(grenze["reparatur_eur"]) + float(grenze["aufbereitung_eur"]) + gewaehr + mindest)
	var kunde := erzeuge_kunde(seed, i, f, vd)
	if kunde["typ"] in B2B_TYPEN:
		var gh: Dictionary = modell["grosshandel"]
		var gebot := maxf(0.0, mw * float(gh["gebot_anteil_am_marktwert"]) - float(gh["abzug_fix_eur"]))
		var kostendeckung := ek + hebel * (float(grenze["reparatur_eur"]) + float(grenze["aufbereitung_eur"]))
		if standtage >= int(gh["angebot_ab_markttage"]):
			untergrenze = gebot
		else:
			untergrenze = maxf(gebot, kostendeckung)
		gewaehr = 0.0
	var pt := preismodell_typ(kunde["typ"], vd)
	var ohne_deckel: float = KernHandel.zahlungsbereitschaft(pt, f, tag, null, kunde["passung"], false, markt,
		modell, kanon)["zahlungsbereitschaft_eur"]
	kunde["budget_eur"] = ohne_deckel * (0.95 + 0.27 * _g([seed, i, "budget2"]))
	var zb: float = KernHandel.zahlungsbereitschaft(pt, f, tag, kunde["budget_eur"], kunde["passung"], false, markt,
		modell, kanon)["zahlungsbereitschaft_eur"]
	var lage := {"nummer": i, "seed": seed, "fahrzeug": f, "tag": tag, "kunde": kunde, "marktwert_eur": mw,
		"inseratsniveau_eur": niveau, "schildpreis_eur": schild, "einkaufspreis_eur": ek,
		"reparatur_eur": float(grenze["reparatur_eur"]), "aufbereitung_eur": float(grenze["aufbereitung_eur"]),
		"standtage": standtage, "standkosten_bisher_eur": satz * standtage, "gewaehrleistung_eur": gewaehr,
		"untergrenze_eur": untergrenze, "zielrohertrag_eur": ziel, "zb_grund_eur": zb,
		"nebenkosten_eur": float(grenze["nebenkosten_eur"])}
	var zb_fin: float = KernHandel.zahlungsbereitschaft(pt, f, tag, kunde["budget_eur"], kunde["passung"], true, markt,
		modell, kanon)["zahlungsbereitschaft_eur"]
	lage["finanzierungsluft_eur"] = maxf(0.0, zb_fin - zb)
	lage["belege_vorhanden"] = belege(f, seed, i)
	lage["betragsfaktor"] = betragsfaktor(zb, vd)
	lage["posten"] = posten(f, kunde, zb, vd, modell, tag, lage["betragsfaktor"])
	lage["einwaende"] = einwandkandidaten(f, kunde, lage, vd, modell)
	var summe := 0.0
	for p in lage["posten"]:
		summe += p[1]
	lage["zb_max_eur"] = zb + summe
	lage["spanne_eur"] = lage["zb_max_eur"] - untergrenze
	return lage


## Gespraechslage aus einem echten Fahrzeug des Spiels (Spiegel von tools/spiel_ref.Spiel._lage_fuer).
static func lage_aus_fahrzeug(f_roh: Dictionary, ek_cent: int, reparatur_cent: int, standkosten_cent: int,
		schild_cent: int, standtage: int, nr: int, lage_seed: String, markt: KernMarkt, tag: Dictionary,
		modell: Dictionary, kanon: Dictionary, vd: Dictionary) -> Dictionary:
	var f: Dictionary = f_roh.duplicate(true)
	var ek := ek_cent / 100.0
	f["einkaufspreis_eur"] = ek
	var bewertung := KernBewertung.marktwert(f, tag, markt, modell, kanon)
	var mw: float = bewertung["marktwert_eur"]
	var niveau: float = bewertung["inseratsniveau_eur"]
	var schild := schild_cent / 100.0
	var reparatur := reparatur_cent / 100.0
	var gewaehr: float = KernKalkulation.gewaehrleistungsrisiko(f, schild, true, modell)["ruecklage_eur"]
	var ziel: float = KernKalkulation.zielrohertrag(mw, modell)["betrag_eur"]
	var mindest := ziel * float(vd["gespraechskern"]["mindestrohertrag_anteil_vom_zielrohertrag"])
	var hebel := 1.0 / (1.0 - float(modell["steuern"]["faktor_in_der_marge"]))
	var untergrenze := ek + hebel * (reparatur + gewaehr + mindest)
	var kunde := erzeuge_kunde(lage_seed, nr, f, vd)
	if kunde["typ"] in B2B_TYPEN:
		var gh: Dictionary = modell["grosshandel"]
		var gebot := maxf(0.0, mw * float(gh["gebot_anteil_am_marktwert"]) - float(gh["abzug_fix_eur"]))
		var kostendeckung := ek + hebel * reparatur
		untergrenze = gebot if standtage >= int(gh["angebot_ab_markttage"]) else maxf(gebot, kostendeckung)
		gewaehr = 0.0
	var pt := preismodell_typ(kunde["typ"], vd)
	var ohne: float = KernHandel.zahlungsbereitschaft(pt, f, tag, null, kunde["passung"], false, markt, modell, kanon)["zahlungsbereitschaft_eur"]
	kunde["budget_eur"] = ohne * (0.95 + 0.27 * _g([lage_seed, nr, "budget2"]))
	var zb: float = KernHandel.zahlungsbereitschaft(pt, f, tag, kunde["budget_eur"], kunde["passung"], false, markt, modell, kanon)["zahlungsbereitschaft_eur"]
	var lage := {"nummer": nr, "seed": lage_seed, "fahrzeug": f, "tag": tag, "kunde": kunde, "marktwert_eur": mw,
		"inseratsniveau_eur": niveau, "schildpreis_eur": schild, "einkaufspreis_eur": ek, "reparatur_eur": reparatur,
		"aufbereitung_eur": 0.0, "standtage": standtage, "standkosten_bisher_eur": standkosten_cent / 100.0,
		"gewaehrleistung_eur": gewaehr, "untergrenze_eur": untergrenze, "zielrohertrag_eur": ziel, "zb_grund_eur": zb,
		"nebenkosten_eur": 0.0}
	var zb_fin: float = KernHandel.zahlungsbereitschaft(pt, f, tag, kunde["budget_eur"], kunde["passung"], true, markt, modell, kanon)["zahlungsbereitschaft_eur"]
	lage["finanzierungsluft_eur"] = maxf(0.0, zb_fin - zb)
	lage["belege_vorhanden"] = belege(f, lage_seed, nr)
	lage["betragsfaktor"] = betragsfaktor(zb, vd)
	lage["posten"] = posten(f, kunde, zb, vd, modell, tag, lage["betragsfaktor"])
	lage["einwaende"] = einwandkandidaten(f, kunde, lage, vd, modell)
	var summe := 0.0
	for p in lage["posten"]:
		summe += p[1]
	lage["zb_max_eur"] = zb + summe
	lage["spanne_eur"] = lage["zb_max_eur"] - untergrenze
	return lage
