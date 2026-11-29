extends Testfall
## Region Grauthal (F2/F3): Fahrzeugmodell, Fahrparameter aus dem Zustand, Geometrie der Weltkarte.

var typen: Dictionary
var karte: Dictionary


func _init() -> void:
	typen = lade_json("res://daten/fahrzeuge_graubox.json")["typen"]
	karte = lade_json("res://daten/kern/weltkarte.json")


func test_glaettung_bleibt_in_form() -> void:
	var roh := Karosserie.profil_aus_massen(typen["mittelklasse"], "limousine")
	var weich := FahrzeugModell.glaetten(roh)
	pruefe_gleich(weich.size(), FahrzeugModell.STUETZSTELLEN)
	pruefe_nahe(float(weich[0]["z"]), -0.5, 1e-6, "Front")
	pruefe_nahe(float(weich[-1]["z"]), 0.5, 1e-6, "Heck")
	for i in weich.size():
		pruefe_wahr(float(weich[i]["oben"]) > float(weich[i]["unten"]), "oben ueber unten bei %d" % i)
		if i > 0:
			pruefe_wahr(float(weich[i]["z"]) > float(weich[i - 1]["z"]), "z steigt bei %d" % i)


func test_jeder_typ_ergibt_ein_modell() -> void:
	for t in typen:
		var m := FahrzeugModell.baue(typen[t], Color.RED, {}, "", true)
		pruefe_wahr(m.get_node_or_null("Karosserie") != null, "Karosserie " + t)
		pruefe_wahr(m.get_node_or_null("Fenster") != null, "Fenster " + t)
		pruefe_gleich(m.get_children().filter(func(k): return k.name.begins_with("Rad_")).size(), 4, "vier Raeder " + t)
		m.free()


func test_maengel_wirken_auf_die_fahrt() -> void:
	var gut := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {"bremsen": 2, "motor": 2, "reifen": 2}, "gut")
	var schlecht := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {"bremsen": 4, "motor": 5, "reifen": 5, "fahrwerk": 4}, "schlecht")
	pruefe_nahe(schlecht.max_bremse / gut.max_bremse, 0.45, 1e-6, "Bremsen Stufe 4")
	pruefe_nahe(schlecht.max_kraft / gut.max_kraft, 0.4, 1e-6, "Motor Stufe 5")
	var rad_gut: VehicleWheel3D = gut.get_children().filter(func(k): return k is VehicleWheel3D)[0]
	var rad_schlecht: VehicleWheel3D = schlecht.get_children().filter(func(k): return k is VehicleWheel3D)[0]
	pruefe_nahe(rad_schlecht.wheel_friction_slip / rad_gut.wheel_friction_slip, 0.5, 1e-6, "Reifen Stufe 5")
	pruefe_wahr(rad_schlecht.suspension_stiffness < rad_gut.suspension_stiffness, "Fahrwerk weicher")
	pruefe_gleich(gut.get_children().filter(func(k): return k is VehicleWheel3D).size(), 4)
	pruefe_nahe(gut.mass, float(typen["kompaktklasse"]["leergewicht_kg"]), 1e-6, "Masse aus dem Katalog")
	gut.free()
	schlecht.free()


func test_punkt_auf_linie() -> void:
	var r := WeltBauer.punkt_auf_linie([[0, 0], [10, 0], [10, 10]], 0.75)
	pruefe_wahr((r[0] as Vector2).is_equal_approx(Vector2(10, 5)), "drei Viertel der Strecke")
	pruefe_wahr((r[1] as Vector2).is_equal_approx(Vector2(0, 1)), "Richtung nach Sueden")
	pruefe_nahe(WeltBauer.abstand_zur_linie(Vector2(5, 3), [[0, 0], [10, 0]]), 3.0, 1e-6)
	pruefe_wahr(WeltBauer.im_polygon(Vector2(1, 1), [[0, 0], [2, 0], [2, 2], [0, 2]]))


func test_karte_hat_alle_orte() -> void:
	var welt: Dictionary = lade_json("res://daten/kern/welt.json")
	pruefe_gleich(karte["orte"].size(), welt["orte"].size(), "32 Orte")
