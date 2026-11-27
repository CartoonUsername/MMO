class_name FahrzeugBauer
extends RefCounted
## Baut ein Graubox-Fahrzeug zur Laufzeit aus den Werten in daten/fahrzeuge_graubox.json.
## Kein importiertes 3D-Modell: Karosserie, Fensterband, Raeder und Leuchten entstehen aus den
## Massen in der JSON (Laenge, Breite, Hoehe, Radstand, Spurweite, Raddurchmesser, Bauform).
## So bleibt der Fahrzeugkatalog die einzige Wahrheit, und ein geaenderter Wert ist sofort im Bild zu sehen.

const GLAS := Color(0.10, 0.13, 0.18)
const REIFEN := Color(0.065, 0.065, 0.07)
const FELGE := Color(0.70, 0.72, 0.76)


static func baue(typ: Dictionary, lack: Color, zustand: Dictionary, bauform: String = "") -> Node3D:
	var wurzel := Node3D.new()
	wurzel.name = "Fahrzeug"

	var laenge := float(typ["laenge"])
	var breite := float(typ["breite"])
	var radstand := float(typ["radstand"])
	var spurweite := float(typ["spurweite"])
	var rad_d := float(typ["raddurchmesser"])
	var rad_b := float(typ["radbreite"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	if bauform == "":
		bauform = String(typ.get("bauform", "limousine"))

	var schmutz := float(zustand.get("schmutz", 0.3))
	var glanz := float(zustand.get("glanz", 0.4))
	# Schmutz zieht den Lack zu einem stumpfen Grau, Glanz steuert Rauheit und Metallanteil.
	var lack_sichtbar := lack.lerp(Color(0.34, 0.33, 0.30), schmutz * 0.5)
	var mat_lack := _material(lack_sichtbar, clampf(1.0 - glanz * 0.9, 0.08, 1.0), 0.25 + glanz * 0.45)
	var mat_glas := _material(GLAS.lerp(Color(0.38, 0.37, 0.33), schmutz * 0.45), 0.10, 0.0)
	var mat_reifen := _material(REIFEN, 0.96, 0.0)
	var mat_felge := _material(FELGE.lerp(Color(0.34, 0.32, 0.29), schmutz * 0.65), 0.38, 0.65)
	var mat_dunkel := _material(Color(0.11, 0.12, 0.13), 0.85, 0.0)

	# Karosserie als Loft aus dem Laengsprofil
	var karosserie := Karosserie.baue(Karosserie.profil_aus_massen(typ, bauform), laenge, mat_lack)
	karosserie.name = "Karosserie"
	wurzel.add_child(karosserie)

	# Fensterband knapp darueber
	var glas_profil := Karosserie.glasprofil(typ, bauform)
	if glas_profil.size() >= 2:
		var glas := Karosserie.baue(glas_profil, laenge, mat_glas)
		glas.name = "Fenster"
		wurzel.add_child(glas)

	# Schweller und Stossfaenger als dunkle Baender: geben der Form eine lesbare Linie
	var schweller := _box(Vector3(breite * 0.94, 0.13, radstand * 0.96), mat_dunkel)
	schweller.position = Vector3(0, bf + 0.05, 0)
	wurzel.add_child(schweller)
	for s in [-1, 1]:
		var stossfaenger := _box(Vector3(breite * 0.88, 0.22, 0.14), mat_dunkel)
		stossfaenger.position = Vector3(0, bf + 0.22, s * (laenge * 0.5 - 0.07))
		wurzel.add_child(stossfaenger)

	# Raeder aus Radstand und Spurweite, mit angedeutetem Radkasten
	for seite in [-1, 1]:
		for achse in [-1, 1]:
			var rad := Node3D.new()
			rad.position = Vector3(seite * spurweite * 0.5, rad_d * 0.5, achse * radstand * 0.5)
			var reifen := _zylinder(rad_d * 0.5, rad_b, mat_reifen)
			reifen.rotation_degrees = Vector3(0, 0, 90)
			rad.add_child(reifen)
			var felge := _zylinder(rad_d * 0.31, rad_b + 0.015, mat_felge)
			felge.rotation_degrees = Vector3(0, 0, 90)
			rad.add_child(felge)
			var nabe := _zylinder(rad_d * 0.09, rad_b + 0.025, mat_dunkel)
			nabe.rotation_degrees = Vector3(0, 0, 90)
			rad.add_child(nabe)
			rad.name = "Rad_%d_%d" % [seite, achse]
			wurzel.add_child(rad)
			# Radkasten: dunkler Bogen ueber dem Rad
			var kasten := _zylinder(rad_d * 0.56, 0.03, mat_dunkel)
			kasten.rotation_degrees = Vector3(0, 0, 90)
			kasten.position = Vector3(seite * (breite * 0.5 - 0.01), rad_d * 0.52, achse * radstand * 0.5)
			wurzel.add_child(kasten)

	# Leuchten: vorn hell, hinten rot - die Blickrichtung ist sofort erkennbar
	var licht_y := float(typ["hoehe_unterbau"]) - 0.26
	for seite in [-1, 1]:
		var vorn := _box(Vector3(0.30, 0.12, 0.06), _material(Color(0.94, 0.93, 0.82), 0.22, 0.0, Color(0.55, 0.54, 0.46)))
		vorn.position = Vector3(seite * (breite * 0.5 - 0.27), licht_y, -laenge * 0.5 + 0.04)
		wurzel.add_child(vorn)
		var hinten := _box(Vector3(0.34, 0.12, 0.06), _material(Color(0.66, 0.11, 0.11), 0.28, 0.0, Color(0.34, 0.03, 0.03)))
		hinten.position = Vector3(seite * (breite * 0.5 - 0.29), licht_y, laenge * 0.5 - 0.04)
		wurzel.add_child(hinten)

	# Kennzeichen hinten: kleiner weisser Streifen, macht Massstab und Rueckseite klar
	var schild := _box(Vector3(0.52, 0.11, 0.03), _material(Color(0.90, 0.90, 0.86), 0.5, 0.0))
	schild.position = Vector3(0, licht_y - 0.12, laenge * 0.5 - 0.02)
	wurzel.add_child(schild)

	# Schmutzschleier auf Dach und Haube macht schlechte Pflege von oben sichtbar
	if schmutz > 0.35:
		var staub_mat := _material(Color(0.46, 0.43, 0.37), 1.0, 0.0)
		staub_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		staub_mat.albedo_color.a = clampf(schmutz * 0.75, 0.0, 0.7)
		var staub := _box(Vector3(breite * 0.80, 0.010, laenge * 0.72), staub_mat)
		staub.position = Vector3(0, float(typ["hoehe"]) + 0.006, 0)
		wurzel.add_child(staub)

	# Klickkoerper: unsichtbarer Quader in Fahrzeuggroesse, damit man das Auto anklicken kann
	var koerper := StaticBody3D.new()
	koerper.name = "Klickbereich"
	koerper.collision_layer = 2
	koerper.collision_mask = 0
	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = Vector3(breite, float(typ["hoehe"]), laenge)
	form.shape = quader
	form.position = Vector3(0, float(typ["hoehe"]) * 0.5, 0)
	koerper.add_child(form)
	wurzel.add_child(koerper)

	return wurzel


static func _material(farbe: Color, rauheit: float, metall: float, leuchten: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = clampf(rauheit, 0.02, 1.0)
	m.metallic = clampf(metall, 0.0, 1.0)
	if leuchten != Color.BLACK:
		m.emission_enabled = true
		m.emission = leuchten
		m.emission_energy_multiplier = 0.9
	return m


static func _box(groesse: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	mi.mesh = b
	mi.material_override = mat
	return mi


static func _zylinder(radius: float, hoehe: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = hoehe
	c.radial_segments = 20
	c.rings = 0
	mi.mesh = c
	mi.material_override = mat
	return mi
