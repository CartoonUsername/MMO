extends Testfall
## AP172: Minikarte (voraus ist oben, rechts ist rechts), Tachoskala, ausblendende Felder.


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
	hud.zeige(hud.ziel, "Hof")
	pruefe_wahr((hud.ziel.get_parent() as Control).visible, "Tafel sichtbar")
	hud.zeige(hud.ziel, "")
	pruefe_wahr(not (hud.ziel.get_parent() as Control).visible, "leere Tafel weg")
	hud.modus(false, true)
	pruefe_wahr(not hud.tacho.visible and hud.karte.visible, "zu Fuss nur die Karte")
	hud.modus(true, false)
	pruefe_wahr(not hud.tacho.visible and not hud.karte.visible, "auf der grossen Karte beides weg")
	hud.hilfe_setzen("W/S")
	hud.hilfe_umschalten()
	pruefe_wahr(not (hud.hilfe.get_parent() as Control).visible and hud.hilfe_hinweis.visible, "H blendet aus")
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
