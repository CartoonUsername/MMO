extends Testfall
## Wirtschaftskern gegen die Python-Referenz tools/preissim.py (M1, ap_golden_wirtschaft).
## Geld wird auf den Cent verglichen, Faktoren auf 1e-12. Vergleichswerte:
## res://tests/golden/wirtschaft.json, erzeugt von tools/erzeuge_golden.py.

var golden: Dictionary = {}
var modell: Dictionary = {}
var kanon: Dictionary = {}
var maerkte: Dictionary = {}


func _init() -> void:
	golden = _lies("res://tests/golden/wirtschaft.json")
	modell = _lies("res://daten/kern/preismodell.json")
	kanon = KernBewertung.kanon_tabellen(_lies("res://daten/kern/kanon.json"))
	for s in ["autohaus", "golden"]:
		maerkte[s] = KernMarkt.new(s, modell, kanon)


func _lies(pfad: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func test_samen_wie_python() -> void:
	for f in golden["samen"]:
		pruefe_gleich(str(KernMarkt.samen(f["teile"].map(func(t): return int(t) if typeof(t) == TYPE_FLOAT else t))),
			# als Text gespeichert: JSON liest 56-Bit-Ganzzahlen als Kommazahl und verliert Stellen
			str(f["wert"]), str(f["teile"]))


func test_ursachenplan() -> void:
	for seed in golden["ursachen"]:
		var ist: Array = maerkte[seed]._ursachen
		var soll: Array = golden["ursachen"][seed]
		pruefe_gleich(ist.size(), soll.size(), "Anzahl Ursachen " + seed)
		for i in mini(ist.size(), soll.size()):
			var s: Array = soll[i]
			pruefe_wahr(ist[i]["id"] == s[0] and ist[i]["start"] == int(s[1]) and ist[i]["ende"] == int(s[2])
				and ist[i]["marke"] == s[3], "%s Ursache %d" % [seed, i])


func test_marktindex() -> void:
	for f in golden["markt"]:
		var m: KernMarkt = maerkte[f["seed"]]
		var t := int(f["markttag"])
		var idx := m.index(f["segment"], t, f["marke"])
		var name := "%s/%d/%s" % [f["seed"], t, f["segment"]]
		pruefe_nahe(idx["wert"], f["wert"], 1e-12, name)
		pruefe_gleich(idx["ursachen"], f["ursachen"], name + " Ursachen")
		pruefe_nahe(m.index_antrieb("elektro", t), f["antrieb_elektro"], 1e-12, name + " elektro")
		pruefe_nahe(m.index_antrieb("diesel", t), f["antrieb_diesel"], 1e-12, name + " diesel")


func test_saison_und_zielrohertrag() -> void:
	for f in golden["saison"]:
		pruefe_nahe(KernBewertung.saisonfaktor(f["segment"], int(f["monat"]), modell), f["faktor"], 1e-12, f["segment"])
	for f in golden["zielrohertrag"]:
		pruefe_gleich(KernKalkulation.cent(KernKalkulation.zielrohertrag(f["marktwert_eur"], modell)["betrag_eur"]),
			int(f["betrag_cent"]), str(f["marktwert_eur"]))


func test_v8_beispielrechnung() -> void:
	var b: Dictionary = golden["v8_beispiel"]
	var st := KernKalkulation.differenzbesteuerung(b["einkauf_eur"], b["verkauf_eur"], modell)
	pruefe_gleich(KernKalkulation.cent(st["marge_eur"]), int(b["marge_cent"]), "Marge")
	pruefe_gleich(KernKalkulation.cent(st["umsatzsteuer_eur"]), int(b["umsatzsteuer_cent"]), "USt 19/119")


func test_fahrzeuge_auf_den_cent() -> void:
	for i in golden["fahrzeuge"].size():
		var fall: Dictionary = golden["fahrzeuge"][i]
		var f := KernBewertung.fahrzeug(fall["fahrzeug"])
		var m: KernMarkt = maerkte[fall["seed"]]
		var tag := KernBewertung.tag_aus_spieltag(int(fall["spieltag"]), modell)
		var name := "Fahrzeug %d" % i
		for feld in fall["tag"]:
			pruefe_gleich(tag[feld], int(fall["tag"][feld]), name + " Tag." + feld)
		var mw := KernBewertung.marktwert(f, tag, m, modell, kanon)
		pruefe_gleich(KernKalkulation.cent(mw["marktwert_eur"]), int(fall["marktwert_cent"]), name + " Marktwert")
		pruefe_gleich(KernKalkulation.cent(mw["inseratsniveau_eur"]), int(fall["inseratsniveau_cent"]), name + " Inseratsniveau")
		pruefe_gleich(KernKalkulation.cent(mw["grundwert_eur"]), int(fall["grundwert_cent"]), name + " Grundwert")
		pruefe_gleich(KernKalkulation.cent(mw["maengelabzug_eur"]), int(fall["maengelabzug_cent"]), name + " Maengelabzug")
		pruefe_gleich(mw["marktursachen"], fall["marktursachen"], name + " Ursachen")
		for faktor in fall["faktoren"]:
			pruefe_nahe(mw["faktoren"][faktor], fall["faktoren"][faktor], 1e-12, name + " Faktor " + faktor)
		var v: float = mw["marktwert_eur"]

		var e: Dictionary = fall["max_einkauf"]
		var ek := KernKalkulation.max_einkaufspreis(f, tag, m, maerkte["autohaus"], modell, kanon, e["optionen"])
		for k in e:
			if k != "optionen":
				pruefe_gleich(KernKalkulation.cent(ek[k]), int(e[k]), name + " " + k)

		var sk := KernKalkulation.standkosten(fall["standkosten"]["markttage"], f, v, modell, kanon)
		pruefe_gleich(KernKalkulation.cent(sk["satz_eur_je_markttag"]), int(fall["standkosten"]["satz_cent"]), name + " Standkostensatz")
		pruefe_gleich(KernKalkulation.cent(sk["gesamt_eur"]), int(fall["standkosten"]["gesamt_cent"]), name + " Standkosten")

		var gw := KernKalkulation.gewaehrleistungsrisiko(f, v, fall["gewaehrleistung"]["offengelegt"], modell)
		pruefe_gleich(KernKalkulation.cent(gw["ruecklage_eur"]), int(fall["gewaehrleistung"]["ruecklage_cent"]), name + " Gewaehrleistung")
		pruefe_nahe(gw["risikofaktor"], fall["gewaehrleistung"]["risikofaktor"], 1e-12, name + " Risikofaktor")

		pruefe_gleich(KernKalkulation.cent(KernKalkulation.hu_erwartungskosten(f, modell, kanon)["gesamt_eur"]),
			int(fall["hu_cent"]), name + " HU")
		var st := KernKalkulation.differenzbesteuerung(fall["steuer"]["einkauf_eur"], fall["steuer"]["verkauf_eur"], modell)
		pruefe_gleich(KernKalkulation.cent(st["umsatzsteuer_eur"]), int(fall["steuer"]["umsatzsteuer_cent"]), name + " USt")
