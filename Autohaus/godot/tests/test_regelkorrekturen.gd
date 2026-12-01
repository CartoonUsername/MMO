extends Testfall
## Code-Review 2026-12-01: Korrekturen an Markenvertrag, Winterlager und Rivalen (Schalter regelkorrekturen),
## gleich wie tools/test_spiel_ref.py Regelkorrekturen. SPIELMODUS_V17 behaelt das alte Verhalten fuer Replays.

var modell: Dictionary
var kanon_roh: Dictionary
var quests: Dictionary
var vd: Dictionary


func _init() -> void:
	modell = lade_json("res://daten/kern/preismodell.json")
	kanon_roh = lade_json("res://daten/kern/kanon.json")
	quests = lade_json("res://daten/kern/quests.json")
	vd = lade_json("res://daten/kern/verhandlung.json")


func _spiel(konfig: Dictionary = KernSpiel.SPIELMODUS) -> KernSpiel:
	var k := konfig.duplicate()
	k["rangaufstieg"] = false
	var s := KernSpiel.new("korrektur", modell, kanon_roh, k, quests, vd)
	s.kasse_cent = 1000000000
	return s


func test_eingelagert_ist_gesperrt() -> void:
	for paar in [[KernSpiel.SPIELMODUS, "eingelagert"], [KernSpiel.SPIELMODUS_V17, ""]]:
		var s := _spiel(paar[0])
		var p: Dictionary = s.bestand[0]
		p["inserat_cent"] = null
		pruefe_wahr(s.befehl({"art": "einlagern", "fahrzeug": p["id"]})["ok"], "einlagern")
		pruefe_gleich(s._blockiert(p), paar[1], "Sperre eingelagert")


func test_gesperrtes_rivalenangebot_bleibt() -> void:
	var s := _spiel()
	var p: Dictionary = s.bestand[0]
	s.rivalen["angebote"].append({"id": "v1", "rivale": KernAusbauDaten.RIVALEN["rivalen"][0]["id"], "fahrzeug": p["id"],
		"preis_cent": 100000, "bis_markttag": s.markttag + 70})
	p["gespraech"] = "g1"
	pruefe_gleich(s.befehl({"art": "rivalenangebot", "angebot": "v1"})["grund"], "im_gespraech")
	pruefe_gleich((s.rivalen["angebote"] as Array).size(), 1, "Angebot bleibt stehen")
	p.erase("gespraech")
	pruefe_wahr(s.befehl({"art": "rivalenangebot", "angebot": "v1"})["ok"], "danach annehmbar")
	pruefe_gleich((s.rivalen["angebote"] as Array).size(), 0)


func test_montag_ohne_ruhetag() -> void:
	var weg := {}
	for paar in [["neu", KernSpiel.SPIELMODUS], ["alt", KernSpiel.SPIELMODUS_V17]]:
		var k: Dictionary = (paar[1] as Dictionary).duplicate()
		k["ruhetag"] = false
		var s := _spiel(k)
		while s.markttag < 70 * s.faktor:
			s.schritt()
		var summe := 0
		for v in s.rivalen["weggekauft"].values():
			summe += int(v)
		weg[paar[0]] = summe
	pruefe_gleich(weg["alt"], 0, "alter Fehler bleibt im alten Modus")
	pruefe_wahr(int(weg["neu"]) > 0, "Wegkauf auch ohne Ruhetag")


func test_vertrag_kurz_vor_monatsende() -> void:
	var s := _spiel()
	var monat := int(modell["zeit"]["markttage_je_marktmonat"])
	var quartal := monat * int(KernSpiel.MARKENVERTRAG["quartal_marktmonate"])
	while s.markttag < quartal - 1:
		s.schritt()
	s.marke["verkauft_je_marke"]["kaldra"] = 10
	pruefe_wahr(s.befehl({"art": "markenvertrag", "marke": "kaldra"})["ok"], "Vertrag")
	var vorher := JSON.stringify(s.marke["kontingent"])
	s.schritt()
	var ids: Array = s.protokoll.ereignisse.map(func(e): return e["id"])
	pruefe_wahr(not ids.has("markengebuehr_gezahlt"), "keine Gebuehr nach einem Tag")
	pruefe_wahr(not ids.has("markenziel_verfehlt"), "keine Abmahnung nach einem Tag")
	pruefe_gleich(JSON.stringify(s.marke["kontingent"]), vorher, "Kontingent vom Vertragstag bleibt")
	while s.markttag < 2 * quartal:
		s.schritt()
	ids = s.protokoll.ereignisse.map(func(e): return e["id"])
	pruefe_wahr(ids.has("markengebuehr_gezahlt"), "Gebuehr nach vollem Monat")
	pruefe_gleich(ids.count("markenziel_verfehlt") + ids.count("markenbonus_abgerechnet"), 1, "erstes volles Quartal")
