class_name HofBauer
extends Node3D
## Baut den Hof aus daten/hof.json: Grundstueck, Stellplatzreihen mit Markierungen, Gebaeude,
## Werkstattplaetze und Einrichtung. Danach setzt er die Fahrzeuge aus fahrzeuge_graubox.json
## auf ihre Plaetze. Alles in Metern; nichts ist im Code festverdrahtet.

var platz_positionen: Dictionary = {}
var mit_fahrzeugen := true     ## false in der Weltansicht: dort stehen die Autos aus dem Spielstand
var ohne_umland := false       ## true in der Weltansicht: das Gelaende baut der WeltBauer   ## "reihe:nr" -> {pos: Vector3, drehung: float}
var statistik: Dictionary = {}


func baue() -> void:
	var hof: Dictionary = Daten.hof
	if hof.is_empty():
		push_error("HofBauer: keine Hofdaten")
		return

	var g: Dictionary = hof["grundstueck"]
	var breite := float(g["breite"])
	var tiefe := float(g["tiefe"])

	_grundflaeche(breite, tiefe)
	_reihen(hof)
	_gebaeude(hof)
	_werkstattplaetze(hof)
	_einrichtung(hof, breite, tiefe)
	if mit_fahrzeugen:
		_fahrzeuge()

	statistik = {
		"grundstueck_qm": breite * tiefe,
		"stellplaetze": platz_positionen.size(),
		"fahrzeuge": _gezaehlt,
	}


var _gezaehlt := 0


func _grundflaeche(breite: float, tiefe: float) -> void:
	# Umland: grosse graugruene Flaeche, damit der Hof nicht im Nichts steht
	if not ohne_umland:
		var umland := _flaeche(Vector2(breite + 120.0, tiefe + 120.0), Color(0.30, 0.35, 0.28), 0.95)
		umland.position = Vector3(breite * 0.5, -0.04, tiefe * 0.5)
		add_child(umland)

	var asphalt := _flaeche(Vector2(breite, tiefe), Color(0.235, 0.243, 0.255), 0.92)
	asphalt.position = Vector3(breite * 0.5, 0.0, tiefe * 0.5)
	asphalt.name = "Asphalt"
	add_child(asphalt)

	# Randstein als schmaler heller Rahmen
	for seite in [Vector3(breite * 0.5, 0.02, 0.1), Vector3(breite * 0.5, 0.02, tiefe - 0.1)]:
		var kante := _box(Vector3(breite, 0.12, 0.2), Color(0.55, 0.55, 0.52), 0.9)
		kante.position = seite
		add_child(kante)
	for seite in [Vector3(0.1, 0.02, tiefe * 0.5), Vector3(breite - 0.1, 0.02, tiefe * 0.5)]:
		var kante2 := _box(Vector3(0.2, 0.12, tiefe), Color(0.55, 0.55, 0.52), 0.9)
		kante2.position = seite
		add_child(kante2)


func _reihen(hof: Dictionary) -> void:
	var typen: Dictionary = hof["stellplatz_typen"]
	for r in hof["reihen"]:
		var typ: Dictionary = typen[r["typ"]]
		var pb := float(typ["breite"])
		var pl := float(typ["laenge"])
		var markierung := Color.from_string(String(typ["farbe_markierung"]), Color.WHITE)
		var ursprung := _vec(r["ursprung"])
		var richtung := _vec(r["richtung"]).normalized()
		var drehung := float(r["ausrichtung_grad"])
		var quer := Vector3(richtung.z, 0, -richtung.x)   # senkrecht zur Reihenrichtung

		for i in int(r["anzahl"]):
			var mitte: Vector3 = ursprung + richtung * (pb * (i + 0.5)) + quer * (-pl * 0.5)
			mitte.y = 0.0
			# Bodenplatte des Stellplatzes, leicht heller als der Asphalt
			var platte := _flaeche(Vector2(pb - 0.08, pl - 0.08), Color(0.27, 0.28, 0.29), 0.95)
			platte.position = mitte + Vector3(0, 0.012, 0)
			platte.rotation_degrees = Vector3(0, drehung, 0)
			add_child(platte)
			# Markierungslinien links und rechts (10 cm breit, wie auf echten Hoefen)
			for s in [-1, 1]:
				var linie := _box(Vector3(0.10, 0.02, pl), markierung, 0.85)
				linie.position = mitte + quer * 0.0 + richtung * (s * pb * 0.5) + Vector3(0, 0.016, 0)
				linie.rotation_degrees = Vector3(0, drehung, 0)
				add_child(linie)
			# Abschlusslinie am Kopfende
			var kopf := _box(Vector3(pb, 0.02, 0.10), markierung, 0.85)
			kopf.position = mitte + quer * (pl * 0.5) + Vector3(0, 0.016, 0)
			kopf.rotation_degrees = Vector3(0, drehung, 0)
			add_child(kopf)

			platz_positionen["%s:%d" % [r["id"], i]] = {"pos": mitte, "drehung": drehung}


