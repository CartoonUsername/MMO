extends Testfall
## Pflicht-Replays in Godot (04 Abschnitt 12.4): dieselben Befehlslisten wie Python, gleiche Pruefwerte.
## Dazu Speichern-Laden: Godots eigener Schnappschuss (ueber JSON) und Pythons Schnappschuss von Spieltag 50
## muessen beim Weiterspielen dieselbe Pruefsumme ergeben wie der Lauf ohne Unterbrechung.

var modell: Dictionary
var kanon_roh: Dictionary
var quests: Dictionary
var vd: Dictionary


func _init() -> void:
	modell = lade_json("res://daten/kern/preismodell.json")
	kanon_roh = lade_json("res://daten/kern/kanon.json")
	quests = lade_json("res://daten/kern/quests.json")
	vd = lade_json("res://daten/kern/verhandlung.json")


func _replay(name: String) -> Dictionary:
	return lade_json("res://tests/replays/%s.json" % name)


func _spiele(r: Dictionary, spiel: KernSpiel = null, ab: int = -1) -> KernSpiel:
	var s := spiel if spiel != null else KernSpiel.new(r["seed"], modell, kanon_roh, KernRechnen.ganzzahlig(r["konfig"]), quests, vd)
	var fehler := 0
	for e in r["befehle"].slice(ab + 1):
		while s.markttag < int(e["markttag"]):
			s.schritt()
		var b: Dictionary = KernRechnen.ganzzahlig(e["befehl"])
		if s.befehl(b)["ok"] != e["ok"]:
			fehler += 1
			if fehler <= 2:
				pruefe_wahr(false, "Befehl weicht ab: %s" % [e])
	while s.markttag < int(r["markttage"]):
		s.schritt()
	return s


func _pruefwerte(s: KernSpiel) -> Dictionary:
	var je_id := {}
	for e in s.protokoll.ereignisse:
		je_id[e["id"]] = int(je_id.get(e["id"], 0)) + 1
	var ids: Array = s.bestand.map(func(p): return p["id"])
	ids.sort()
	return {"markttag": s.markttag, "kasse_cent": s.kasse_cent, "bestand": ids, "ereignisse_je_id": je_id,
		"pruefsumme": s.protokoll.pruefsumme()}


func _vergleiche(ist: Dictionary, soll_roh: Dictionary, name: String) -> void:
	var soll: Dictionary = KernRechnen.ganzzahlig(soll_roh)
	for k in soll:
		pruefe_gleich(ist[k], soll[k], "%s: %s" % [name, k])


func test_erste_woche() -> void:
	var r := _replay("erste_woche")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "erste_woche")


func test_probefahrt_woche() -> void:
	var r := _replay("probefahrt_woche")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "probefahrt_woche")


func test_pruefauftraege() -> void:
	var r := _replay("pruefauftraege")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "pruefauftraege")


func test_ortsbesuche() -> void:
	var r := _replay("ortsbesuche")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "ortsbesuche")


func test_weitere_orte() -> void:
	var r := _replay("weitere_orte")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "weitere_orte")


func test_teilehof_spedition() -> void:
	var r := _replay("teilehof_spedition")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "teilehof_spedition")


func test_marktbeobachtung() -> void:
	# Die Berichte stehen nicht im Protokoll; ihre Zahlen werden hier Bericht fuer Bericht verglichen.
	var r := _replay("marktbeobachtung")
	var s := KernSpiel.new(r["seed"], modell, kanon_roh, KernRechnen.ganzzahlig(r["konfig"]), quests, vd)
	var ist: Array = []
	for e in r["befehle"]:
		while s.markttag < int(e["markttag"]):
			s.schritt()
		var erg := s.befehl(KernRechnen.ganzzahlig(e["befehl"]))
		if erg.get("ok", false) and erg.has("bericht"):
			var zeile: Array = erg["bericht"].map(func(x): return int(x["preis_cent"]))
			zeile.append_array(erg["bericht"].map(func(x): return int(x["index_hundertstel"])))
			ist.append(zeile)
	while s.markttag < int(r["markttage"]):
		s.schritt()
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(ist.size(), 20, "zehn Tage, zwei Orte")
	pruefe_gleich(ist, KernRechnen.ganzzahlig(soll["berichte"]), "Marktberichte")
	soll.erase("berichte")
	_vergleiche(_pruefwerte(s), soll, "marktbeobachtung")


