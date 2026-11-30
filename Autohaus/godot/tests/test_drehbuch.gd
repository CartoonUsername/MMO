extends Testfall
## Drehbuch im Spiel: Daten laden und Szenen lesen (K4a/K4b, DrehbuchLeser).

var drehbuch: Dictionary = {}
var quests: Dictionary = {}


func _init() -> void:
	drehbuch = lade_json("res://daten/kern/drehbuch.json")
	quests = lade_json("res://daten/kern/quests.json")


func _lies_bis_ende(leser: DrehbuchLeser, wahl: int = 0) -> Array:
	var schritte: Array = []
	for i in 500:
		var s := leser.naechstes()
		if s.is_empty():
			break
		schritte.append(s)
		if s["art"] == "wahl":
			leser.waehle(mini(wahl, s["optionen"].size() - 1))
	return schritte


func test_alle_szenen_der_hauptquest_sind_da() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	for akt in quests["hauptquest"]["akte"]:
		for s in akt["szenen"]:
			pruefe_wahr(leser.starte(s["id"]), "Szene fehlt: " + s["id"])
	pruefe_gleich(leser.szenen("nebenquests").size(), quests["nebenquests"].size(), "Nebenquests")
	pruefe_gleich(leser.szenen("hauptgeschichte", "prolog"), ["p_tor", "s1_uebergabe", "p_jonas", "p_buero"], "Prolog")


func test_jede_szene_ist_in_beiden_sprachen_lesbar() -> void:
	for sprache in ["de", "en"]:
		# Vera ruft in Akt 6 nur nach der Wegwahl an; ohne Wahl ist die Szene zu Recht leer.
		var leser := DrehbuchLeser.new(drehbuch, sprache, {"wegwahl": "franchise"})
		for teil in ["hauptgeschichte", "nebenquests"]:
			for id in leser.szenen(teil):
				leser.starte(id)
				var schritte := _lies_bis_ende(leser)
				pruefe_wahr(not schritte.is_empty(), "%s/%s ist leer" % [sprache, id])
				for s in schritte:
					if s.has("text"):
						pruefe_wahr(not str(s["text"]).contains("`"), "%s/%s zeigt eine Entwicklernotiz: %s" % [sprache, id, s["text"]])


func test_prolog_beginnt_am_tor_mit_elfi() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	leser.starte("p_tor")
	var ort := leser.naechstes()
	pruefe_gleich(ort["art"], "ort")
	pruefe_wahr(str(ort["ort"]).begins_with("Hof Dornegg"), "Ort")
	var schritte := _lies_bis_ende(leser)
	var wahl: Array = schritte.filter(func(s): return s["art"] == "wahl")
	pruefe_gleich(wahl.size(), 1, "eine Wahl am Tor")
	pruefe_gleich(wahl[0]["optionen"].size(), 2, "zwei Antworten")
	pruefe_gleich(schritte[-1]["sprecher"], "Elfi", "Elfi hat das letzte Wort")


func test_wahl_fuehrt_in_ihren_zweig() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	leser.starte("s3_schluessel")
	# ohne Entscheidung zu Wagen 4 gilt der Fall "sonst": die drei Fragen
	var gesehen: Array = []
	for i in 50:
		var s := leser.naechstes()
		if s.is_empty():
			break
		if s["art"] == "wahl":
			pruefe_gleich(s["optionen"].size(), 3, "drei Fragen")
			leser.waehle(2)  # "Hast du es gewusst?"
			continue
		if s["art"] == "rede":
			gesehen.append(s["text"])
	pruefe_wahr(gesehen.has("Ja."), "Greta antwortet auf die richtige Frage")


func test_varianten_folgen_den_entscheidungen() -> void:
	var hoeflich := DrehbuchLeser.new(drehbuch, "de", {"akt_1.nordkranz_brief": "hoeflich_ablehnen"})
	hoeflich.starte("s3_preiskampf")
	var a := _lies_bis_ende(hoeflich).filter(func(s): return s["art"] == "rede").map(func(s): return s["text"])
	pruefe_wahr(a.has("Sie haben höflich abgelehnt. Das merke ich mir."), "höflich")
	var still := DrehbuchLeser.new(drehbuch, "de", {"akt_1.nordkranz_brief": "nicht_antworten"})
	still.starte("s3_preiskampf")
	var b := _lies_bis_ende(still).filter(func(s): return s["art"] == "rede").map(func(s): return s["text"])
	pruefe_wahr(b.has("Sie haben nicht geantwortet. Das ist auch eine Antwort."), "sonst-Fall")
	pruefe_wahr(not b.has("Sie haben höflich abgelehnt. Das merke ich mir."), "nicht beides")


