class_name KernSpiel
extends RefCounted
## Der Regelkern als Ganzes: Zustand plus befehl() und schritt() (Kapitel 04, 3.2 und 6).
## Spiegel von tools/spiel_ref.Spiel - jede Zahl muss gleich sein (Replay-Test).
## Geld im Zustand in ganzen Cent, in Ereignissen in ganzen Euro.

const KONFIG := {
	"startkasse_cent": 4850000, "region": "walbek", "angebote_je_spieltag": 3,
	"kanal": "onlineboerse", "kanaele": ["hof", "onlineboerse"], "fotos": 12,
	"kundentyp": "familie", "sichtpruefung_minuten": 20,
	"warnschwelle_markttage": 14, "bot_reserve_cent": 500000}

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
var zaehler := {"angebot": 0, "fahrzeug": 0, "auftrag": 0, "kunde": 0}
var _tagesbuch := {"einnahmen": 0, "ausgaben": 0}


func _init(p_seed: String, p_modell: Dictionary, kanon_roh: Dictionary, p_konfig: Dictionary = {}) -> void:
	seed = p_seed
	modell = p_modell
	kanon = KernBewertung.kanon_tabellen(kanon_roh)
	konfig = KONFIG.duplicate(true)
	konfig.merge(p_konfig, true)
	faktor = int(modell["zeit"]["marktzeit_faktor"])
	markt = KernMarkt.new(seed, modell, kanon)
	protokoll = KernProtokoll.new(kanon_roh)
	kasse_cent = int(konfig["startkasse_cent"])
	_neue_angebote()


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
	angebote = []
	for i in int(konfig["angebote_je_spieltag"]):
		zaehler["angebot"] += 1
		var nr: int = zaehler["angebot"]
		var f := KernHandel.erzeuge_angebot(seed, nr, tag, konfig["region"], modell, kanon)
		var mw: float = KernBewertung.marktwert(f, tag, markt, modell, kanon)["marktwert_eur"]
		var forderung := KernKalkulation.cent(_forderung(f, mw, nr, tag))
		var a := {"id": "a%d" % nr, "fahrzeug": f, "forderung_cent": forderung,
			"marktwert_cent": KernKalkulation.cent(mw), "geprueft": false}
		angebote.append(a)
		_schreibe("inserat_gesichtet", {"angebot": a["id"], "quelle": f["einkaufsquelle"], "fahrzeug": a["id"],
			"preisforderung_eur": eur(forderung), "verkaeufertyp": f["einkaufsquelle"]})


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
		_:
			ergebnis = {"ok": false, "grund": "unbekannter_befehl"}
	if ergebnis["ok"]:
		ergebnis["ereignisse"] = protokoll.ereignisse.slice(vorher)
	return ergebnis


