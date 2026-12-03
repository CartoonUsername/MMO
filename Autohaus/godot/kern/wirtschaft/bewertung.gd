class_name KernBewertung
extends RefCounted
## Marktwert eines Fahrzeugs mit allen Teilfaktoren (K1). Spiegel von tools/preissim.py
## (alterskurve bis marktwert). Rechenreihenfolge bewusst wie dort, damit beide Seiten
## bitgleich bleiben. Ein Fahrzeug ist ein Dictionary mit den Feldern von preissim.Fahrzeug;
## fehlende Felder fuellt fahrzeug() mit denselben Vorgaben.

const STANDARDZUSTAND := {"motor": 2, "getriebe": 2, "karosserie": 2, "fahrwerk": 2, "bremsen": 2,
	"reifen": 2, "elektrik": 2, "innenraum": 2, "lack": 2}
const VORGABEN := {"segment": "kompaktklasse", "marke": "vorlander", "antrieb": "benzin",
	"alter_jahre": 6.0, "km": 84000, "ausstattung": ["basis"], "region": "walbek",
	"unfall": "keine", "unfall_reparaturkosten_eur": 0.0, "unfall_offengelegt": true,
	"tacho_manipuliert": false, "tacho_nachgewiesen": false, "km_echt": null,
	"historienluecken": 0, "vorbesitzer": 2, "hu_gueltig": true, "hu_markttage_seit": 500,
	"hu_ueberfaellig": false, "scheckheft": false, "batteriezustand": "belegt_mittel",
	"wasserschaden": false, "aufbereitung": "keine", "fotos": 0, "historie_offengelegt": false,
	"beschreibung_vollstaendig": false, "kanaele": ["hof"], "einkaufsquelle": "privatinserat",
	"einkaufspreis_eur": 0.0, "notloesungen": 0, "gewaehrleistung_verkuerzt": false,
	"garantie_enthalten": false, "gutachten_vorhanden": false}


## Nachschlagetabellen aus dem rohen Kanon, wie preissim.lade_kanon_daten (Reihenfolge bleibt).
## AP115 (wie spiel_ref.kanon_sicht): Eintraege mit "schalter" (Kanon-Vorschlag w14_fahrzeugvielfalt) nur, wenn der
## Schalter in konfig an ist; ohne konfig also der Kanon wie vor AP115 (10 Segmente, 8 Marken). "marken_zusatz" eines
## neuen Segments haengt es an die Segmentliste bestehender Marken an.
static func kanon_tabellen(roh: Dictionary, konfig: Dictionary = {}) -> Dictionary:
	var t := {"segmente": {}, "marken": {}, "regionen": {}}
	for s in roh["segmente"]:
		if _an(s, konfig):
			t["segmente"][s["id"]] = s
	for m in roh["marken"]:
		if _an(m, konfig):
			t["marken"][m["id"]] = m
	for sid in t["segmente"]:
		for mid in t["segmente"][sid].get("marken_zusatz", []):
			if t["marken"].has(mid) and not (sid in t["marken"][mid]["segmente"]):
				var neu: Dictionary = t["marken"][mid].duplicate()
				neu["segmente"] = (t["marken"][mid]["segmente"] as Array) + [sid]
				t["marken"][mid] = neu
	for mid in t["marken"]:
		var liste: Array = t["marken"][mid]["segmente"]
		if liste.any(func(sg): return not t["segmente"].has(sg)):
			var neu: Dictionary = t["marken"][mid].duplicate()
			neu["segmente"] = liste.filter(func(sg): return t["segmente"].has(sg))
			t["marken"][mid] = neu
	for r in roh["welt"]["regionen"]:
		t["regionen"][r["id"]] = r
	return t


static func _an(eintrag: Dictionary, konfig: Dictionary) -> bool:
	var schalter := str(eintrag.get("schalter", ""))
	return schalter == "" or bool(konfig.get(schalter, false))


