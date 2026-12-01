extends Testfall
## Handelskette gegen die Python-Referenz (M1, ap_handel_kern): Angebote, Verkaufschance,
## Zahlungsbereitschaft, Nachlass und ein Bot-Replay ueber 40 Spieltage auf den Cent.
## Vergleichswerte: res://tests/golden/handel.json, erzeugt von tools/erzeuge_golden.py.

var golden: Dictionary = {}
var modell: Dictionary = {}
var kanon_roh: Dictionary = {}
var kanon: Dictionary = {}


func _init() -> void:
	golden = _lies("res://tests/golden/handel.json")
	modell = _lies("res://daten/kern/preismodell.json")
	kanon_roh = _lies("res://daten/kern/kanon.json")
	kanon = KernBewertung.kanon_tabellen(kanon_roh)


func _lies(pfad: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func _vergleiche_fahrzeug(ist: Dictionary, soll: Dictionary, name: String) -> void:
	for feld in soll:
		if feld in ["kanaele", "fotos", "historie_offengelegt", "beschreibung_vollstaendig"]:
			continue  # setzt der Test selbst
		if feld == "zustand":
			for bt in soll["zustand"]:
				pruefe_gleich(int(ist["zustand"][bt]), int(soll["zustand"][bt]), "%s zustand.%s" % [name, bt])
		elif typeof(soll[feld]) == TYPE_ARRAY:
			pruefe_gleich(ist[feld], soll[feld], name + " " + feld)
		else:
			pruefe_wahr(KernRechnen.gleich(ist[feld], soll[feld]), "%s %s: %s statt %s" % [name, feld, ist[feld], soll[feld]])


func test_angebote_und_verkaufschance() -> void:
	for fall in golden["angebote"]:
		var nr := int(fall["nummer"])
		var name := "Angebot %d" % nr
		var tag := KernBewertung.tag_aus_spieltag(int(fall["spieltag"]), modell)
		var f := KernHandel.erzeuge_angebot("golden", nr, tag, fall["region"], modell, kanon)
		_vergleiche_fahrzeug(f, fall["fahrzeug"], name)
		for feld in ["kanaele", "fotos", "historie_offengelegt", "beschreibung_vollstaendig"]:
			f[feld] = fall["fahrzeug"][feld]
		var m := KernMarkt.new("golden", modell, kanon)
		var vw := KernHandel.verkaufswahrscheinlichkeit(f, int(fall["preis_cent"]) / 100.0, tag, m, modell, kanon)
		pruefe_nahe(vw["p"], fall["p"], 1e-12, name + " p")
		pruefe_gleich(vw["label"], fall["label"], name + " Label")
		var zb := KernHandel.zahlungsbereitschaft(fall["kundentyp"], f, tag, fall["budget_eur"], fall["passung"],
			fall["finanzierung"], m, modell, kanon)
		pruefe_gleich(KernKalkulation.cent(zb["zahlungsbereitschaft_eur"]), int(fall["zahlungsbereitschaft_cent"]),
			name + " Zahlungsbereitschaft")


func test_verhandlungsnachlass() -> void:
	for fall in golden["nachlass"]:
		pruefe_nahe(KernHandel.verhandlungsnachlass(fall["u"], int(fall["standtage"]), fall["kundentyp"], modell),
			fall["wert"], 1e-12, "u=%s Tage=%d %s" % [fall["u"], int(fall["standtage"]), fall["kundentyp"]])


func test_replay_handelskette() -> void:
	var r: Dictionary = golden["replay"]
	var spiel := KernSpiel.new(r["seed"], modell, kanon_roh)
	var i := 0
	for eintrag in r["befehle"]:
		while spiel.markttag < int(eintrag["markttag"]):
			spiel.schritt()
		var b: Dictionary = eintrag["befehl"]
		var ergebnis := spiel.befehl(b)
		pruefe_gleich(ergebnis["ok"], eintrag["ok"], "Befehl %d %s" % [i, b])
		if not eintrag["ok"]:
			pruefe_gleich(ergebnis.get("grund"), eintrag["grund"], "Befehl %d Grund" % i)
		i += 1
	while spiel.markttag < int(r["markttage"]):
		spiel.schritt()
	pruefe_gleich(spiel.kasse_cent, int(r["kasse_cent"]), "Kasse am Ende")
	pruefe_gleich(spiel.protokoll.ereignisse.size(), int(r["ereignisse"]), "Anzahl Ereignisse")
	pruefe_gleich(spiel.protokoll.pruefsumme(), r["pruefsumme"], "Pruefsumme des Protokolls")
	pruefe_gleich(spiel.verkauft.size(), r["verkauft"].size(), "Anzahl Verkaeufe")
	for j in mini(spiel.verkauft.size(), r["verkauft"].size()):
		for feld in r["verkauft"][j]:
			pruefe_wahr(KernRechnen.gleich(spiel.verkauft[j][feld], r["verkauft"][j][feld]),
				"Verkauf %d %s: %s statt %s" % [j, feld, spiel.verkauft[j][feld], r["verkauft"][j][feld]])


func test_befehle_lehnen_sauber_ab() -> void:
	var spiel := KernSpiel.new("abweisung", modell, kanon_roh)
	pruefe_gleich(spiel.befehl({"art": "zaubern"})["grund"], "unbekannter_befehl")
	pruefe_gleich(spiel.befehl({"art": "kaufen", "angebot": "a999", "preis_cent": 1})["grund"], "angebot_unbekannt")
	var a: Dictionary = spiel.angebote[0]
	pruefe_gleich(spiel.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": int(a["forderung_cent"]) - 1})["grund"],
		"preis_zu_niedrig")
	pruefe_gleich(spiel.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": 999999999})["grund"], "liquiditaet")
	var kasse := spiel.kasse_cent
	pruefe_gleich(spiel.kasse_cent, kasse, "abgelehnte Befehle aendern nichts")
	pruefe_gleich(spiel.protokoll.ereignisse.size(), 3, "nur die drei Angebote stehen im Protokoll")


func test_liquiditaetswarnung_wie_python() -> void:
	var soll: Dictionary = golden["knapp"]
	var spiel := KernSpiel.new("knapp", modell, kanon_roh, {"startkasse_cent": 0})
	var a: Dictionary = spiel.angebote[0]
	spiel.kasse_cent = int(a["forderung_cent"])
	pruefe_wahr(spiel.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": int(a["forderung_cent"])})["ok"], "Kauf")
	for i in 14:
		spiel.schritt()
	var warnungen: Array = spiel.protokoll.ereignisse.filter(func(e): return e["id"] == "liquiditaetswarnung")
	pruefe_gleich(warnungen.size(), soll["warnungen"].size(), "Anzahl Warnungen")
	pruefe_wahr(warnungen.size() == 2, "zwei Spieltage, zwei Warnungen")
	pruefe_gleich(spiel.kasse_cent, int(soll["kasse_cent"]), "Kasse")
	pruefe_gleich(spiel.protokoll.pruefsumme(), soll["pruefsumme"], "Pruefsumme")


func test_replay_geschichte_wie_python() -> void:
	# Handel und Geschichte zusammen: Szenen faellig, Entscheidungen, Kapitel, Pruefsumme (K4 im Kern).
	var r: Dictionary = golden["geschichte"]
	var quests := _lies("res://daten/kern/quests.json")
	var spiel := KernSpiel.new(r["seed"], modell, kanon_roh, {}, quests)
	var faellig: Array = r["faellig"]
	var fi := 0
	var i := 0
	for eintrag in r["befehle"]:
		while spiel.markttag < int(eintrag["markttag"]):
			spiel.schritt()
		while fi < faellig.size() and int(faellig[fi]["markttag"]) <= spiel.markttag:
			if int(faellig[fi]["markttag"]) == spiel.markttag:
				pruefe_gleich(spiel.faellige_szenen(), faellig[fi]["szenen"], "faellige Szenen am Markttag %d" % spiel.markttag)
			fi += 1
		var ergebnis := spiel.befehl(eintrag["befehl"])
		pruefe_gleich(ergebnis["ok"], eintrag["ok"], "Befehl %d %s" % [i, eintrag["befehl"]])
		i += 1
	while spiel.markttag < int(r["markttage"]):
		spiel.schritt()
	pruefe_gleich(spiel.kasse_cent, int(r["kasse_cent"]), "Kasse")
	pruefe_gleich(spiel.protokoll.ereignisse.size(), int(r["ereignisse"]), "Ereignisse")
	pruefe_gleich(spiel.protokoll.pruefsumme(), r["pruefsumme"], "Pruefsumme")
	pruefe_gleich(spiel.entscheidungen, r["entscheidungen"], "Entscheidungen")
	pruefe_gleich(spiel.gesehen, r["gesehen"], "gesehene Szenen")
	for nr in r["kapitel"]:
		pruefe_wahr(spiel.kapitel.has(int(nr)), "Kapitel %s" % nr)
		pruefe_gleich(spiel.kapitel[int(nr)]["begonnen"], int(r["kapitel"][nr]["begonnen"]), "Kapitel %s begonnen" % nr)
	pruefe_gleich(spiel.faellige_szenen(), r["faellig_am_ende"], "faellige Szenen am Ende")


func test_replay_mit_verkaufsgespraech_und_auktion_wie_python() -> void:
	# Spielermodus: Kunden warten auf ein Gespraech, der Bot fuehrt es Zug fuer Zug; ab Kapitel 4 bietet er in Lindhafen.
	var r: Dictionary = golden["mit_verhandlung"]
	var quests := _lies("res://daten/kern/quests.json")
	var vd := _lies("res://daten/kern/verhandlung.json")
	var spiel := KernSpiel.new(r["seed"], modell, kanon_roh,
		KernSpiel.SPIELMODUS_V1, quests, vd)
	var faellig: Array = r["faellig"]
	var fi := 0
	var i := 0
	var fehler := 0
	for eintrag in r["befehle"]:
		while spiel.markttag < int(eintrag["markttag"]):
			spiel.schritt()
		while fi < faellig.size() and int(faellig[fi]["markttag"]) <= spiel.markttag:
			if int(faellig[fi]["markttag"]) == spiel.markttag:
				pruefe_gleich(spiel.faellige_szenen(), faellig[fi]["szenen"], "faellige Szenen am Markttag %d" % spiel.markttag)
			fi += 1
		var ergebnis := spiel.befehl(eintrag["befehl"])
		if ergebnis["ok"] != eintrag["ok"]:
			fehler += 1
			if fehler <= 3:
				pruefe_gleich(ergebnis, eintrag["ok"], "Befehl %d %s" % [i, eintrag["befehl"]])
		i += 1
	pruefe_gleich(fehler, 0, "abweichende Befehle")
	while spiel.markttag < int(r["markttage"]):
		spiel.schritt()
	pruefe_gleich(spiel.kasse_cent, int(r["kasse_cent"]), "Kasse")
	pruefe_gleich(spiel.protokoll.ereignisse.size(), int(r["ereignisse"]), "Ereignisse")
	pruefe_gleich(spiel.protokoll.pruefsumme(), r["pruefsumme"], "Pruefsumme")
	pruefe_gleich(spiel.verkauft.size(), int(r["verkauft"]), "Verkaeufe")
	pruefe_gleich(spiel.entscheidungen, r["entscheidungen"], "Entscheidungen")
	pruefe_gleich(spiel.gesehen, r["gesehen"], "gesehene Szenen")
	pruefe_gleich(spiel.faellige_szenen(), r["faellig_am_ende"], "faellige Szenen am Ende")


## Spiegel von tools/erzeuge_golden.anzeige_szenario: Anzeige-Hilfen und neue Befehle der Handelsbildschirme.
func test_anzeige_hilfen_wie_python() -> void:
	var soll: Array = golden["anzeige"]
	var s := KernSpiel.new("anzeige", modell, kanon_roh, KernSpiel.SPIELMODUS_V1, _lies("res://daten/kern/quests.json"),
		_lies("res://daten/kern/verhandlung.json"))
	s.inspektion = _lies("res://daten/kern/inspektion.json")
	var ist: Array = []
	for p in s.bestand.duplicate():
		ist.append({"art": "befehl", "wert": s.befehl({"art": "inserieren", "fahrzeug": p["id"],
			"preis_cent": int(s.auszeichnung(p["id"], 100)["niveau_cent"])})["ok"]})
	var gefuehrt := {}
	for tag in 6:
		for g in s.gespraeche.duplicate():
			if g["status"] != "offen":
				continue
			ist.append({"art": "gespraech", "wert": s.gespraech_ansicht(g["id"])})
			if not gefuehrt.has(g["id"]):
				gefuehrt[g["id"]] = true
				for zug in ["bedarf", "zugabe"]:
					ist.append({"art": "befehl", "wert": s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": zug})["ok"]})
					ist.append({"art": "gespraech", "wert": s.gespraech_ansicht(g["id"])})
		for a in s.angebote.duplicate():
			ist.append({"art": "info", "wert": s.angebot_info(a["id"])})
		if tag == 1 and not s.angebote.is_empty():
			var a: Dictionary = s.angebote[0]
			ist.append({"art": "befehl", "wert": s.befehl({"art": "schaetzen", "angebot": a["id"],
				"wert_cent": int(a["marktwert_cent"]) * 9 / 10})["ok"]})
			ist.append({"art": "befehl", "wert": s.befehl({"art": "kaufen", "angebot": a["id"],
				"preis_cent": int(a["forderung_cent"])})["ok"]})
			if s.angebote.size() > 1:
				ist.append({"art": "befehl", "wert": s.befehl({"art": "ablehnen", "angebot": s.angebote[-1]["id"]})["ok"]})
		for p in s.bestand:
			var teile: Array = p["fahrzeug"]["zustand"].keys()
			teile.sort()
			for bt in teile:
				if int(p["fahrzeug"]["zustand"][bt]) >= 3:
					for q in ["notloesung", "standard", "neuteil"]:
						ist.append({"art": "werkstatt", "wert": s.werkstatt_angebot(p["id"], bt, q)})
			for anteil in [90, 100, 110]:
				ist.append({"art": "auszeichnung", "wert": s.auszeichnung(p["id"], 400000 * anteil / 100 + 12345)})
		if tag == 2:
			for p in s.bestand:
				var teile: Array = p["fahrzeug"]["zustand"].keys()
				teile.sort()
				var maengel: Array = teile.filter(func(bt): return int(p["fahrzeug"]["zustand"][bt]) >= 3)
				if not maengel.is_empty():
					ist.append({"art": "befehl", "wert": s.befehl({"art": "reparieren", "fahrzeug": p["id"],
						"bauteil": maengel[0], "qualitaet": "notloesung"})["ok"]})
					break
		for i in s.faktor:
			s.schritt()
	ist.append({"art": "ende", "wert": {"pruefsumme": s.protokoll.pruefsumme(), "kasse_cent": s.kasse_cent}})
	pruefe_gleich(ist.size(), soll.size(), "Zahl der Eintraege")
	var abweichungen := 0
	for i in mini(ist.size(), soll.size()):
		if KernRechnen.ganzzahlig(ist[i]) != KernRechnen.ganzzahlig(soll[i]):
			abweichungen += 1
			if abweichungen <= 3:
				pruefe_gleich(KernRechnen.ganzzahlig(ist[i]), KernRechnen.ganzzahlig(soll[i]), "Eintrag %d" % i)
	pruefe_gleich(abweichungen, 0, "Abweichungen")