func test_tagesuhr() -> void:
	var r := _replay("tagesuhr")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(s.uhr_minuten, int(soll["uhr_minuten"]), "Uhr am Ende")
	soll.erase("uhr_minuten")
	_vergleiche(_pruefwerte(s), soll, "tagesuhr")


func test_betrugs_bot() -> void:
	var r := _replay("betrugs_bot")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(s.ruf_kaeufer, int(soll["ruf_kaeufer"]), "Ruf bei Kaeufern")
	soll.erase("ruf_kaeufer")
	_vergleiche(_pruefwerte(s), soll, "betrugs_bot")


func test_abende() -> void:
	# Der Abendbericht jedes Tages muss in Godot genauso aussehen wie in Python.
	var r := _replay("abende")
	var s := KernSpiel.new(r["seed"], modell, kanon_roh, KernRechnen.ganzzahlig(r["konfig"]), quests, vd)
	var ist: Array = []
	var bis := func(ziel: int) -> void:
		while s.markttag < ziel:
			s.schritt()
			if s.markttag % s.faktor == 0:
				ist.append(s.abendbericht(s.spieltag() - 1))
	for e in r["befehle"]:
		bis.call(int(e["markttag"]))
		s.befehl(KernRechnen.ganzzahlig(e["befehl"]))
	bis.call(int(r["markttage"]))
	var soll: Array = KernRechnen.ganzzahlig(r["pruefwerte"]["abendberichte"])
	pruefe_gleich(ist.size(), soll.size(), "Zahl der Abende")
	for i in mini(ist.size(), soll.size()):
		pruefe_gleich(JSON.stringify(ist[i], "", true), JSON.stringify(soll[i], "", true), "Abend %d" % (i + 1))
	var pw: Dictionary = r["pruefwerte"].duplicate()
	pw.erase("abendberichte")
	_vergleiche(_pruefwerte(s), pw, "abende")


func test_diagnose() -> void:
	# Diagnose-Meisterschaft (AP17): Hinweise, Nachweise, Kurzrunde und Stufen wie in Python.
	var r := _replay("diagnose")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.diagnose_ansicht(), "", true),
		JSON.stringify(KernRechnen.ganzzahlig(soll["diagnose"]), "", true), "Diagnose-Ansicht")
	soll.erase("diagnose")
	_vergleiche(_pruefwerte(s), soll, "diagnose")


func test_zulassung_schrott() -> void:
	var r := _replay("zulassung_schrott")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "zulassung_schrott")


func test_spielfigur() -> void:
	var r := _replay("spielfigur")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(s.ruf_kaeufer, int(soll["ruf_kaeufer"]), "Ruf bei Kaeufern")
	soll.erase("ruf_kaeufer")
	_vergleiche(_pruefwerte(s), soll, "spielfigur")
	pruefe_gleich(str(s.charakter["vorname"]), "Ada", "Name im Stand")


func test_ausbau() -> void:
	# Bau-Engine (AP26): Baustellen, Flaeche, Stellplaetze, Hebebuehnen wie in Python.
	var r := _replay("ausbau")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.ausbau_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["ausbau"]), "", true),
		"Ausbau-Ansicht")
	soll.erase("ausbau")
	_vergleiche(_pruefwerte(s), soll, "ausbau")


func test_immobilien() -> void:
	# Immobilien-Engine (AP28): Kauf, Pacht, Grundsteuer, Bewertung, Verkauf wie in Python.
	var r := _replay("immobilien")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.immobilien_ansicht(), "", true),
		JSON.stringify(KernRechnen.ganzzahlig(soll["immobilien"]), "", true), "Immobilien-Ansicht")
	soll.erase("immobilien")
	_vergleiche(_pruefwerte(s), soll, "immobilien")



