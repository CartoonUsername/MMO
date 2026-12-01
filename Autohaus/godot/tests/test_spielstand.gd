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


## AP42: der eingefrorene Stand im Schema 1 (Spielmodus vor den Rivalen) laedt, wird migriert und spielt weiter.
func test_alter_stand_wird_migriert() -> void:
	var text := FileAccess.get_file_as_string("res://tests/spielstaende/schema1.json")
	var alt: Dictionary = JSON.parse_string(text)
	pruefe_gleich(int(alt["schema"]), 1, "eingefroren im Schema 1")
	var r := Spielstand.aus_text(text, modell, kanon_roh, quests, vd)
	pruefe_wahr(r["ok"], "geladen %s" % [r.get("grund", "")])
	if not r["ok"]:
		return
	var s: KernSpiel = r["spiel"]
	pruefe_wahr(r["migriert"], "migriert")
	pruefe_gleich(s.protokoll.pruefsumme(), str(alt["kopf"]["pruefsumme_protokoll"]), "Geschichte unveraendert")
	pruefe_wahr(s.konfig.get("rivalen", false) and s.konfig.get("betrugsmuster", false), "neue Schalter an")
	pruefe_gleich(s.migrationen.size(), 1, "ein Migrationsschritt")
	pruefe_wahr("rivalen" in s.migrationen[0]["eingeschaltet"], "Bericht nennt die Rivalen")
	_tage(s, 14)
	pruefe_gleich(Spielstand.invarianten(s), "", "Invarianten nach 14 Tagen")
	# Wieder speichern: jetzt Schema 2, beim Laden keine weitere Migration, der Bericht bleibt erhalten
	var neu := Spielstand.aus_text(Spielstand.als_text(s, "alt", 2), modell, kanon_roh, quests, vd)
	pruefe_wahr(neu["ok"] and not neu["migriert"], "Schema 2 laedt ohne Migration")
	pruefe_gleich((neu["spiel"] as KernSpiel).migrationen.size(), 1, "Migrationsbericht bleibt")


func test_invariante_verletzt_wird_abgelehnt() -> void:
	var s := _neues_spiel()
	_tage(s, 2)
	var datei: Dictionary = JSON.parse_string(Spielstand.als_text(s, "platz_1", 1))
	var doppelt: Dictionary = (datei["schnappschuss"]["bestand"][0] as Dictionary).duplicate(true)
	datei["schnappschuss"]["bestand"].append(doppelt)
	var r := Spielstand.aus_text(JSON.stringify(datei), modell, kanon_roh, quests, vd)
	pruefe_gleich(r["grund"], "invariante_verletzt")
	pruefe_gleich(r["invariante"], "fahrzeug_doppelt")


## ap_telemetrie_absturz (F17): ohne Erlaubnis keine Messdatei, mit Erlaubnis eine Zeile je Eintrag; der Merker
## erkennt ein nicht normal beendetes Spiel.
func test_messung_nur_mit_erlaubnis_und_absturzmerker() -> void:
	var vorher := Einstellungen.lade()
	var datei := "user://test_messung/messung.jsonl"
	_leere("user://test_messung")
	Einstellungen.setze("messung_lokal", false)
	pruefe_wahr(not Messung.notiere("probe", {"spieltag": 1}, datei), "ohne Erlaubnis nichts")
	pruefe_wahr(not FileAccess.file_exists(datei), "keine Datei ohne Erlaubnis")
	Einstellungen.setze("messung_lokal", true)
	pruefe_wahr(Messung.notiere("probe", {"spieltag": 2}, datei), "mit Erlaubnis geschrieben")
	var zeile: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(datei).strip_edges())
	pruefe_gleich(int(zeile["spieltag"]), 2, "Inhalt")
	Einstellungen.speichere(vorher)
	var merker := "user://test_merker"
	if FileAccess.file_exists(merker):
		DirAccess.remove_absolute(merker)
	var f := FileAccess.open(merker, FileAccess.WRITE)
	f.store_string("x")
	f.close()
	pruefe_wahr(FileAccess.file_exists(merker), "Merker liegt wie nach einem Absturz")
	Messung.sitzung_beenden(merker)
	pruefe_wahr(not FileAccess.file_exists(merker), "normal beendet: Merker weg")