func _pruefen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	var kosten := KernKalkulation.cent(float(modell["einkauf"]["pruefstufen"]["sichtpruefung"]["kosten_eur"]))
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	if kosten != 0:
		_buche(-kosten)
	a["geprueft"] = true
	var befunde: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(a["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
			befunde.append(bt)
	_schreibe("sichtpruefung_durchgefuehrt", {"fahrzeug": a["id"], "befunde": befunde,
		"dauer_minuten": int(konfig["sichtpruefung_minuten"])})
	return {"ok": true, "befunde": befunde}


func _kaufen(b: Dictionary) -> Dictionary:
	var a: Variant = _suche(angebote, b.get("angebot"))
	if a == null:
		return {"ok": false, "grund": "angebot_unbekannt"}
	var preis := int(b.get("preis_cent", 0))
	if preis < int(a["forderung_cent"]):
		return {"ok": false, "grund": "preis_zu_niedrig"}
	if preis > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	angebote.erase(a)
	_buche(-preis)
	zaehler["fahrzeug"] += 1
	var fid := "f%d" % zaehler["fahrzeug"]
	var f: Dictionary = a["fahrzeug"].duplicate(true)
	f["einkaufspreis_eur"] = preis / 100.0
	f["kanaele"] = konfig["kanaele"].duplicate()
	f["fotos"] = int(konfig["fotos"])
	f["historie_offengelegt"] = true
	f["beschreibung_vollstaendig"] = true
	bestand.append({"id": fid, "fahrzeug": f, "ek_cent": preis, "reparatur_cent": 0, "standkosten_cent": 0,
		"eingang_markttag": markttag, "inserat_cent": null, "angebot": a["id"], "_woche": 0})
	markt.melde_kauf(f["segment"], markttag)
	var mw: int = a["marktwert_cent"]
	_schreibe("fahrzeug_gekauft", {"fahrzeug": fid, "verkaeufer": a["id"], "quelle": f["einkaufsquelle"],
		"kaufpreis_eur": eur(preis), "marktwert_eur": eur(mw),
		"abschlag_prozent": KernRechnen.teile_gerundet((mw - preis) * 10000, mw) if mw != 0 else 0,
		"tag": spieltag()})
	return {"ok": true, "fahrzeug": fid}


func _reparieren(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var bauteil: String = str(b.get("bauteil", ""))
	if not KernBewertung.STANDARDZUSTAND.has(bauteil):
		return {"ok": false, "grund": "bauteil_unbekannt"}
	if int(p["fahrzeug"]["zustand"].get(bauteil, 2)) <= 2:
		return {"ok": false, "grund": "nicht_noetig"}
	for w in werkstatt:
		if w["fahrzeug"] == p["id"] and w["bauteil"] == bauteil:
			return {"ok": false, "grund": "schon_beauftragt"}
	var r := KernBewertung.reparaturkosten(p["fahrzeug"], bauteil, "standard", "eigene_werkstatt", null, modell, kanon)
	var kosten := KernKalkulation.cent(r["gesamt_eur"])
	if kosten > kasse_cent:
		return {"ok": false, "grund": "liquiditaet"}
	_buche(-kosten)
	p["reparatur_cent"] += kosten
	zaehler["auftrag"] += 1
	var wid := "w%d" % zaehler["auftrag"]
	var stunden := maxi(1, ceili(r["stunden"]))
	werkstatt.append({"id": wid, "fahrzeug": p["id"], "bauteil": bauteil, "kosten_cent": kosten,
		"rest_markttage": maxi(1, ceili(r["dauer_markttage"])), "stunden": stunden})
	_schreibe("werkstattauftrag_erstellt", {"auftrag": wid, "fahrzeug": p["id"], "bauteil": bauteil,
		"qualitaetsstufe": "standard", "kosten_geplant_eur": eur(kosten), "dauer_geplant_stunden": stunden})
	return {"ok": true, "auftrag": wid}


func _inserieren(b: Dictionary) -> Dictionary:
	var p: Variant = _suche(bestand, b.get("fahrzeug"))
	if p == null:
		return {"ok": false, "grund": "fahrzeug_unbekannt"}
	var preis := int(b.get("preis_cent", 0))
	if preis <= 0:
		return {"ok": false, "grund": "preis_ungueltig"}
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
	# 1. zeit
	if neuer_spieltag:
		_tag_abschliessen(spieltag() - 1)
		_schreibe("marktzeit_fortgeschritten", {"tag": spieltag(), "markttage": faktor, "faktor": faktor})
	var tag := _tag()
	var laufend := 0
	# 3. bestand: Standkosten
	for p in _nach_nummer(bestand):
		var wert: float = KernBewertung.marktwert(p["fahrzeug"], tag, markt, modell, kanon)["marktwert_eur"]
		var satz := KernKalkulation.cent(KernKalkulation.standkosten(1, p["fahrzeug"], wert, modell, kanon)["satz_eur_je_markttag"])
		_buche(-satz)
		laufend += satz
		p["standkosten_cent"] += satz
		p["_woche"] += satz
		if neuer_spieltag:
			var tage := mini(faktor, markttag - int(p["eingang_markttag"]))
			_schreibe("standkosten_verbucht", {"fahrzeug": p["id"], "markttage": tage,
				"satz_eur": eur(KernRechnen.teile_gerundet(p["_woche"], tage)), "betrag_eur": eur(p["_woche"])})
			p["_woche"] = 0
	# 4. werkstatt
	for w in _nach_nummer(werkstatt):
		w["rest_markttage"] -= 1
		if w["rest_markttage"] <= 0:
			var p: Dictionary = _suche(bestand, w["fahrzeug"])
			var ziel := int(modell["reparatur"]["zielstufe_nach_reparatur"])
			p["fahrzeug"]["zustand"][w["bauteil"]] = ziel
			werkstatt.erase(w)
			_schreibe("werkstattauftrag_abgeschlossen", {"auftrag": w["id"], "fahrzeug": w["fahrzeug"],
				"kosten_eur": eur(w["kosten_cent"]), "dauer_stunden": w["stunden"], "zustand_nachher": ziel,
				"nacharbeit_noetig": false})
	# 5. angebote
	if neuer_spieltag:
		_neue_angebote()
	# 6. kunden
	var in_werkstatt := {}
	for w in werkstatt:
		in_werkstatt[w["fahrzeug"]] = true
	for p in _nach_nummer(bestand):
		if p["inserat_cent"] == null or in_werkstatt.has(p["id"]):
			continue
		var chance: float = KernHandel.verkaufswahrscheinlichkeit(p["fahrzeug"], p["inserat_cent"] / 100.0, tag,
			markt, modell, kanon)["p"]
		if KernZufall.zufall(seed, "kunden", p["id"], markttag, 0) >= chance:
			continue
		_verkaufe(p)
	# 8. finanzen: Fruehwarnung, einmal je Spieltag
	if neuer_spieltag and laufend > 0:
		var schwelle := laufend * int(konfig["warnschwelle_markttage"])
		if kasse_cent < schwelle:
			# Bei negativer Kasse wird daraus 0 - darum gleich zu Pythons // (rundet anders).
			_schreibe("liquiditaetswarnung", {"liquiditaet_eur": eur(kasse_cent), "schwelle_eur": eur(schwelle),
				"tage_bis_zahlungsunfaehigkeit": maxi(0, kasse_cent / laufend),
				"vorschlaege": ["preise_senken", "an_grosshandel_abgeben", "einkauf_pausieren"]})
	return protokoll.ereignisse.slice(vorher)



func _verkaufe(p: Dictionary) -> void:
	var f: Dictionary = p["fahrzeug"]
	var markttage := markttag - int(p["eingang_markttag"])
	var nachlass := KernHandel.verhandlungsnachlass(KernZufall.zufall(seed, "kunden", p["id"], markttag, 1),
		markttage, konfig["kundentyp"], modell)
	var vk := KernKalkulation.cent(p["inserat_cent"] / 100.0 * (1.0 - nachlass))
	var steuer := KernKalkulation.cent(KernKalkulation.differenzbesteuerung(p["ek_cent"] / 100.0, vk / 100.0, modell)["umsatzsteuer_eur"])
	var ruecklage := KernKalkulation.cent(KernKalkulation.gewaehrleistungsrisiko(f, vk / 100.0, true, modell)["ruecklage_eur"])
	_buche(vk)
	_buche(-steuer)
	_buche(-ruecklage)
	zaehler["kunde"] += 1
	var kid := "k%d" % zaehler["kunde"]
	var rohertrag: int = vk - int(p["ek_cent"]) - int(p["reparatur_cent"])
	var bleibt: int = rohertrag - steuer - int(p["standkosten_cent"]) - ruecklage
	bestand.erase(p)
	markt.melde_verkauf(f["segment"], f["region"], markttag)
	verkauft.append({"id": p["id"], "kunde": kid, "vk_cent": vk, "ek_cent": p["ek_cent"],
		"reparatur_cent": p["reparatur_cent"], "standkosten_cent": p["standkosten_cent"], "steuer_cent": steuer,
		"ruecklage_cent": ruecklage, "rohertrag_cent": rohertrag, "bleibt_uebrig_cent": bleibt, "markttage": markttage})
	_schreibe("fahrzeug_verkauft", {"fahrzeug": p["id"], "kunde": kid, "verkaufspreis_eur": eur(vk),
		"einkaufspreis_eur": eur(p["ek_cent"]), "standtage": (markttage + faktor - 1) / faktor, "markttage": markttage,
		"rohertrag_eur": eur(rohertrag), "differenzbesteuerung": true, "kanal": konfig["kanal"]})


func _tag_abschliessen(tag_nr: int) -> void:
	var ein: int = _tagesbuch["einnahmen"]
	var aus: int = _tagesbuch["ausgaben"]
	protokoll.schreibe(tag_nr, markttag, "tag_abgeschlossen", {"tag": tag_nr, "einnahmen_eur": eur(ein),
		"ausgaben_eur": eur(aus), "ergebnis_eur": eur(ein - aus), "liquiditaet_eur": eur(kasse_cent)})
	_tagesbuch = {"einnahmen": 0, "ausgaben": 0}


## Kopie fuer die Darstellung (04 Abschnitt 3.2: nur lesen).
func zustand() -> Dictionary:
	return {"markttag": markttag, "spieltag": spieltag(), "kasse_cent": kasse_cent,
		"angebote": angebote.duplicate(true), "bestand": bestand.duplicate(true),
		"werkstatt": werkstatt.duplicate(true), "verkauft": verkauft.duplicate(true)}