func test_zweigbetriebe() -> void:
	# Zweigbetriebe (AP29): Bau, Hofleitung, Ueberstellen, Nachfrage und Standkosten am Standort wie in Python.
	var r := _replay("zweigbetriebe")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.zweig_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["zweig"]), "", true),
		"Zweig-Ansicht")
	soll.erase("zweig")
	_vergleiche(_pruefwerte(s), soll, "zweigbetriebe")


func test_mitarbeiter() -> void:
	# Mitarbeiter (AP30): Bewerber, Lohn, Lernen, Stimmung, Fehler, Kuendigung, Aufbereitung im Haus wie in Python.
	var r := _replay("mitarbeiter")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.personal_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["personal"]), "", true),
		"Personal-Ansicht")
	soll.erase("personal")
	_vergleiche(_pruefwerte(s), soll, "mitarbeiter")


func test_verkaufsplus() -> void:
	# Bank und Zusatzprodukte (AP31): Bankpartner, Finanzierung, Leasing, Garantie, Zulassung, Winterraeder wie in Python.
	var r := _replay("verkaufsplus")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.verkaufsplus_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["verkaufsplus"]), "", true),
		"Verkaufsplus-Ansicht")
	soll.erase("verkaufsplus")
	_vergleiche(_pruefwerte(s), soll, "verkaufsplus")


func test_inserate() -> void:
	# Inserate und Werbung (AP32): Kanaele, Fotos, Beschreibung, Gebuehren, Werbestufen wie in Python.
	var r := _replay("inserate")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.inserate_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["inserate"]), "", true),
		"Inserate-Ansicht")
	soll.erase("inserate")
	_vergleiche(_pruefwerte(s), soll, "inserate")


func test_einkauf() -> void:
	# Einkaeufer und Paketkauf (AP33): Auftrag, Ankaeufe, Fehler, Paket der Leasinggesellschaft wie in Python.
	var r := _replay("einkauf")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.einkauf_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["einkauf"]), "", true),
		"Einkauf-Ansicht")
	soll.erase("einkauf")
	_vergleiche(_pruefwerte(s), soll, "einkauf")


func test_kundenwerkstatt() -> void:
	# Kundenwerkstatt (AP34): Anfragen, Annahme, Vorrang, Nacharbeit, Erloes wie in Python.
	var r := _replay("kundenwerkstatt")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.kundenwerkstatt_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["kundenwerkstatt"]), "", true),
		"Kundenwerkstatt-Ansicht")
	soll.erase("kundenwerkstatt")
	_vergleiche(_pruefwerte(s), soll, "kundenwerkstatt")


func test_rang() -> void:
	# Haendlerrang (AP35): Nachweise, Aufstieg, Freischaltungen wie in Python.
	var r := _replay("rang")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.rang_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["rang"]), "", true),
		"Rang-Ansicht")
	soll.erase("rang")
	_vergleiche(_pruefwerte(s), soll, "rang")


func test_marke() -> void:
	# Markenvertrag (AP36): Vertrag, Kontingent, Neuwagen, Gebuehr, Quartalsziel wie in Python.
	var r := _replay("marke")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.marke_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["marke"]), "", true),
		"Marken-Ansicht")
	soll.erase("marke")
	_vergleiche(_pruefwerte(s), soll, "marke")


func test_saison() -> void:
	# Saison und Marktwellen (AP37): Winterlager, Lagerkosten, Meldungen zu Marktursachen wie in Python.
	var r := _replay("saison")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.marktkalender(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["kalender"]), "", true),
		"Marktkalender")
	soll.erase("kalender")
	_vergleiche(_pruefwerte(s), soll, "saison")


func test_rivalen() -> void:
	# Rivalen-Autohaeuser (AP38): Wegkauf, Preisaktion, Ankaufangebote wie in Python.
	var r := _replay("rivalen")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.rivalen_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["rivalen"]), "", true),
		"Rivalen-Ansicht")
	soll.erase("rivalen")
	_vergleiche(_pruefwerte(s), soll, "rivalen")


