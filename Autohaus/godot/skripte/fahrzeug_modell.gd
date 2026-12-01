class_name FahrzeugModell
extends RefCounted
## Fahrzeugmodell aus den Massen des Fahrzeugtyps (fahrzeuge_graubox.json), schoener als die Graubox:
## geglaettete Karosserie (Profil zwischen den Stuetzstellen interpoliert, weiche Normalen), Fensterband,
## Kuehlergrill, Scheinwerfer mit Rahmen, Rueckleuchten als Band, Stossfaenger, Spiegel, Tuergriffe und -fugen,
## Kennzeichen vorn und hinten, Raeder mit Speichenfelge und Bremsscheibe.
## Front zeigt nach -Z (wie die Graubox); fahrbare Autos drehen das Modell um 180 Grad (VehicleBody3D faehrt nach +Z).
## Keine importierten Modelle: der Fahrzeugkatalog bleibt die einzige Wahrheit.

const GLAS := Color(0.10, 0.13, 0.17)
const REIFEN := Color(0.055, 0.055, 0.06)
const FELGE := Color(0.74, 0.76, 0.80)
const CHROM := Color(0.82, 0.84, 0.88)
const DUNKEL := Color(0.09, 0.10, 0.11)
const STUETZSTELLEN := 40  # 2026-12-01: mehr Querschnitte, glattere Spiegelungen


