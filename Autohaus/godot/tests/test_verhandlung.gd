extends Testfall
## Verkaufsgespraech gegen die Python-Referenz tools/verhandlungssim.py (M1, ap_verhandlung_kern):
## 120 Gespraechslagen, jede mit allen elf Vorgehen. Geld auf den Cent, Zuege und Gruende exakt.
## Vergleichswerte: res://tests/golden/verhandlung.json, erzeugt von tools/erzeuge_golden.py.

var golden: Dictionary = {}
var modell: Dictionary = {}
var kanon: Dictionary = {}
var vd: Dictionary = {}


func _init() -> void:
	golden = _lies("res://tests/golden/verhandlung.json")
	modell = _lies("res://daten/kern/preismodell.json")
	kanon = KernBewertung.kanon_tabellen(_lies("res://daten/kern/kanon.json"))
	vd = _lies("res://daten/kern/verhandlung.json")


func _lies(pfad: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func _cent(x: float) -> int:
	return KernKalkulation.cent(x)


func test_lagen_und_alle_vorgehen() -> void:
	var seed: String = golden["seed"]
	var markt := KernMarkt.new(seed, modell, kanon)
	var standard := KernMarkt.new("autohaus", modell, kanon)
	for fall in golden["faelle"]:
		var i := int(fall["nummer"])
		var lage := KernVerhandlungLage.erzeuge_lage(i, seed, markt, standard, modell, kanon, vd)
		var name := "Lage %d" % i
		for feld in fall["cent"]:
			pruefe_gleich(_cent(lage[feld]), int(fall["cent"][feld]), name + " " + feld)
		pruefe_gleich(lage["standtage"], int(fall["standtage"]), name + " Standtage")
		pruefe_gleich(lage["einwaende"], fall["einwaende"], name + " Einwaende")
		var belege: Array = lage["belege_vorhanden"].keys()
		belege.sort()
		pruefe_gleich(belege, fall["belege"], name + " Belege")
		pruefe_gleich(lage["posten"].size(), fall["posten"].size(), name + " Anzahl Posten")
		for j in mini(lage["posten"].size(), fall["posten"].size()):
			pruefe_gleich(lage["posten"][j][0], fall["posten"][j][0], name + " Posten")
			pruefe_gleich(_cent(lage["posten"][j][1]), int(fall["posten"][j][1]), name + " Posten-Betrag")
		var k: Dictionary = lage["kunde"]
		for feld in ["typ", "quelle", "hat_altfahrzeug"]:
			pruefe_gleich(k[feld], fall["kunde"][feld], name + " Kunde " + feld)
		for feld in ["geduld", "vertrauen", "besuch"]:
			pruefe_gleich(int(k[feld]), int(fall["kunde"][feld]), name + " Kunde " + feld)
		pruefe_gleich(_cent(k["budget_eur"]), int(fall["kunde"]["budget_cent"]), name + " Budget")
		for v in fall["ergebnisse"]:
			var soll: Dictionary = fall["ergebnisse"][v]
			var ist := KernGespraech.new(lage, v, vd, modell).spielen()
			var n := "%s/%s" % [name, v]
			pruefe_gleich(ist["abschluss"], soll["abschluss"], n + " Abschluss")
			pruefe_gleich(ist["grund"], soll["grund"], n + " Grund")
			for feld in ["preis", "nachlass", "deckungsbeitrag", "rohertrag", "zusatz_db", "schaetzung"]:
				pruefe_gleich(_cent(ist[feld + "_eur"]), int(soll[feld + "_cent"]), n + " " + feld)
			for feld in ["runden", "eingaben", "geduld_rest", "vertrauen_ende", "mit_beleg", "mit_zugestaendnis", "mit_preis"]:
				pruefe_gleich(int(ist[feld]), int(soll[feld]), n + " " + feld)
			for feld in ["offenlegung", "taeuschung_entdeckt"]:
				pruefe_gleich(ist[feld], soll[feld], n + " " + feld)


func test_zuege_einzeln_wie_der_spieler() -> void:
	# Der Spieler ruft dieselben Zuege einzeln auf; der Kern bleibt dabei ohne Wuerfel.
	var markt := KernMarkt.new("golden-k2", modell, kanon)
	var standard := KernMarkt.new("autohaus", modell, kanon)
	var lage := KernVerhandlungLage.erzeuge_lage(3, "golden-k2", markt, standard, modell, kanon, vd)
	var a := KernGespraech.new(lage, "lehrbuch", vd, modell)
	var b := KernGespraech.new(lage, "lehrbuch", vd, modell)
	a.bedarf()
	b.bedarf()
	pruefe_gleich(a.geduld, int(lage["kunde"]["geduld"]) - 1, "Bedarf kostet eine Geduld")
	pruefe_gleich(a.kundenforderung(), b.kundenforderung(), "gleiche Lage, gleiche Forderung - Neuladen bringt nichts")
	var vorher := a.zugestaendnis_aufwand
	if a.freie_zugabe():
		pruefe_wahr(a.zugestaendnis_aufwand > vorher, "Zugabe kostet eigenen Aufwand")
		pruefe_wahr(a.zugestaendnis_wert > 0.0, "Zugabe hebt die Zahlungsbereitschaft")