func test_betrug() -> void:
	# Betrugsmuster (AP39): Vorkasse, gefaelschte Papiere mit Polizei, Wasserschaden, Strohmann wie in Python.
	var r := _replay("betrug")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.betrug_folgen, "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["betrug_folgen"]), "", true),
		"offene Betrugsfolgen")
	soll.erase("betrug_folgen")
	# Erfolgsbuch (AP40): dieselben Erfolge aus demselben Protokoll wie in Python
	var erfolge: Dictionary = lade_json("res://daten/kern/erfolge.json")
	pruefe_gleich(JSON.stringify(s.erfolge_ansicht(erfolge), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["erfolge"]), "", true),
		"Erfolgsbuch")
	soll.erase("erfolge")
	_vergleiche(_pruefwerte(s), soll, "betrug")


func test_nebenquests() -> void:
	# Nebenquests (AP41): Angebot, Annahme, Ablehnung, Schritte, Entscheidung und Abschluss wie in Python.
	var r := _replay("nebenquests")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.nebenquests_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["nebenquests"]), "", true),
		"Auftragsbuch")
	soll.erase("nebenquests")
	_vergleiche(_pruefwerte(s), soll, "nebenquests")


func test_standortbau() -> void:
	# Eigene Autohaeuser (AP48): Bau auf eigenem Grund, Ausbaustufen, Ueberstellen wie in Python.
	var r := _replay("standortbau")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.standortbau_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["standortbau"]), "", true),
		"Standortbau-Ansicht")
	soll.erase("standortbau")
	_vergleiche(_pruefwerte(s), soll, "standortbau")


func test_immobilienmarkt() -> void:
	# Immobilienmarkt (AP50): neue Grundstuecke ab Spieltag, Hallenumbau, Pacht wie in Python.
	var r := _replay("immobilienmarkt")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.immobilien_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["immobilien"]), "", true),
		"Immobilien-Ansicht")
	pruefe_gleich(JSON.stringify(s.standortbau_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["standortbau"]), "", true),
		"Standortbau-Ansicht")
	soll.erase("immobilien")
	soll.erase("standortbau")
	_vergleiche(_pruefwerte(s), soll, "immobilienmarkt")

func test_jede_replay_datei_hat_einen_test() -> void:
	# Lehre vom 2026-11-30: probefahrt_woche lag einen Tag lang ohne Godot-Test herum.
	var namen: Array = []
	for d in DirAccess.get_files_at("res://tests/replays"):
		if d.ends_with(".json"):
			namen.append(d.get_basename())
	var skript: GDScript = get_script()
	var tests: Array = skript.get_script_method_list().map(func(m): return m["name"])
	for n in namen:
		pruefe_wahr(("test_" + n) in tests, "Godot-Test fuer Replay " + n)


func test_pleite_mit_vorwarnung() -> void:
	var r := _replay("pleite_mit_vorwarnung")
	var s := _spiele(r)
	_vergleiche(_pruefwerte(s), r["pruefwerte"], "pleite")
	pruefe_wahr(s.pleite, "pleite")


func test_hundert_tage_bot() -> void:
	var r := _replay("hundert_tage_bot")
	_vergleiche(_pruefwerte(_spiele(r)), r["pruefwerte"], "hundert_tage_bot")


func test_speichern_laden_in_godot() -> void:
	# Bis zum Speicherpunkt (Spieltag 50, mitten im Gespraech) spielen, als JSON speichern, laden, weiterspielen.
	var r := _replay("hundert_tage_bot")
	var bis := int(r["schnappschuss_nach_befehl"])
	var halb := KernSpiel.new(r["seed"], modell, kanon_roh, KernRechnen.ganzzahlig(r["konfig"]), quests, vd)
	for e in r["befehle"].slice(0, bis + 1):
		while halb.markttag < int(e["markttag"]):
			halb.schritt()
		halb.befehl(KernRechnen.ganzzahlig(e["befehl"]))
	_vergleiche(_pruefwerte(halb), r["pruefwerte_schnappschuss"], "vor dem Speichern")
	var text := JSON.stringify(halb.schnappschuss(), "", true, true)
	var geladen := KernSpiel.aus_schnappschuss(JSON.parse_string(text), modell, kanon_roh, quests, vd)
	_vergleiche(_pruefwerte(geladen), r["pruefwerte_schnappschuss"], "nach dem Laden")
	_vergleiche(_pruefwerte(_spiele(r, geladen, bis)), r["pruefwerte"], "Godot speichert und laedt")


