extends Testfall
## Spielstaende auf der Platte (ap_spielstand, 04 Abschnitt 9): Generationen, atomares Schreiben, Pruefsumme,
## beschaedigter Stand mit Ersatz, Abbruchversuche ohne Verlust (M2-Abnahme: 0 verlorene in 100).

const WURZEL := "user://test_spielstaende"

var modell: Dictionary
var kanon_roh: Dictionary
var quests: Dictionary
var vd: Dictionary


func _init() -> void:
	modell = lade_json("res://daten/kern/preismodell.json")
	kanon_roh = lade_json("res://daten/kern/kanon.json")
	quests = lade_json("res://daten/kern/quests.json")
	vd = lade_json("res://daten/kern/verhandlung.json")


func _leere(pfad: String) -> void:
	var d := DirAccess.open(pfad)
	if d == null:
		return
	for f in d.get_files():
		d.remove(f)
	for u in d.get_directories():
		_leere(pfad.path_join(u))
		d.remove(u)


func _neues_spiel(seed: String = "spielstand") -> KernSpiel:
	return KernSpiel.new(seed, modell, kanon_roh, KernSpiel.SPIELMODUS, quests, vd)


func _tage(s: KernSpiel, n: int) -> void:
	for i in n * s.faktor:
		s.schritt()


func _speichern(s: KernSpiel, platz: String = "platz_1") -> Dictionary:
	return Spielstand.speichern(s, platz, modell, kanon_roh, quests, vd, WURZEL)


func _laden(platz: String = "platz_1", gen: String = "") -> Dictionary:
	return Spielstand.laden(platz, modell, kanon_roh, quests, vd, WURZEL, gen)


func test_speichern_und_laden_sind_verlustfrei() -> void:
	_leere(WURZEL)
	var s := _neues_spiel()
	s.befehl({"art": "pruefen", "fahrzeug": s.bestand[0]["id"]})
	_tage(s, 6)
	var r := _speichern(s)
	pruefe_wahr(r["ok"], "gespeichert %s" % [r])
	var g := _laden()
	pruefe_wahr(g["ok"], "geladen %s" % [g])
	var l: KernSpiel = g["spiel"]
	pruefe_gleich(l.protokoll.pruefsumme(), s.protokoll.pruefsumme(), "Protokoll")
	# Zahlen normalisiert vergleichen: 2000 und 2000.0 sind derselbe Wert (JSON kennt keinen Unterschied).
	var norm := func(x: KernSpiel) -> String:
		return JSON.stringify(KernRechnen.ganzzahlig(JSON.parse_string(JSON.stringify(x.schnappschuss(), "", true, true))), "", true)
	pruefe_gleich(norm.call(l), norm.call(s), "Schnappschuss")
	_tage(s, 10)
	_tage(l, 10)
	pruefe_gleich(l.protokoll.pruefsumme(), s.protokoll.pruefsumme(), "Weiterspielen")
	pruefe_wahr(FileAccess.file_exists(WURZEL.path_join("platz_1/gen-000001.json.zst")), "komprimierte Datei")


func test_generationen_und_aufraeumen() -> void:
	_leere(WURZEL)
	var s := _neues_spiel()
	for i in 9:
		_tage(s, 1)
		pruefe_wahr(_speichern(s)["ok"], "Generation %d" % (i + 1))
	pruefe_gleich(Spielstand.aktuell("platz_1", WURZEL), "gen-000009", "AKTUELL zeigt auf die neueste")
	var namen: Array = Spielstand.manifest("platz_1", WURZEL)["generationen"].keys()
	namen.sort()
	pruefe_gleich(namen, ["gen-000005", "gen-000006", "gen-000007", "gen-000008", "gen-000009"], "neueste fuenf")
	pruefe_gleich(DirAccess.get_files_at(WURZEL.path_join("platz_1")).size(), 7, "5 Staende + AKTUELL + Manifest")
	pruefe_gleich(Spielstand.plaetze(WURZEL)["platz_1"]["tag"], 10, "Spielstandauswahl")


