class_name Karosserie
extends RefCounted
## Erzeugt ein Karosserie-Mesh aus einem Laengsprofil. Statt einer Kiste entsteht eine echte
## Silhouette: je Stuetzstelle entlang der Fahrzeuglaenge sind Hoehe und Breite angegeben, und
## zwischen den Stuetzstellen wird aufgespannt (Loft). Dadurch bestimmen die JSON-Werte die Form,
## nicht der Code - genau das soll das Grundgeruest beweisen.
##
## Eine Stuetzstelle: {z, unten, oben, breite_unten, breite_oben, kante}
##   z            Position entlang der Laenge, -0.5 = Front, +0.5 = Heck (Anteil der Laenge)
##   unten/oben   Hoehe ueber dem Boden in Metern
##   breite_*     Breite in Metern an dieser Stelle (unten am Schweller, oben an der Schulter)
##   kante        0 bis 1: wie stark die obere Kante abgeschraegt wird (1 = stark gerundet)

static func baue(stuetzstellen: Array, laenge: float, material: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)   # harte Kanten: Graubox soll kantig sein, nicht weich

	var ringe: Array[Array] = []
	for s in stuetzstellen:
		ringe.append(_ring(s, laenge))

	# Mantel: jeweils zwei benachbarte Ringe verbinden
	for i in range(ringe.size() - 1):
		var a: Array = ringe[i]
		var b: Array = ringe[i + 1]
		for k in range(a.size()):
			var k2 := (k + 1) % a.size()
			_viereck(st, a[k], a[k2], b[k2], b[k])

	# Deckel vorn und hinten
	_deckel(st, ringe[0], true)
	_deckel(st, ringe[ringe.size() - 1], false)

	st.generate_normals()
	# generate_tangents weggelassen: ohne Texturen gibt es keine UVs, Godot wuerde nur warnen
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	return mi


## Ein Ring ist der Querschnitt an einer Stuetzstelle: acht Punkte im Uhrzeigersinn,
## damit sich die obere Kante abschraegen laesst (sonst wirkt alles wie ein Karton).
static func _ring(s: Dictionary, laenge: float) -> Array:
	var z := float(s["z"]) * laenge
	var u := float(s["unten"])
	var o := float(s["oben"])
	var bu := float(s["breite_unten"]) * 0.5
	var bo := float(s["breite_oben"]) * 0.5
	var kante: float = clampf(float(s.get("kante", 0.25)), 0.0, 0.9)
	var hoehe := maxf(o - u, 0.01)
	var ek := hoehe * kante * 0.45          # wie weit die Schraege nach unten reicht
	var eb := bo * kante * 0.30             # wie weit sie nach innen reicht
	return [
		Vector3(-bu, u, z),                 # unten links
		Vector3(-bo, o - ek, z),            # Schulter links
		Vector3(-bo + eb, o, z),            # Dachkante links
		Vector3(bo - eb, o, z),             # Dachkante rechts
		Vector3(bo, o - ek, z),             # Schulter rechts
		Vector3(bu, u, z),                  # unten rechts
	]


static func _viereck(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
	st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)


static func _deckel(st: SurfaceTool, ring: Array, vorne: bool) -> void:
	var mitte := Vector3.ZERO
	for p in ring:
		mitte += p
	mitte /= ring.size()
	for k in range(ring.size()):
		var k2 := (k + 1) % ring.size()
		if vorne:
			st.add_vertex(mitte); st.add_vertex(ring[k2]); st.add_vertex(ring[k])
		else:
			st.add_vertex(mitte); st.add_vertex(ring[k]); st.add_vertex(ring[k2])