static func baue(typ: Dictionary, lack: Color, zustand: Dictionary = {}, bauform: String = "", mit_raedern: bool = true) -> Node3D:
	var wurzel := Node3D.new()
	wurzel.name = "Modell"
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var radstand := float(typ["radstand"])
	var spur := float(typ["spurweite"])
	var rad_d := float(typ["raddurchmesser"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var hu := float(typ["hoehe_unterbau"])
	if bauform == "":
		bauform = String(typ.get("bauform", "limousine"))
	var schmutz := float(zustand.get("schmutz", 0.2))
	var glanz := float(zustand.get("glanz", 0.6))
	# Lack wie in echt: farbige Grundschicht (kaum metallisch) unter Klarlack; vorher spiegelte er fast farblos.
	var mat_lack := material(lack.lerp(Color(0.34, 0.33, 0.30), schmutz * 0.5), clampf(0.48 - glanz * 0.26, 0.16, 0.9), 0.08 + glanz * 0.14)
	mat_lack.clearcoat_enabled = glanz > 0.3
	mat_lack.clearcoat = glanz
	mat_lack.clearcoat_roughness = clampf(0.35 - glanz * 0.3, 0.04, 0.5)
	var mat_glas := material(GLAS.lerp(Color(0.36, 0.35, 0.31), schmutz * 0.4), 0.03 + schmutz * 0.3, 0.55)  # spiegelt den Himmel
	var mat_dunkel := material(DUNKEL, 0.8, 0.0)
	var mat_chrom := material(CHROM, 0.18, 0.9)

	var profil := glaetten(Karosserie.profil_aus_massen(typ, bauform))
	var karosserie := loft(profil, L, mat_lack, 0.0)
	karosserie.name = "Karosserie"
	wurzel.add_child(karosserie)
	var glas_profil := glaetten(Karosserie.glasprofil(typ, bauform), 14)
	if glas_profil.size() >= 2:
		var glas := loft(glas_profil, L, mat_glas, 0.03)
		glas.name = "Fenster"
		wurzel.add_child(glas)
		# Dach in Wagenfarbe ueber dem Glas: nur das obere Band der Kabine, damit die Kabine kein schwarzer Helm ist
		var dach_profil: Array = []
		for s in glas_profil:
			var d: Dictionary = s.duplicate()
			d["unten"] = float(s["oben"]) - (float(s["oben"]) - float(s["unten"])) * 0.16
			d["breite_unten"] = float(s["breite_oben"])
			dach_profil.append(d)
		var dach := loft(dach_profil.slice(1, dach_profil.size() - 1), L, mat_lack, 0.045)
		dach.name = "Dach"
		wurzel.add_child(dach)

	# Stossfaenger vorn und hinten: in Wagenfarbe, in die Karosserie eingezogen, unten ein dunkler Streifen
	for s in [-1, 1]:
		var st := kapsel(0.12, B * 0.93, mat_lack)
		st.rotation_degrees = Vector3(0, 0, 90)
		st.position = Vector3(0, bf + 0.22, s * (L * 0.5 - 0.10))
		wurzel.add_child(st)
		var unten := box(Vector3(B * 0.78, 0.06, 0.16), mat_dunkel)
		unten.position = Vector3(0, bf + 0.08, s * (L * 0.5 - 0.06))
		wurzel.add_child(unten)
	# Schweller
	var schweller := box(Vector3(B * 0.93, 0.10, radstand * 0.80), mat_dunkel)
	schweller.position = Vector3(0, bf + 0.06, 0)
	wurzel.add_child(schweller)
	# Kuehlergrill mit Chromleisten
	var grill_y := hu - 0.30
	var grill := box(Vector3(B * 0.42, 0.20, 0.04), mat_dunkel)
	grill.position = Vector3(0, grill_y, -L * 0.5 + 0.02)
	wurzel.add_child(grill)
	for i in 3:
		var leiste := box(Vector3(B * 0.40, 0.018, 0.05), mat_chrom)
		leiste.position = Vector3(0, grill_y - 0.06 + i * 0.06, -L * 0.5 + 0.015)
		wurzel.add_child(leiste)
	# Scheinwerfer mit Rahmen, Rueckleuchten als Band
	for seite in [-1, 1]:
		var rahmen := box(Vector3(0.36, 0.16, 0.05), mat_chrom)
		rahmen.position = Vector3(seite * (B * 0.5 - 0.26), grill_y + 0.04, -L * 0.5 + 0.03)
		wurzel.add_child(rahmen)
		var licht := box(Vector3(0.30, 0.11, 0.06), material(Color(0.86, 0.88, 0.90), 0.06, 0.1, Color(0.32, 0.32, 0.30)))
		licht.position = rahmen.position + Vector3(0, 0, -0.01)
		wurzel.add_child(licht)
		var spiegel := box(Vector3(0.16, 0.10, 0.08), mat_lack)
		spiegel.position = Vector3(seite * (B * 0.5 + 0.06), hu + 0.12, -radstand * 0.5 + 0.55)
		wurzel.add_child(spiegel)
		# Tuerfugen und Griffe
		for z in [-radstand * 0.12, radstand * 0.22]:
			var fuge := box(Vector3(0.012, (hu - bf) * 0.85, 0.012), mat_dunkel)
			fuge.position = Vector3(seite * (B * 0.5 + 0.002), bf + (hu - bf) * 0.5, z)
			wurzel.add_child(fuge)
			var griff := box(Vector3(0.025, 0.035, 0.14), mat_chrom)
			griff.position = Vector3(seite * (B * 0.5 + 0.008), hu - 0.08, z + 0.20)
			wurzel.add_child(griff)
	# Rueckleuchten: zwei Leuchten mit dunklem Gehaeuse statt eines Leuchtbands, dezent leuchtend
	var glas_rot := material(Color(0.62, 0.05, 0.05), 0.12, 0.0, Color(0.22, 0.01, 0.01))
	var gehaeuse := material(Color(0.05, 0.05, 0.055), 0.4, 0.2)
	for seite in [-1, 1]:
		var hinten := box(Vector3(B * 0.25, 0.15, 0.05), gehaeuse)
		hinten.position = Vector3(seite * (B * 0.5 - B * 0.15), grill_y + 0.06, L * 0.5 - 0.015)
		wurzel.add_child(hinten)
		var leuchte := box(Vector3(B * 0.22, 0.11, 0.06), glas_rot)
		leuchte.position = hinten.position + Vector3(0, 0, 0.008)
		wurzel.add_child(leuchte)
	# Kennzeichen vorn und hinten: kleiner, mit dunklem Rahmen, nicht grell
	for s in [-1, 1]:
		var rand := box(Vector3(0.50, 0.13, 0.02), gehaeuse)
		rand.position = Vector3(0, bf + 0.34, s * (L * 0.5 + 0.004))
		wurzel.add_child(rand)
		var schild := box(Vector3(0.46, 0.10, 0.025), material(Color(0.80, 0.80, 0.76), 0.6, 0.0))
		schild.position = rand.position
		wurzel.add_child(schild)

	if mit_raedern:
		for seite in [-1, 1]:
			for achse in [-1, 1]:
				var r := rad(typ)
				r.position = Vector3(seite * (spur * 0.5 + rad_versatz(typ)), rad_d * 0.5, achse * radstand * 0.5)
				r.name = "Rad_%d_%d" % [seite, achse]
				wurzel.add_child(r)
	# Radkaesten: duenner dunkler Ring knapp auf der Karosserie, hinter dem nach aussen gesetzten Reifen
	for seite in [-1, 1]:
		for achse in [-1, 1]:
			var kasten := zylinder(rad_d * 0.57, 0.008, mat_dunkel)
			kasten.rotation_degrees = Vector3(0, 0, 90)
			kasten.position = Vector3(seite * (B * 0.5 + 0.006), rad_d * 0.52, achse * radstand * 0.5)
			wurzel.add_child(kasten)
	return wurzel


## Wie weit das sichtbare Rad ueber die Spur hinaus nach aussen sitzt, damit die Reifenflanke knapp aus der
## Karosserie schaut (das Loft hat keine Radausschnitte). Nur Optik; die Physik rechnet mit der Spurweite.
static func rad_versatz(typ: Dictionary) -> float:
	return maxf(0.0, float(typ["breite"]) * 0.5 - (float(typ["spurweite"]) * 0.5 + float(typ["radbreite"]) * 0.5) + 0.025)


## Ein Rad: Reifen, Speichenfelge mit fuenf Speichen, Nabe, Bremsscheibe. Achse entlang X.
static func rad(typ: Dictionary) -> Node3D:
	# Schichten von aussen nach innen, jede etwas breiter als die vorige, damit sie seitlich sichtbar bleibt:
	# Reifen, metallischer Felgenring, dunkler Innenkreis, fuenf Speichen, Nabe.
	var r := Node3D.new()
	var d := float(typ["raddurchmesser"])
	var b := float(typ["radbreite"])
	var felge_mat := material(FELGE, 0.3, 0.75)
	var schichten := [[d * 0.5, b, material(REIFEN, 0.95, 0.0)], [d * 0.33, b + 0.012, felge_mat],
		[d * 0.27, b + 0.02, material(Color(0.16, 0.16, 0.17), 0.6, 0.3)]]
	for sch in schichten:
		var z := zylinder(sch[0], sch[1], sch[2])
		z.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(z)
	for i in 5:
		var halter := Node3D.new()
		halter.rotation = Vector3(TAU / 5.0 * i, 0, 0)
		var sp := box(Vector3(b + 0.04, d * 0.05, d * 0.27), felge_mat)
		sp.position = Vector3(0, 0, d * 0.14)
		halter.add_child(sp)
		r.add_child(halter)
	var nabe := zylinder(d * 0.07, b + 0.06, material(CHROM, 0.2, 0.9))
	nabe.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(nabe)
	return r


## Profil zwischen den Stuetzstellen weich interpolieren (Catmull-Rom je Wert), damit die Silhouette fliesst.
static func glaetten(profil: Array, anzahl: int = STUETZSTELLEN) -> Array:
	if profil.size() < 3:
		return profil
	var aus: Array = []
	var schluessel := ["unten", "oben", "breite_unten", "breite_oben", "kante"]
	for i in anzahl:
		var t := float(i) / float(anzahl - 1) * float(profil.size() - 1)
		var k := mini(int(floor(t)), profil.size() - 2)
		var u := t - k
		var p0: Dictionary = profil[maxi(0, k - 1)]
		var p1: Dictionary = profil[k]
		var p2: Dictionary = profil[k + 1]
		var p3: Dictionary = profil[mini(profil.size() - 1, k + 2)]
		var s := {"z": lerpf(float(p1["z"]), float(p2["z"]), u)}
		for key in schluessel:
			var v := _catmull(float(p0.get(key, 0.3)), float(p1.get(key, 0.3)), float(p2.get(key, 0.3)), float(p3.get(key, 0.3)), u)
			s[key] = v
		s["oben"] = maxf(float(s["oben"]), float(s["unten"]) + 0.02)
		aus.append(s)
	return aus


static func _catmull(a: float, b: float, c: float, d: float, t: float) -> float:
	return 0.5 * ((2.0 * b) + (-a + c) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (-a + 3.0 * b - 3.0 * c + d) * t * t * t)


## Loft mit gerundetem Querschnitt (zehn Punkte) und weichen Normalen.
static func loft(profil: Array, laenge: float, mat: Material, aufblasen: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var ringe: Array = []
	for s in profil:
		ringe.append(_ring(s, laenge, aufblasen))
	for i in range(ringe.size() - 1):
		var a: Array = ringe[i]
		var b: Array = ringe[i + 1]
		for k in a.size():
			var k2 := (k + 1) % a.size()
			st.add_vertex(a[k]); st.add_vertex(a[k2]); st.add_vertex(b[k2])
			st.add_vertex(a[k]); st.add_vertex(b[k2]); st.add_vertex(b[k])
	for ende in [0, ringe.size() - 1]:
		var ring: Array = ringe[ende]
		var mitte := Vector3.ZERO
		for p in ring:
			mitte += p
		mitte /= ring.size()
		for k in ring.size():
			var k2 := (k + 1) % ring.size()
			if ende == 0:
				st.add_vertex(mitte); st.add_vertex(ring[k2]); st.add_vertex(ring[k])
			else:
				st.add_vertex(mitte); st.add_vertex(ring[k]); st.add_vertex(ring[k2])
	st.generate_normals()
	st.index()  # wie Box und Kapsel indiziert, sonst verliert das Backen (gleiches Material) die Karosserie
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


static func _ring(s: Dictionary, laenge: float, auf: float) -> Array:
	var z := float(s["z"]) * laenge
	var u := float(s["unten"]) - auf
	var o := float(s["oben"]) + auf
	var bu := float(s["breite_unten"]) * 0.5 + auf
	var bo := float(s["breite_oben"]) * 0.5 + auf
	var kante := clampf(float(s.get("kante", 0.3)), 0.05, 0.9)
	var h := maxf(o - u, 0.02)
	var punkte: Array = [Vector3(-bu, u, z)]
	# linke Flanke mit leichter Bauchung, gerundete Schulter, Dach, rechte Seite gespiegelt
	var bauch := maxf(bu, bo) + 0.015
	punkte.append(Vector3(-bauch, u + h * 0.35, z))
	for i in 7:
		var w := PI * 0.5 * float(i) / 6.0
		var rx := bo * kante * 0.55
		var ry := h * kante * 0.55
		punkte.append(Vector3(-bo + rx - rx * cos(w), o - ry + ry * sin(w), z))
	var rechts: Array = []
	for i in range(punkte.size() - 1, -1, -1):
		var p: Vector3 = punkte[i]
		rechts.append(Vector3(-p.x, p.y, p.z))
	return punkte + rechts


static func material(farbe: Color, rauheit: float, metall: float, leuchten: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	m.metallic = metall
	if leuchten != Color.BLACK:
		m.emission_enabled = true
		m.emission = leuchten
	return m


static func box(groesse: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = groesse
	mi.mesh = m
	mi.material_override = mat
	return mi


static func zylinder(radius: float, hoehe: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = hoehe
	m.radial_segments = 24
	mi.mesh = m
	mi.material_override = mat
	return mi


static func kapsel(radius: float, laenge: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = laenge
	mi.mesh = m
	mi.material_override = mat
	return mi


# ------------------------------------------------------------------ Backen (ap_fahrzeug_backen, M2)
static var _geteilte_materialien := {}


## Gleiche Materialien (Farbe, Rauheit, Metall, Leuchten, Klarlack) werden ueber alle Autos geteilt.
static func geteiltes_material(m: Material) -> Material:
	if not m is StandardMaterial3D:
		return m
	var s := m as StandardMaterial3D
	var schluessel := "%s|%.3f|%.3f|%s|%s|%.2f|%d" % [s.albedo_color.to_html(), s.roughness, s.metallic,
		s.emission_enabled, s.emission.to_html(), s.clearcoat if s.clearcoat_enabled else -1.0, s.transparency]
	if not _geteilte_materialien.has(schluessel):
		_geteilte_materialien[schluessel] = s
	return _geteilte_materialien[schluessel]


static func _relativ(knoten: Node3D, wurzel: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = knoten
	while n != null and n != wurzel:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


static func _sammle(knoten: Node, wurzel: Node3D, ziel: Array) -> void:
	for k in knoten.get_children():
		if k.name.begins_with("Rad_"):
			continue
		if k is MeshInstance3D and (k as MeshInstance3D).mesh != null:
			ziel.append(k)
		_sammle(k, wurzel, ziel)


## Fasst alle Meshes unter wurzel zu einem MeshInstance3D "Gebacken" zusammen: je Material eine Flaeche.
static func _backe_knoten(wurzel: Node3D) -> MeshInstance3D:
	var teile: Array = []
	_sammle(wurzel, wurzel, teile)
	var werkzeuge := {}
	var reihenfolge: Array = []
	for mi in teile:
		var m: MeshInstance3D = mi
		var t := _relativ(m, wurzel)
		for s in m.mesh.get_surface_count():
			var mat: Material = m.material_override
			if mat == null:
				mat = m.get_surface_override_material(s)
			if mat == null:
				mat = m.mesh.surface_get_material(s)
			mat = geteiltes_material(mat)
			if not werkzeuge.has(mat):
				werkzeuge[mat] = SurfaceTool.new()
				reihenfolge.append(mat)
			(werkzeuge[mat] as SurfaceTool).append_from(m.mesh, s, t)
	var netz := ArrayMesh.new()
	for mat in reihenfolge:
		netz = (werkzeuge[mat] as SurfaceTool).commit(netz)
		netz.surface_set_material(netz.get_surface_count() - 1, mat)
	for mi in teile:
		mi.get_parent().remove_child(mi)
		mi.free()
	var aus := MeshInstance3D.new()
	aus.name = "Gebacken"
	aus.mesh = netz
	wurzel.add_child(aus)
	return aus


## Backt ein Modell aus baue(): Aufbau in ein Mesh, jedes Rad in ein eigenes (Raeder drehen sich weiter).
static func backe(modell: Node3D) -> Node3D:
	for k in modell.get_children():
		if k.name.begins_with("Rad_"):
			_backe_knoten(k)
	_backe_knoten(modell)
	return modell


## Backt einen einzelnen Teilbaum (etwa ein Rad aus rad()).
static func backe_teil(knoten: Node3D) -> Node3D:
	_backe_knoten(knoten)
	return knoten


## Zahl der Flaechen (= Draw-Calls) eines Modells, fuer den Messmodus.
static func flaechen(knoten: Node) -> int:
	var n := 0
	if knoten is MeshInstance3D and (knoten as MeshInstance3D).mesh != null:
		n += (knoten as MeshInstance3D).mesh.get_surface_count()
	for k in knoten.get_children():
		n += flaechen(k)
	return n
