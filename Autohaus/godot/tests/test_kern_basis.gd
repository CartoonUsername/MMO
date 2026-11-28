extends Testfall
## Kern-Grundgeruest gegen die Python-Referenz (M1, ap_kern_basis).
## Vergleichswerte: res://tests/golden/kern_basis.json, erzeugt von tools/erzeuge_golden.py.

var golden: Dictionary = {}
var kanon: Dictionary = {}


func _init() -> void:
	golden = KernRechnen.ganzzahlig(_lies("res://tests/golden/kern_basis.json"))
	kanon = KernRechnen.ganzzahlig(_lies("res://daten/kern/kanon.json"))


func _lies(pfad: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func test_zufall_ist_byte_gleich() -> void:
	for f in golden["zufall"]:
		var u := KernZufall.zufall(f["seed"], f["strom"], f["anlass"], f["tag"], f["zaehler"])
		pruefe_gleich(u, float(f["u"]), "%s/%s/%s/%d/%d" % [f["seed"], f["strom"], f["anlass"], f["tag"], f["zaehler"]])


func test_kalender() -> void:
	for soll in golden["kalender"]:
		var ist := KernKalender.datum(soll["spieltag"], kanon)
		for feld in soll:
			pruefe_gleich(ist[feld], soll[feld], "Spieltag %d, Feld %s" % [soll["spieltag"], feld])


func test_markttag_zu_spieltag() -> void:
	pruefe_gleich(KernKalender.spieltag_aus_markttag(0), 1)
	pruefe_gleich(KernKalender.spieltag_aus_markttag(6), 1)
	pruefe_gleich(KernKalender.spieltag_aus_markttag(7), 2)


func test_rundung() -> void:
	for f in golden["rundung"]:
		pruefe_gleich(KernRechnen.teile_gerundet(f["a"], f["b"]), f["ergebnis"], "%d / %d" % [f["a"], f["b"]])


func test_kanonische_schreibweise() -> void:
	for f in golden["kanonisch"]:
		pruefe_gleich(KernRechnen.kanonisch(f["wert"]), f["text"])


func test_protokoll_pruefsumme() -> void:
	var p := KernProtokoll.new(kanon)
	for e in golden["protokoll"]["ereignisse"]:
		p.schreibe(e["tag"], e["markttag"], e["id"], e["parameter"])
	pruefe_gleich(p.ereignisse.size(), golden["protokoll"]["ereignisse"].size())
	pruefe_gleich(p.pruefsumme(), golden["protokoll"]["pruefsumme"])


func test_alle_statistiken() -> void:
	var defs := {}
	for s in kanon["statistiken"]:
		defs[s["id"]] = s
	var ereignisse: Array = golden["protokoll"]["ereignisse"]
	for sid in golden["statistik"]:
		var ist: Variant = KernStatistik.wert(defs[sid], ereignisse)
		var soll: Variant = golden["statistik"][sid]
		if soll == null:
			pruefe_wahr(ist == null, "%s: erwartet null, ist %s" % [sid, str(ist)])
		else:
			pruefe_gleich(ist, soll, sid)


func test_alle_bedingungen() -> void:
	var defs := {}
	for s in kanon["statistiken"]:
		defs[s["id"]] = s
	var ereignisse: Array = golden["protokoll"]["ereignisse"]
	for f in golden["bedingungen"]:
		var ist := KernTrigger.erfuellt(f["bedingung"], ereignisse, defs, golden["heute"])
		pruefe_gleich(ist, f["erfuellt"], f["name"])