## Baut aus den Masswerten eines Fahrzeugtyps ein Standardprofil (Stufenheck, Fliessheck, Kasten).
## bauform (Kanon karosserieformen): "limousine", "schraegheck", "kombi", "suv", "kastenwagen", "coupe", "cabrio"
static func profil_aus_massen(typ: Dictionary, bauform: String) -> Array:
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var H := float(typ["hoehe"])
	var hu := float(typ["hoehe_unterbau"])      # Oberkante Motorhaube/Kofferraum
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var rs := float(typ["radstand"]) / L        # Radstand als Anteil der Laenge

	# Anteile fuer Front, A-Saeule, C-Saeule, Heck - je nach Bauform verschoben
	var a_saeule := -rs * 0.5 + 0.06
	var c_saeule := rs * 0.5 - 0.02
	var heck_oben := hu
	var dach := H
	match bauform:
		"kastenwagen":
			a_saeule = -0.5 + 0.22
			c_saeule = 0.46
			heck_oben = H - 0.05
		"kombi":
			c_saeule = 0.40
			heck_oben = H - 0.18
		"schraegheck":
			c_saeule = rs * 0.5 + 0.04
			heck_oben = hu + (H - hu) * 0.35
		"suv":
			a_saeule = -rs * 0.5 + 0.02
			c_saeule = 0.38
			heck_oben = H - 0.14
		"coupe":
			a_saeule = -rs * 0.5 + 0.12
			c_saeule = rs * 0.5 - 0.06
			dach = H
		"cabrio":
			a_saeule = -rs * 0.5 + 0.14
			c_saeule = rs * 0.5 - 0.10
			dach = hu + (H - hu) * 0.55
		_:
			pass

	var schweller := B * 0.90
	var schulter := B
	return [
		{"z": -0.500, "unten": bf + 0.10, "oben": hu - 0.16, "breite_unten": schweller * 0.74, "breite_oben": B * 0.86, "kante": 0.55},
		{"z": -0.455, "unten": bf + 0.02, "oben": hu - 0.03, "breite_unten": schweller * 0.90, "breite_oben": B * 0.97, "kante": 0.40},
		{"z": a_saeule - 0.10, "unten": bf, "oben": hu, "breite_unten": schweller, "breite_oben": schulter, "kante": 0.30},
		{"z": a_saeule, "unten": bf, "oben": hu + (dach - hu) * 0.45, "breite_unten": schweller, "breite_oben": schulter * 0.985, "kante": 0.35},
		{"z": a_saeule + 0.10, "unten": bf, "oben": dach, "breite_unten": schweller, "breite_oben": schulter * 0.93, "kante": 0.45},
		{"z": c_saeule - 0.08, "unten": bf, "oben": dach, "breite_unten": schweller, "breite_oben": schulter * 0.93, "kante": 0.45},
		{"z": c_saeule + 0.04, "unten": bf, "oben": hu + (heck_oben - hu) * 0.70 + (dach - hu) * 0.18, "breite_unten": schweller, "breite_oben": schulter * 0.96, "kante": 0.38},
		{"z": 0.455, "unten": bf + 0.02, "oben": heck_oben, "breite_unten": schweller * 0.92, "breite_oben": B * 0.98, "kante": 0.32},
		{"z": 0.500, "unten": bf + 0.10, "oben": heck_oben - 0.10, "breite_unten": schweller * 0.76, "breite_oben": B * 0.88, "kante": 0.50},
	]


## Fensterband: liegt knapp ausserhalb der Karosserie zwischen A- und C-Saeule.
static func glasprofil(typ: Dictionary, bauform: String) -> Array:
	var profil := profil_aus_massen(typ, bauform)
	var hu := float(typ["hoehe_unterbau"])
	var glas: Array = []
	for s in profil:
		var z := float(s["z"])
		if z < -0.44 or z > 0.44:
			continue
		var oben := float(s["oben"])
		if oben <= hu + 0.06:
			continue
		var unten: float = maxf(hu + 0.04, oben - (oben - hu) * 0.78)
		glas.append({
			"z": z,
			"unten": unten,
			"oben": oben - 0.035,
			"breite_unten": float(s["breite_oben"]) + 0.010,
			"breite_oben": float(s["breite_oben"]) * 0.955,
			"kante": float(s.get("kante", 0.3)),
		})
	return glas