func test_pythons_spielstand_laedt_in_godot() -> void:
	var r := _replay("hundert_tage_bot")
	var geladen := KernSpiel.aus_schnappschuss(r["schnappschuss"], modell, kanon_roh, quests, vd)
	_vergleiche(_pruefwerte(geladen), r["pruefwerte_schnappschuss"], "Python-Stand geladen")
	pruefe_wahr(geladen.gespraeche.any(func(g): return g["status"] == "offen"), "ein Gespraech laeuft gerade")
	_vergleiche(_pruefwerte(_spiele(r, geladen, int(r["schnappschuss_nach_befehl"]))), r["pruefwerte"], "Python-Stand weitergespielt")


func test_rekorde() -> void:
	# Bestleistungen und Serien (AUT-7) nach dem Betrugs-Replay wie in Python.
	var r := _replay("rekorde")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	var erfolge: Dictionary = lade_json("res://daten/kern/erfolge.json")
	pruefe_gleich(JSON.stringify(s.rekorde_ansicht(erfolge), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["rekorde"]), "", true),
		"Bestleistungen und Serien")
	soll.erase("rekorde")
	_vergleiche(_pruefwerte(s), soll, "rekorde")


func test_nebenquest_ereignisse() -> void:
	# Ereignisse fuer weitere Nebenquests (AP53): Liquiditaet, Bestand, Monatsabschluss, Auktionsgebot wie in Python.
	var r := _replay("nebenquest_ereignisse")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.nebenquests_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["nebenquests"]), "", true),
		"Auftragsbuch")
	soll.erase("nebenquests")
	_vergleiche(_pruefwerte(s), soll, "nebenquest_ereignisse")


func test_mangelhinweise() -> void:
	# Mangelarten mit eigenen Hinweisen (AP54): dieselben mangel_entdeckt-Ereignisse und Angebote wie in Python.
	var r := _replay("mangelhinweise")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	var hinweise: Dictionary = soll["mangelhinweise"]
	for a in s.angebote:
		if hinweise.has(a["id"]) and a.has("mangelhinweise"):
			var arten: Array = []
			for m in s.mangelarten(a):
				arten.append(m["id"])
			pruefe_gleich(arten, hinweise[a["id"]]["arten"], "Mangelarten " + str(a["id"]))
			pruefe_gleich(a["mangelhinweise"], hinweise[a["id"]]["gefunden"], "gefundene Hinweise " + str(a["id"]))
	soll.erase("mangelhinweise")
	_vergleiche(_pruefwerte(s), soll, "mangelhinweise")


func test_sammlungen() -> void:
	# Sammlungen (AP55): Alben beim Verkauf gefuellt, Erfolgsbuch wie in Python.
	var r := _replay("sammlungen")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	pruefe_gleich(JSON.stringify(s.sammlungen_ansicht(), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["sammlungen"]), "", true),
		"Alben")
	var erfolge: Dictionary = lade_json("res://daten/kern/erfolge.json")
	pruefe_gleich(JSON.stringify(s.erfolge_ansicht(erfolge), "", true), JSON.stringify(KernRechnen.ganzzahlig(soll["erfolge"]), "", true),
		"Erfolgsbuch")
	soll.erase("sammlungen")
	soll.erase("erfolge")
	_vergleiche(_pruefwerte(s), soll, "sammlungen")


func test_fahrzeugvielfalt() -> void:
	# AP115: 15 Segmente bis zum Hypercar und 10 Marken hinter dem Schalter fahrzeugvielfalt; dieselben Befehle,
	# Angebote und dieselbe Pruefsumme wie Python. Die Angebotszaehlung je Segment prueft nur Python.
	var r := _replay("fahrzeugvielfalt")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	soll.erase("fahrzeugvielfalt")
	_vergleiche(_pruefwerte(s), soll, "fahrzeugvielfalt")
	pruefe_gleich(s.kanon["segmente"].size(), 15, "15 Segmente mit Schalter")
	pruefe_gleich(s.kanon["marken"].size(), 10, "10 Marken mit Schalter")


