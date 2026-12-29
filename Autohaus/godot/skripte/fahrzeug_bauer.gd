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
	# Seit 2026-11-29 (F2/F3, "schoenere Modelle"): Karosserie, Leuchten und Raeder kommen aus FahrzeugModell;
	# hier bleiben nur Schmutzschleier und Klickkoerper der Graubox.
	var wurzel := FahrzeugModell.baue(typ, lack, zustand, bauform, true)
	wurzel.name = "Fahrzeug"
	var laenge := float(typ["laenge"])
	var breite := float(typ["breite"])
	var schmutz := float(zustand.get("schmutz", 0.3))

	# Schmutzschleier auf Dach und Haube macht schlechte Pflege von oben sichtbar
	if schmutz > 0.35:
		var staub_mat := _material(Color(0.46, 0.43, 0.37), 1.0, 0.0)
		staub_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		staub_mat.albedo_color.a = clampf(schmutz * 0.75, 0.0, 0.7)
		var staub := _box(Vector3(breite * 0.80, 0.010, laenge * 0.72), staub_mat)
		staub.position = Vector3(0, float(typ["hoehe"]) + 0.006, 0)
		wurzel.add_child(staub)

	wurzel.add_child(klickkoerper(typ))
	return wurzel


## Unsichtbarer Quader in Fahrzeuggroesse, damit man das Auto anklicken kann.
static func klickkoerper(typ: Dictionary) -> StaticBody3D:
	var laenge := float(typ["laenge"])
	var breite := float(typ["breite"])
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
	return koerper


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