static func fahrzeug(werte: Dictionary = {}) -> Dictionary:
	var f: Dictionary = VORGABEN.duplicate(true)
	f["zustand"] = STANDARDZUSTAND.duplicate()
	for k in werte:
		f[k] = werte[k]
	for b in f["zustand"]:
		f["zustand"][b] = int(f["zustand"][b])
	return f


static func zustandsstufe_gesamt(f: Dictionary) -> int:
	var m := 0
	for b in f["zustand"]:
		m = maxi(m, int(f["zustand"][b]))
	return m


static func fahrbereit(f: Dictionary) -> bool:
	return zustandsstufe_gesamt(f) < 5


## Stichtag aus einem Markttag (preissim.tag_aus_markttag).
static func tag_aus_markttag(markttag: int, modell: Dictionary) -> Dictionary:
	var z: Dictionary = modell["zeit"]
	return tag_aus_spieltag(markttag / int(z["marktzeit_faktor"]) + 1, modell)


static func tag_aus_spieltag(spieltag: int, modell: Dictionary) -> Dictionary:
	var z: Dictionary = modell["zeit"]
	var n := maxi(1, spieltag)
	var monatsindex: int = ((n - 1) / int(z["spieltage_je_monat"]) + 9) % 12
	return {"spieltag": n, "markttag": (n - 1) * int(z["marktzeit_faktor"]), "monat": monatsindex + 1,
		"spieljahr": (n - 1) / int(z["spieltage_je_jahr"]) + 1}


static func alterskurve(alter_jahre: float, segment: String, antrieb: String, marke: Variant,
		modell: Dictionary, kanon: Dictionary) -> float:
	var cfg: Dictionary = modell["alterskurve"]
	var klasse: String = kanon["segmente"][segment]["wertverlust_klasse"]
	var k_seg: float = cfg["klassenfaktor"][klasse]
	var k_marke := 1.0
	if marke != null:
		k_marke = cfg["markenfaktor"][kanon["marken"][marke]["wertverlust_tendenz"]]
	var alter := maxf(0.0, alter_jahre)
	var gesamt := k_seg * k_marke
	var verlust1 := minf(0.6, float(cfg["verlust_jahr_eins"]) * gesamt * _k_antrieb(cfg, antrieb, 1.0))
	if alter <= 1.0:
		return 1.0 - verlust1 * alter
	var wert := 1.0 - verlust1
	var jahr := 1.0
	while jahr < alter:
		var schritt := minf(1.0, alter - jahr)
		var naechstes := jahr + 1
		var rate: float
		if naechstes <= 5:
			rate = cfg["verfall_jahr_2_bis_5"]
		elif naechstes <= 12:
			rate = cfg["verfall_jahr_6_bis_12"]
		else:
			rate = cfg["verfall_ab_jahr_13"]
		rate = minf(0.45, rate * gesamt * _k_antrieb(cfg, antrieb, naechstes))
		wert *= pow(1.0 - rate, schritt)
		jahr = naechstes
	var old: Dictionary = cfg["oldtimer"]
	if alter >= float(old["ab_jahr"]) and segment in old["nur_bei_segmenten"]:
		var darueber := alter - float(old["ab_jahr"])
		wert *= minf(float(old["deckel_faktor"]), pow(1.0 + float(old["wiederanstieg_je_jahr"]), darueber))
	return maxf(0.0, wert)


static func _k_antrieb(cfg: Dictionary, antrieb: String, jahr: float) -> float:
	var a: Dictionary = cfg["antriebsfaktor"]
	if antrieb == "elektro":
		return float(a["elektro_bis_jahr_4"]) if jahr <= 4 else float(a["elektro_ab_jahr_5"])
	return float(a.get(antrieb, 1.0))