func _gebaeude(hof: Dictionary) -> void:
	for geb in hof["gebaeude"]:
		var p := _vec(geb["position"])
		var b := float(geb["breite"])
		var t := float(geb["tiefe"])
		var h := float(geb["hoehe"])
		var farbe := Color.from_string(String(geb["farbe"]), Color(0.6, 0.6, 0.6))
		var koerper := _box(Vector3(b, h, t), farbe, 0.85)
		koerper.position = p + Vector3(b * 0.5, h * 0.5, t * 0.5)
		koerper.name = String(geb["id"])
		add_child(koerper)

		# Flachdach mit Attika, damit die Graubox nicht wie ein nackter Quader wirkt
		var dach := _box(Vector3(b + 0.3, 0.25, t + 0.3), Color(0.33, 0.34, 0.36), 0.9)
		dach.position = p + Vector3(b * 0.5, h + 0.12, t * 0.5)
		add_child(dach)

		if geb.has("glasfront"):
			var gf: Dictionary = geb["glasfront"]
			var gh := float(gf["hoehe"])
			var glas := _box(Vector3(b - 1.0, gh, 0.12), Color.from_string(String(gf["farbe"]), Color(0.35, 0.6, 0.8)), 0.1, 0.0, true)
			glas.position = p + Vector3(b * 0.5, gh * 0.5 + 0.25, -0.05)
			add_child(glas)

		for tor in geb.get("tore", []):
			var tb := float(tor["breite"])
			var th := float(tor["hoehe"])
			var t_mesh := _box(Vector3(tb, th, 0.14), Color(0.20, 0.22, 0.25), 0.7)
			t_mesh.position = p + Vector3(float(tor["position_x"]) + tb * 0.5, th * 0.5, -0.06)
			add_child(t_mesh)

		var schild := Label3D.new()
		schild.text = String(geb["name_de"])
		schild.font_size = 64
		schild.pixel_size = 0.004
		schild.position = p + Vector3(b * 0.5, h + 0.75, t * 0.5)
		schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		schild.modulate = Color(0.92, 0.94, 0.97)
		schild.outline_size = 18
		schild.outline_modulate = Color(0.05, 0.06, 0.08, 0.9)
		add_child(schild)


func _werkstattplaetze(hof: Dictionary) -> void:
	for w in hof.get("werkstattplaetze", []):
		var p := _vec(w["position"])
		var b := float(w["breite"])
		var l := float(w["laenge"])
		var flaeche := _flaeche(Vector2(b, l), Color(0.34, 0.35, 0.37), 0.9)
		flaeche.position = p + Vector3(0, 0.02, 0)
		add_child(flaeche)
		# Zwei-Saeulen-Hebebuehne als zwei Pfosten mit Armen
		for s in [-1, 1]:
			var saeule := _box(Vector3(0.28, 3.0, 0.28), Color(0.78, 0.55, 0.12), 0.6, 0.3)
			saeule.position = p + Vector3(s * (b * 0.5 - 0.5), 1.5, 0)
			add_child(saeule)
		platz_positionen["werkstatt:%s" % w["id"]] = {"pos": p, "drehung": 0.0}


