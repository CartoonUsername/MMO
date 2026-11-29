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
var _wochenbuch := {"ergebnis": 0, "verkaeufe": 0, "einkaeufe": 0}
var _quartalsbuch := {"ergebnis": 0, "umsatz": 0}


func _init(p_seed: String, p_modell: Dictionary, kanon_roh: Dictionary, p_konfig: Dictionary = {},
		p_quests: Dictionary = {}) -> void:
	seed = p_seed
	modell = p_modell
	kanon = KernBewertung.kanon_tabellen(kanon_roh)
	konfig = KONFIG.duplicate(true)
	konfig.merge(p_konfig, true)
	faktor = int(modell["zeit"]["marktzeit_faktor"])
	markt = KernMarkt.new(seed, modell, kanon)
	protokoll = KernProtokoll.new(kanon_roh)
	kasse_cent = int(konfig["startkasse_cent"])
	quests = KernRechnen.ganzzahlig(p_quests)
	for s in KernRechnen.ganzzahlig(kanon_roh.get("statistiken", [])):
		statistiken[s["id"]] = s
	if not quests.is_empty():
		_hof_uebernehmen()
	_neue_angebote()
	if not quests.is_empty():
		_pruefe_geschichte()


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
		_:
			ergebnis = {"ok": false, "grund": "unbekannter_befehl"}
	if ergebnis["ok"]:
		if not quests.is_empty():
			_pruefe_geschichte()
		ergebnis["ereignisse"] = protokoll.ereignisse.slice(vorher)
	return ergebnis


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
	_wochenbuch["einkaeufe"] += 1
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
		if not quests.is_empty() and (spieltag() - 1) % 7 == 0:
			_woche_abschliessen((spieltag() - 1) / 7)
		if not quests.is_empty() and (spieltag() - 1) % 84 == 0:
			_quartal_abschliessen((spieltag() - 1) / 84)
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
	# 4b. gutachten
	for g in gutachten.duplicate():
		g["rest"] -= 1
		if g["rest"] <= 0:
			gutachten.erase(g)
			_gutachten_fertig(g["fahrzeug"])
	# 4c. reklamationen, die heute faellig werden
	for r in reklamationen:
		if r["status"] == "geplant" and int(r["faellig_markttag"]) <= markttag:
			r["status"] = "offen"
			_schreibe("reklamation_eingegangen", {"reklamation": r["id"], "fahrzeug": r["fahrzeug"], "kunde": r["kunde"],
				"grund": "batterie", "tage_nach_verkauf": (markttag - int(r["verkauf_markttag"])) / faktor,
				"forderung_eur": eur(r["forderung_cent"])})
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
	# 9. geschichte
	if not quests.is_empty():
		var k3: Variant = kapitel.get(3)
		if k3 != null and not rivale_preiskampf and spieltag() >= int(k3["begonnen"]) + 3:
			rivale_preiskampf = true
			_schreibe("rivale_aufgetreten", {"person": "vera_halm", "anlass": "preiskampf", "fahrzeug": "",
				"wirkung": "kleinwagen_kompakte_minus_6_prozent"})
		_pruefe_geschichte()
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
	_quartalsbuch["umsatz"] += vk
	_wochenbuch["verkaeufe"] += 1
	_buche(-steuer)
	_buche(-ruecklage)
	zaehler["kunde"] += 1
	var kid := "k%d" % zaehler["kunde"]
	var rohertrag: int = vk - int(p["ek_cent"]) - int(p["reparatur_cent"])
	var bleibt: int = rohertrag - steuer - int(p["standkosten_cent"]) - ruecklage
	bestand.erase(p)
	markt.melde_verkauf(f["segment"], f["region"], markttag)
	if not quests.is_empty() and kapitel.has(3) and reklamationen.is_empty():
		reklamationen.append({"id": "r1", "fahrzeug": p["id"], "kunde": "k%d" % zaehler["kunde"],
			"verkauf_markttag": markttag, "faellig_markttag": markttag + 7 * faktor,
			"forderung_cent": ruecklage, "status": "geplant"})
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
	r["status"] = "erledigt"
	var kosten: int = int(r["forderung_cent"]) if loesung == "nacherfuellung" else 0
	_schreibe("reklamation_bearbeitet", {"reklamation": r["id"], "loesung": loesung, "kosten_eur": eur(kosten),
		"kunde_zufrieden": loesung == "nacherfuellung"})
	return {"ok": true}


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