func test_beschaedigter_stand_bietet_den_vorigen_an() -> void:
	_leere(WURZEL)
	var s := _neues_spiel()
	_tage(s, 1)
	_speichern(s)
	_tage(s, 1)
	_speichern(s)
	var pfad := WURZEL.path_join("platz_1/gen-000002.json.zst")
	var f := FileAccess.open(pfad, FileAccess.READ_WRITE)
	f.seek(40)
	f.store_8(f.get_8() ^ 0xFF)
	f.close()
	var g := _laden()
	pruefe_gleich([g["ok"], g["grund"], g["ersatz"]], [false, "beschaedigt", "gen-000001"], "nicht still ausweichen")
	var e := _laden("platz_1", g["ersatz"])
	pruefe_wahr(e["ok"], "Ersatz laedt")
	pruefe_gleich(e["kopf"]["spieltag"], 2, "Stand von Tag 2")


func test_neuere_version_wird_abgelehnt() -> void:
	var s := _neues_spiel()
	var datei: Dictionary = JSON.parse_string(Spielstand.als_text(s, "platz_1", 1))
	datei["schema"] = Spielstand.SCHEMA + 1
	pruefe_gleich(Spielstand.aus_text(JSON.stringify(datei), modell, kanon_roh, quests, vd)["grund"], "neuere_version")
	datei["schema"] = Spielstand.SCHEMA
	datei["regelversion"] = "autohaus_regeln_v0"
	pruefe_gleich(Spielstand.aus_text(JSON.stringify(datei), modell, kanon_roh, quests, vd)["grund"], "andere_regelversion")
	datei["regelversion"] = modell["regelversion"]
	datei["protokoll"][0]["parameter"]["fahrzeuge"] = 99
	pruefe_gleich(Spielstand.aus_text(JSON.stringify(datei), modell, kanon_roh, quests, vd)["grund"], "protokoll_beschaedigt")


func test_hundert_abbrueche_ohne_verlust() -> void:
	# Der Rechner faellt an jeder Stelle des Schreibens aus (04 Abschnitt 9.3): halbe .tmp, fertige Datei ohne
	# Manifest und AKTUELL, AKTUELL.tmp ohne Umbenennen. Danach muss immer der letzte gueltige Stand laden.
	_leere(WURZEL)
	var s := _neues_spiel("abbruch")
	_tage(s, 1)
	_speichern(s)
	var verloren := 0
	for i in 100:
		var gueltig := Spielstand.aktuell("platz_1", WURZEL)
		var gueltig_tag: int = Spielstand.manifest("platz_1", WURZEL)["generationen"][gueltig]["tag"]
		_tage(s, 1)
		var ordner := WURZEL.path_join("platz_1")
		var naechste := "gen-%06d" % (int(Spielstand.manifest("platz_1", WURZEL)["letzte_generation"]) + 1)
		var text := Spielstand.als_text(s, "platz_1", 0)
		match i % 4:
			0:  # Abbruch beim Schreiben der .tmp: halbe Datei
				var f := FileAccess.open(ordner.path_join(naechste + ".json.zst.tmp"), FileAccess.WRITE)
				f.store_string(text.substr(0, (i * 997) % text.length()))
				f.close()
			1:  # .tmp fertig und umbenannt, aber Manifest und AKTUELL nicht mehr geschrieben
				Spielstand._schreibe_komprimiert(ordner.path_join(naechste + ".json.zst"), text)
			2:  # AKTUELL.tmp geschrieben, aber nicht umbenannt
				var f := FileAccess.open(ordner.path_join("AKTUELL.tmp"), FileAccess.WRITE)
				f.store_string(naechste)
				f.close()
			3:  # sauber gespeichert
				_speichern(s)
				gueltig_tag = s.spieltag()
		var g := _laden()
		if not g["ok"] or int(g["kopf"]["spieltag"]) != gueltig_tag:
			verloren += 1
	pruefe_gleich(verloren, 0, "verlorene Spielstaende in 100 Abbruechen")
	_leere(WURZEL)