func test_fahrzeugvielfalt_sichten() -> void:
	# AP115: ohne Schalter Kanon und Preismodell wie vor AP115 (dasselbe Modell-Objekt), mit Schalter die neuen
	# Segmente, marken_zusatz und die Preisklassen ueber 120.000 EUR. Wie tools/test_fahrzeugvielfalt.py.
	var alt := KernSpiel.new("vielfalt-probe", modell, kanon_roh, KernSpiel.SPIELMODUS_V25, quests, vd)
	var neu := KernSpiel.new("vielfalt-probe", modell, kanon_roh, KernSpiel.SPIELMODUS, quests, vd)
	pruefe_gleich(alt.kanon["segmente"].size(), 10, "ohne Schalter 10 Segmente")
	pruefe_gleich(alt.kanon["marken"].keys(), ["vorlander", "mirell", "berghauer", "kaldra", "nirako", "valtor", "torrek",
		"nuvolt"], "ohne Schalter 8 Marken in Kanon-Reihenfolge")
	pruefe_wahr(is_same(alt.modell, modell), "ohne Schalter dasselbe Preismodell")
	pruefe_wahr(not ("pickup" in alt.kanon["marken"]["berghauer"]["segmente"]), "kein Pick-up ohne Schalter")
	pruefe_wahr("pickup" in neu.kanon["marken"]["berghauer"]["segmente"], "marken_zusatz mit Schalter")
	pruefe_gleich(neu.kanon["marken"]["morvanti"]["segmente"], ["supersportler", "hypercar"], "Morvanti")
	pruefe_gleich(neu.modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"],
		modell["fahrzeugvielfalt"]["preisklassenfaktor_stuetzpunkte"], "Preisklassen mit Schalter")
	pruefe_gleich(modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"].size(), 9, "geladenes Modell unveraendert")
	pruefe_nahe(KernHandel.preisklassenfaktor(2800000.0, neu.modell), 0.035, 1e-12, "Hypercar-Preisklasse wie Python")
	pruefe_nahe(KernHandel.preisklassenfaktor(60000.0, neu.modell), KernHandel.preisklassenfaktor(60000.0, modell),
		1e-12, "bis 120.000 EUR gleich")
	# Laden behaelt die Sicht.
	var geladen := KernSpiel.aus_schnappschuss(JSON.parse_string(JSON.stringify(neu.schnappschuss())), modell,
		kanon_roh, quests, vd)
	pruefe_gleich(geladen.kanon["segmente"].size(), 15, "Laden: 15 Segmente")
	pruefe_gleich(geladen.modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"].size(), 12, "Laden: Preisklassen")


func test_einkaufsauswahl() -> void:
	# AP143 (V52): nur Schnaeppchen (Forderung hoechstens einkaufsauswahl.hoechstanteil_promille des Marktwerts) aus den Top-5-Segmenten auf dem Markt, hinter dem
	# Schalter einkaufsauswahl; dieselben Befehle, Angebote und dieselbe Pruefsumme wie Python.
	var r := _replay("einkaufsauswahl")
	var s := _spiele(r)
	var soll: Dictionary = r["pruefwerte"].duplicate()
	soll.erase("einkaufsauswahl")
	_vergleiche(_pruefwerte(s), soll, "einkaufsauswahl")
	pruefe_gleich(s.einkauf_top_segmente(), r["pruefwerte"]["einkaufsauswahl"]["top_segmente"], "Top-5 wie Python")
	for a in s.angebote:
		pruefe_wahr(a["fahrzeug"]["segment"] in s.einkauf_top_segmente(), "Angebot aus Top-Segment")
		pruefe_wahr(int(a["forderung_cent"]) * 1000 <= int(a["marktwert_cent"]) * int(modell["einkaufsauswahl"][
			"hoechstanteil_promille"]), "unter der Grenze")
	var alt := KernSpiel.new("auswahl-probe", modell, kanon_roh, KernSpiel.SPIELMODUS_V26, quests, vd)
	pruefe_wahr(not alt.konfig.has("einkaufsauswahl"), "V26 ohne Schalter")