func test_englisch_ist_englisch() -> void:
	var leser := DrehbuchLeser.new(drehbuch, "en")
	leser.starte("p_tor")
	var ort := leser.naechstes()
	pruefe_wahr(str(ort["ort"]).begins_with("Dornegg Yard"), "englischer Ort")
	pruefe_gleich(DrehbuchLeser.als_bbcode("**fett** und *kursiv*"), "[b]fett[/b] und [i]kursiv[/i]")


func test_platzhalter_werden_aus_dem_spiel_gefuellt() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	leser.werte = {"rohertrag_woche": "2.700 €"}
	pruefe_gleich(leser.ersetze("Du hast {rohertrag_woche} Rohertrag, {unbekannt}."), "Du hast 2.700 € Rohertrag, –.")


func test_entscheidungsantwort_meldet_ihre_option() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	leser.starte("s2_wagen_vier")
	for i in 60:
		var s := leser.naechstes()
		if s.is_empty():
			break
		if s["art"] == "wahl":
			var e := leser.waehle(0)
			pruefe_gleich(e, {"auftrag": "akt_2", "entscheidung": "wagen_vier", "wahl": "offenlegen"})
			return
	pruefe_wahr(false, "keine Wahl in s2_wagen_vier gefunden")


func test_kurzfassung_ohne_regie_und_in_haeppchen() -> void:
	# AP19: im Spiel keine Regie, Ort nur als Name, Reden hoechstens rund zwei Zeilen; gleiche Schritte wie Python.
	var lang := DrehbuchLeser.new(drehbuch)
	var kurz := DrehbuchLeser.new(drehbuch)
	kurz.kurz = true
	var zeichen_lang := 0
	var zeichen_kurz := 0
	var reden_kurz := 0
	for s in lang.szenen("hauptgeschichte"):
		lang.starte(s)
		kurz.starte(s)
		for x in _lies_bis_ende(lang):
			zeichen_lang += str(x.get("text", "")).length()
		for x in _lies_bis_ende(kurz):
			pruefe_wahr(x["art"] != "regie", "keine Regie in " + s)
			if x["art"] == "ort":
				pruefe_gleich(x["text"], "", "Ort nur als Name")
			if x["art"] == "rede":
				reden_kurz += 1
				var t := str(x["text"])
				pruefe_wahr(t.length() <= DrehbuchLeser.HAEPPCHEN or DrehbuchLeser.haeppchen(t).size() == 1,
					"Rede in Haeppchen: " + t.left(40))
			zeichen_kurz += str(x.get("text", "")).length()
	pruefe_wahr(zeichen_kurz * 100 < zeichen_lang * 75, "mindestens ein Viertel weniger Text: %d von %d" % [zeichen_kurz, zeichen_lang])
	var teile := DrehbuchLeser.haeppchen("Eins. Zwei ist länger als eins! Drei? " + "x".repeat(140) + ".", 40)
	pruefe_gleich(teile[0], "Eins. Zwei ist länger als eins! Drei?")
	pruefe_gleich(teile.size(), 2)


func test_namen_im_drehbuch() -> void:
	# AP23: Name ersetzt, ohne Spielfigur faellt die Anrede samt Komma weg (gleich wie Python).
	var leser := DrehbuchLeser.new(drehbuch)
	pruefe_gleich(leser.ersetze("Na endlich, {vorname}. Das Tor."), "Na endlich. Das Tor.")
	pruefe_gleich(leser.ersetze("Oh. Morgen, {name_sie}. Ich bin Jonas."), "Oh. Morgen. Ich bin Jonas.")
	leser.werte = {"vorname": "Ada", "name_sie": "Frau Dornegg"}
	pruefe_gleich(leser.ersetze("Na endlich, {vorname}."), "Na endlich, Ada.")
	leser.starte("s1_visitenkarte")
	leser.werte = {"anrede_brief": "Sehr geehrte Frau Dornegg"}
	var brief := ""
	for x in _lies_bis_ende(leser):
		if x["art"] == "schrift":
			brief = str(x["text"])
	pruefe_wahr(brief.begins_with("Sehr geehrte Frau Dornegg,"), brief.left(40))