static func kilometerfaktor(km: int, alter_jahre: float, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["kilometer"]
	var norm: float = float(cfg["normlaufleistung_je_jahr"]) * maxf(0.0, alter_jahre)
	var delta := float(km) - norm
	var faktor: float
	if delta <= 0:
		faktor = 1.0 + minf(float(cfg["zuschlag_deckel"]), float(cfg["zuschlag_je_10000km_unter_norm"]) * (-delta) / 10000.0)
	else:
		var grenze := maxf(0.0, 150000.0 - norm)
		var teil1 := minf(delta, grenze)
		var teil2 := maxf(0.0, delta - teil1)
		faktor = 1.0 - float(cfg["abschlag_je_10000km_bis_150000"]) * teil1 / 10000.0 \
			- float(cfg["abschlag_je_10000km_ab_150000"]) * teil2 / 10000.0
	for schwelle in cfg["schwellen_km"]:
		if km >= int(schwelle):
			faktor *= (1.0 - float(cfg["schwellenabschlag"]))
	return maxf(float(cfg["faktor_untergrenze"]), faktor)


static func optikfaktor(f: Dictionary, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["zustand"]
	var abschlag := 0.0
	for bauteil in cfg["optikbauteile"]:
		if str(bauteil).begins_with("_"):
			continue
		var stufe := int(f["zustand"].get(bauteil, 2))
		abschlag += float(cfg["optikbauteile"][bauteil]) * float(cfg["optikabschlag_je_stufe"][str(stufe)])
	var g: Array = cfg["optikfaktor_grenzen"]
	return minf(float(g[1]), maxf(float(g[0]), 1.0 - abschlag))


static func ausstattungsfaktor(f: Dictionary, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["ausstattung"]
	var zuschlag := 0.0
	for gruppe in f["ausstattung"]:
		if gruppe == "sonderaufbau" and not (f["segment"] in cfg["sonderaufbau_nur_segmente"]):
			continue
		zuschlag += float(cfg["zuschlag"].get(gruppe, 0.0))
	zuschlag = minf(float(cfg["deckel"]), zuschlag)
	var rest := maxf(float(cfg["alterungsrest_min"]), 1.0 - float(cfg["alterungsabschlag_je_jahr"]) * float(f["alter_jahre"]))
	return 1.0 + zuschlag * rest


static func antriebsfaktor(f: Dictionary, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["antrieb"]
	var faktor := float(cfg["preisfaktor"].get(f["antrieb"], 1.0))
	var bat: Dictionary = cfg["batteriezustand"]
	if f["antrieb"] in bat["gilt_fuer"]:
		faktor *= float(bat.get(f["batteriezustand"], bat["unbelegt"]))
	if f["antrieb"] == "diesel" and f["region"] in cfg["diesel_umweltzone_regionen"]:
		faktor *= float(cfg["diesel_umweltzone_faktor"])
	return faktor


static func saisonfaktor(segment: String, monat: int, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["saison"]
	var amplitude := float(cfg["amplitude"].get(segment, cfg["amplitude"]["standard"]))
	var hoch := float(cfg["hochmonat"].get(segment, cfg["hochmonat"]["standard"]))
	return 1.0 + amplitude * cos(2 * PI * (float(monat) - hoch) / 12.0)


static func regionsfaktor(segment: String, region: String, modell: Dictionary, kanon: Dictionary) -> float:
	var cfg: Dictionary = modell["region"]
	var faktor := float(cfg["grundfaktor"].get(region, 1.0))
	var schwerpunkte: Array = kanon["regionen"].get(region, {}).get("nachfrage_schwerpunkt", [])
	if segment in schwerpunkte:
		faktor *= (1.0 + float(cfg["schwerpunktzuschlag"]))
	else:
		faktor *= (1.0 - float(cfg["nichtschwerpunktabschlag"]))
	var g: Array = cfg["faktor_grenzen"]
	return minf(float(g[1]), maxf(float(g[0]), faktor))


static func historienfaktor(f: Dictionary, modell: Dictionary) -> float:
	var cfg: Dictionary = modell["historie"]
	var faktor := 1.0
	if f["unfall"] != "keine" and f["unfall_offengelegt"]:
		if f["unfall"] == "bagatelle" and float(f["unfall_reparaturkosten_eur"]) <= float(cfg["unfall_deklariert"]["bagatellgrenze_reparaturkosten_eur"]):
			faktor *= 1.0
		else:
			faktor *= float(cfg["unfall_deklariert"].get(f["unfall"], 1.0))
	if f["tacho_nachgewiesen"]:
		faktor *= float(cfg["tachomanipulation"]["faktor_nach_nachweis"])
	if int(f["historienluecken"]) > 0:
		faktor *= maxf(float(cfg["historienluecke"]["faktor_untergrenze"]),
			pow(float(cfg["historienluecke"]["faktor_je_luecke"]), int(f["historienluecken"])))
	if cfg["vorbesitzer"]["wirkt_auf_preis"]:
		if int(f["vorbesitzer"]) >= 5:
			faktor *= float(cfg["vorbesitzer"]["faktor_ab_5"])
		elif int(f["vorbesitzer"]) >= 3:
			faktor *= float(cfg["vorbesitzer"]["faktor_3_bis_4"])
	var hu: Dictionary = cfg["hu"]
	if not f["hu_gueltig"]:
		faktor *= float(hu["faktor_ohne_gueltige_hu"])
	elif f["hu_ueberfaellig"]:
		faktor *= float(hu["faktor_ueberfaellig"])
	elif int(f["hu_markttage_seit"]) <= int(hu["frisch_bis_markttage"]):
		faktor *= float(hu["faktor_frisch"])
	if f["scheckheft"]:
		faktor *= float(cfg["scheckheft_vollstaendig_faktor"])
	if f["wasserschaden"]:
		faktor *= float(cfg["wasserschaden_faktor"])
	return faktor


static func bodenwert(f: Dictionary, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["bodenwert"]
	var anker := float(kanon["segmente"][f["segment"]]["neupreis_anker_eur"])
	var schrott := minf(float(cfg["schrottwert_max_eur"]), maxf(float(cfg["schrottwert_min_eur"]), float(cfg["schrottwert_anteil_am_anker"]) * anker))
	var nutz := float(cfg["nutzwertfaktor"].get(f["segment"], 1.0))
	return {"schrottwert": schrott, "bodenwert": float(cfg["basis_eur"]) * nutz + schrott}


static func reparaturkosten(f: Dictionary, bauteil: String, qualitaetsstufe: String, werkstatt: String,
		stufe: Variant, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["reparatur"]
	var s := int(stufe if stufe != null else f["zustand"].get(bauteil, 2))
	var stufenfaktor := float(cfg["stufenfaktor"][str(s)])
	if stufenfaktor == 0.0:
		return {"teile_eur": 0.0, "arbeit_eur": 0.0, "gesamt_eur": 0.0, "stunden": 0.0, "dauer_markttage": 0.0, "stufe_nachher": s}
	var teile := float(cfg["teile_basis_eur"][bauteil]) \
		* float(cfg["segment_teilefaktor"][f["segment"]]) \
		* float(cfg["teile_basis_eur"].get("_", 1.0)) \
		* float(modell["marke"]["teilefaktor"][kanon["marken"][f["marke"]]["teilepreise"]]) \
		* stufenfaktor * float(cfg["qualitaetsfaktor"][qualitaetsstufe])
	var stunden := float(cfg["arbeitsstunden_stufe4"][bauteil]) * stufenfaktor
	var satz := float(cfg["stundensatz_eur"][werkstatt])
	if f["antrieb"] in ["elektro", "plugin_hybrid", "vollhybrid", "mild_hybrid"]:
		satz *= (1.0 + float(cfg["hochvolt_aufschlag"]))
	var arbeit := stunden * satz
	return {"teile_eur": teile, "arbeit_eur": arbeit, "gesamt_eur": teile + arbeit, "stunden": stunden,
		"dauer_markttage": stunden * float(cfg["durchlaufzeit_markttage_je_stunde"]),
		"stufe_nachher": int(cfg["zielstufe_nach_reparatur"]) if qualitaetsstufe != "notloesung" else 3}


static func maengelabzug(f: Dictionary, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var cfg: Dictionary = modell["zustand"]
	var summe := 0.0
	var posten: Array = []
	for bauteil in cfg["technikbauteile"]:
		var stufe := int(f["zustand"].get(bauteil, 2))
		if stufe <= 2:
			continue
		var kosten: float = reparaturkosten(f, bauteil, "standard", "fremd_frei", stufe, modell, kanon)["gesamt_eur"]
		var betrag := kosten * float(cfg["maengelabzug_faktor"])
		summe += betrag
		posten.append([bauteil, betrag])
	return {"summe_eur": summe, "posten": posten}


static func marktwert(f: Dictionary, tag: Dictionary, m: KernMarkt, modell: Dictionary, kanon: Dictionary) -> Dictionary:
	var anker := float(kanon["segmente"][f["segment"]]["neupreis_anker_eur"])
	var f_niveau := float(modell["niveau"]["faktor_anker_zu_marktwert"])
	var f_alter := alterskurve(float(f["alter_jahre"]), f["segment"], f["antrieb"], f["marke"], modell, kanon)
	var f_km := kilometerfaktor(int(f["km"]), float(f["alter_jahre"]), modell)
	var grundwert := anker * f_niveau * f_alter * f_km
	var boden := bodenwert(f, modell, kanon)
	if fahrbereit(f):
		grundwert = maxf(grundwert, boden["bodenwert"])
	var f_optik := optikfaktor(f, modell)
	var f_ausstattung := ausstattungsfaktor(f, modell)
	var f_antrieb := antriebsfaktor(f, modell)
	var f_marke := float(modell["marke"]["preisfaktor"].get(f["marke"], 1.0))
	var f_saison := saisonfaktor(f["segment"], int(tag["monat"]), modell)
	var f_region := regionsfaktor(f["segment"], f["region"], modell, kanon)
	var f_historie := historienfaktor(f, modell)
	var idx := m.index(f["segment"], int(tag["markttag"]), f["marke"])
	var idx_antrieb := m.index_antrieb(f["antrieb"], int(tag["markttag"]))
	var nachfrage_roh: float = float(idx["wert"]) * idx_antrieb * m.trend(f["segment"], int(tag["spieljahr"]))
	var elast := float(modell["nachfrage"]["preiselastizitaet_auf_wert"])
	var f_nachfrage := 1.0 + elast * (nachfrage_roh - 1.0)
	var wert := grundwert * f_optik * f_ausstattung * f_antrieb * f_marke * f_saison * f_region * f_historie * f_nachfrage
	var abzug := maengelabzug(f, modell, kanon)
	var deckel := float(modell["zustand"]["maengelabzug_deckel_anteil_am_wert"]) * wert
	var abzug_wirksam := minf(float(abzug["summe_eur"]), deckel)
	var nach := maxf(float(boden["schrottwert"]), wert - abzug_wirksam)
	return {
		"marktwert_eur": nach,
		"inseratsniveau_eur": nach * (1.0 + float(modell["niveau"]["inseratspuffer_markt"])),
		"neupreis_anker_eur": anker,
		"faktoren": {"niveau": f_niveau, "alter": f_alter, "kilometer": f_km, "optik": f_optik,
			"ausstattung": f_ausstattung, "antrieb": f_antrieb, "marke": f_marke, "saison": f_saison,
			"region": f_region, "historie": f_historie, "nachfrage": f_nachfrage},
		"grundwert_eur": grundwert,
		"wert_vor_maengeln_eur": wert,
		"maengelabzug_eur": abzug_wirksam,
		"bodenwert_eur": boden["bodenwert"],
		"schrottwert_eur": boden["schrottwert"],
		"marktursachen": idx["ursachen"],
		"nachfrage_roh": nachfrage_roh,
	}