func _einrichtung(hof: Dictionary, breite: float, tiefe: float) -> void:
	for e in hof.get("einrichtung", []):
		var p := _vec(e["position"])
		match String(e["typ"]):
			"mast":
				var mast := _zylinder(0.07, float(e["hoehe"]), Color(0.75, 0.76, 0.78), 0.4, 0.6)
				mast.position = p + Vector3(0, float(e["hoehe"]) * 0.5, 0)
				add_child(mast)
				var fahne := _box(Vector3(0.05, 1.4, 0.9), Color(0.29, 0.64, 1.0), 0.8)
				fahne.position = p + Vector3(0.45, float(e["hoehe"]) - 0.9, 0)
				add_child(fahne)
			"lichtmast":
				var lm := _zylinder(0.09, float(e["hoehe"]), Color(0.45, 0.46, 0.48), 0.7)
				lm.position = p + Vector3(0, float(e["hoehe"]) * 0.5, 0)
				add_child(lm)
				var kopf := _box(Vector3(0.7, 0.14, 0.35), Color(0.85, 0.85, 0.8), 0.4, 0.0, false, Color(0.4, 0.4, 0.35))
				kopf.position = p + Vector3(0, float(e["hoehe"]), 0)
				add_child(kopf)
			"schild":
				var pfosten := _zylinder(0.06, 2.2, Color(0.5, 0.5, 0.52), 0.7)
				pfosten.position = p + Vector3(0, 1.1, 0)
				add_child(pfosten)
				var tafel := _box(Vector3(float(e["breite"]), float(e["hoehe"]), 0.08), Color(0.16, 0.18, 0.22), 0.6)
				tafel.position = p + Vector3(0, 2.2, 0)
				add_child(tafel)
				var txt := Label3D.new()
				txt.text = "AUTOHAUS\nDORNEGG"
				txt.font_size = 40
				txt.pixel_size = 0.0035
				txt.position = p + Vector3(0, 2.2, -0.06)
				txt.modulate = Color(1, 0.84, 0.37)
				add_child(txt)
			"waschplatz":
				var wp := _flaeche(Vector2(float(e["breite"]), float(e["tiefe"])), Color(0.30, 0.33, 0.36), 0.75)
				wp.position = p + Vector3(0, 0.015, 0)
				add_child(wp)
			"einfahrt":
				var ein := _flaeche(Vector2(float(e["breite"]), 3.0), Color(0.20, 0.21, 0.22), 0.9)
				ein.position = p + Vector3(0, 0.02, -1.0)
				add_child(ein)


func _fahrzeuge() -> void:
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	for f in Daten.fahrzeuge.get("bestand", []):
		var platz: String = f.get("platz", "")
		if not platz_positionen.has(platz):
			continue
		var typ: Dictionary = typen.get(f.get("typ", ""), {})
		if typ.is_empty():
			continue
		var info: Dictionary = platz_positionen[platz]
		var knoten := FahrzeugBauer.baue(
			typ,
			Daten.farbe(String(f.get("farbe", "grau"))),
			Daten.zustand_optik(int(f.get("zustand", 3))),
			""
		)
		knoten.position = info["pos"] + Vector3(0, float(f.get("angehoben", 0.0)), 0)
		knoten.rotation_degrees = Vector3(0, float(info["drehung"]), 0)
		knoten.name = "Fahrzeug_" + String(f.get("id", "?"))
		knoten.set_meta("fahrzeug", f)
		knoten.set_meta("typ", typ)
		add_child(knoten)
		_gezaehlt += 1


# ---------------------------------------------------------------- Hilfsformen ----
func _flaeche(groesse: Vector2, farbe: Color, rauheit: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = groesse
	mi.mesh = p
	mi.material_override = _mat(farbe, rauheit, 0.0)
	return mi


func _box(groesse: Vector3, farbe: Color, rauheit: float, metall: float = 0.0, durchsichtig: bool = false, leuchten: Color = Color.BLACK) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	mi.mesh = b
	var m := _mat(farbe, rauheit, metall, leuchten)
	if durchsichtig:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.45
	mi.material_override = m
	return mi


func _zylinder(radius: float, hoehe: float, farbe: Color, rauheit: float, metall: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = hoehe
	c.radial_segments = 12
	mi.mesh = c
	mi.material_override = _mat(farbe, rauheit, metall)
	return mi


func _mat(farbe: Color, rauheit: float, metall: float, leuchten: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = clampf(rauheit, 0.02, 1.0)
	m.metallic = clampf(metall, 0.0, 1.0)
	if leuchten != Color.BLACK:
		m.emission_enabled = true
		m.emission = leuchten
	return m


func _vec(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
