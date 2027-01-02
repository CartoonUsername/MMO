extends Testfall
## AP172/AP173: Minikarte (voraus ist oben, rechts ist rechts), Tachoskala, Infoleiste, ausblendende Felder.


func test_minikarte_dreht_mit_der_blickrichtung() -> void:
	var z := Vector2(100, 100)
	var vor := Vector2(0, 1)  # Fahrt nach +Z; links vom Auto ist dann +X (fahrbares_auto)
	var vorn := HudKarte.bild(Vector2(0, 10), Vector2.ZERO, vor, 2.0, z)
	pruefe_wahr(vorn.is_equal_approx(Vector2(100, 80)), "voraus ist oben")
	var links := HudKarte.bild(Vector2(10, 0), Vector2.ZERO, vor, 2.0, z)
	pruefe_wahr(links.is_equal_approx(Vector2(80, 100)), "+X liegt links")
	var nord := HudKarte.bild(Vector2(0, -5), Vector2.ZERO, Vector2(0, -1), 1.0, z)
	pruefe_wahr(nord.is_equal_approx(Vector2(100, 95)), "Blick nach Norden: Norden oben")


func test_tachobogen_bleibt_auf_der_skala() -> void:
	pruefe_nahe(HudTacho.winkel(0.0, 6000.0), HudTacho.VON, 1e-5, "Anfang")
	pruefe_nahe(HudTacho.winkel(3000.0, 6000.0), (HudTacho.VON + HudTacho.BIS) * 0.5, 1e-5, "Mitte")
	pruefe_nahe(HudTacho.winkel(9000.0, 6000.0), HudTacho.BIS, 1e-5, "nicht ueber das Ende")


func test_leeres_feld_verschwindet_und_zu_fuss_ohne_tacho() -> void:
	var hud := FahrHud.new()
	var zelle: Control = hud.ziel.get_parent().get_parent().get_parent()
	hud.zeige(hud.ziel, "Hof")
	pruefe_wahr(zelle.visible, "Zielzelle sichtbar")
	hud.zeige(hud.ziel, "")
	pruefe_wahr(not zelle.visible, "ohne Ziel keine Zelle")
	hud.zeige(hud.meldung, "Rums")
	pruefe_wahr((hud.meldung.get_parent() as Control).visible, "Meldung sichtbar")
	hud.zeige(hud.meldung, "")
	pruefe_wahr(not (hud.meldung.get_parent() as Control).visible, "leere Tafel weg")
	hud.modus(false, true)
	pruefe_wahr(not hud.tacho.visible and hud.karte.visible, "zu Fuss nur die Karte")
	hud.modus(true, false)
	pruefe_wahr(not hud.tacho.visible and not hud.karte.visible and hud.leiste.visible, "grosse Karte: nur die Leiste")
	hud.hilfe_setzen("W/S")
	hud.hilfe_umschalten()
	pruefe_wahr(not (hud.hilfe.get_parent() as Control).visible and hud.hilfe_hinweis.visible, "H blendet aus")
	hud.free()


func test_befund_warnt_nicht_nur_mit_farbe() -> void:
	var hud := FahrHud.new()
	hud.befund_setzen("Bremsen schwach", true)
	pruefe_wahr(hud._warnzeichen.visible, "Dreieck vor dem Befund")
	hud.befund_setzen("Nichts", false)
	pruefe_wahr(not hud._warnzeichen.visible, "ohne Befund kein Dreieck")
	hud.free()


func test_leiste_passt_auf_das_steam_deck() -> void:
	var hud := FahrHud.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(hud)
	hud.zeige(hud.ort, "Walbek")
	hud.strasse.text = "Eine sehr lange Strasse am Ende der Welt in Richtung Lindhafen"
	hud.zeige(hud.ziel, "Hof des Autohauses Dornegg mit sehr langem Namen")
	hud.fahrzeug.text = "Nirako Sportlimousine mit allem Drum und Dran"
	hud.zeige(hud.bestand, "88 von 88")
	hud.zeige(hud.uhr, "23:59 Uhr")
	hud.datum.text = "Donnerstag, 28. September, Jahr 12"
	hud.zeige(hud.kasse, "-9.999.999,99 €")
	pruefe_wahr(hud.leiste.get_combined_minimum_size().x <= 1280.0,
		"Leiste braucht %d px" % int(hud.leiste.get_combined_minimum_size().x))
	hud.free()


func test_karte_liest_strassen_und_wasser() -> void:
	var karte := HudKarte.new()
	karte.lade({"strassen": [{"linie": [[0, 0], [100, 0]], "breite": 10}],
		"wasser": [{"linie": [[0, 50], [0, 90]], "breite": 30}, {"polygon": [[0, 0], [5, 0], [5, 5]]}]},
		PackedVector2Array())
	pruefe_gleich(karte._strassen.size(), 1, "Strasse")
	pruefe_gleich(karte._wasserlinien.size(), 1, "Fluss")
	pruefe_gleich(karte._wasserflaechen.size(), 1, "Becken")
	pruefe_wahr((karte._strassen[0]["kiste"] as Rect2).has_point(Vector2(50, 4)), "Kiste mit Strassenbreite")
	karte.free()
