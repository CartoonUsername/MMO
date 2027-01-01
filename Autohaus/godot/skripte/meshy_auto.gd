class_name MeshyAuto
extends RefCounted
## AP129e (V38, Vorschlag Claude, autorisiert): Meshy-Autos fuer Verkehr und parkende Wagen der Welt; seit AP146 (V63) auch auf
## dem Hof (hof_knoten: umfaerbbarer Lack mit Rost, Dellen und Schmutz) und seit AP147 (V64) beim fahrbaren Auto
## (fahr_knoten: Raeder aus dem Netz geschnitten, sie drehen und lenken). Das Teil wird in die Masse des Bauplans eingepasst
## (Laenge, Breite, Hoehe), die Front zeigt nach -Z wie bei FahrzeugModell. Ohne Datei bleibt das gebaute Modell.

const ID_JE_TYP := {
	"kleinstwagen": ["auto_kleinwagen"], "kleinwagen": ["auto_kleinwagen"], "kompaktklasse": ["auto_kompakt"],
	"mittelklasse": ["auto_limousine", "auto_kombi"], "obere_mittelklasse": ["auto_limousine", "auto_kombi"],
	"oberklasse": ["auto_limousine"], "luxuslimousine": ["auto_limousine"], "suv_gelaendewagen": ["auto_suv"],
	"transporter": ["auto_transporter"], "grossraumvan": ["auto_transporter"], "pickup": ["auto_pickup"],
	"cabrio_roadster": ["auto_cabrio"], "sportwagen_coupe": ["auto_sportwagen"], "supersportler": ["auto_sportwagen"],
	"hypercar": ["auto_sportwagen"]}
const DREHUNG := -90.0  ## Grad um die Hochachse, damit die Front nach -Z zeigt (diese Modelle liefern die Front nach -X)
const LACK_SHADER := preload("res://shader/meshy_autolack.gdshader")
const RAD_SHADER := preload("res://shader/meshy_rad.gdshader")
const LAGEN_DATEI := "res://daten/kern/meshy_autos.json"  ## Radlage je Modell in Modelleinheiten
const SCHILD_X := 0.28  ## Preisschild wie FahrzeugModell.preisschild: Beifahrerseite
const NAH_M := 70.0  ## AP135: Meshy-Netz nur bis hierher
static var _cache: Dictionary = {}
static var _lagen: Dictionary = {}
static var _radkasten: StandardMaterial3D


## Datei fuer einen Grundtyp; w in 0..1 waehlt unter mehreren; leer, wenn es keine gibt oder die Datei fehlt.
## AP168 (V87): eine Marke kann je Segment eigene Sondermodelle haben (daten/meshy_autos.json "zuordnung").
static func id_fuer(basis: String, w: float, marke: String = "") -> String:
	var liste: Array = _daten().get("zuordnung", {}).get(marke + "/" + basis, ID_JE_TYP.get(basis, []))
	if liste.is_empty():
		return ""
	var id: String = liste[int(w * liste.size()) % liste.size()]
	return id if ResourceLoader.exists(MeshyForm.ORDNER + id + ".glb") else ""


static func _daten() -> Dictionary:
	if _lagen.is_empty():
		_lagen = JSON.parse_string(FileAccess.get_file_as_string(LAGEN_DATEI))
	return _lagen


## Welches Modell ein bestimmtes Auto traegt: aus seiner ID, damit es am Hof und in der Welt dasselbe ist.
static func wahl(fid: String) -> float:
	return float(absi(hash(fid)) % 1000) / 1000.0


## Knoten mit dem eingepassten Auto; farbe tont den Lack (0.4 zu Weiss gemischt), sicht > 0 setzt die Sichtweite. nah > 0 (AP135):
## das Meshy-Netz (mit LOD-Stufen, wirft Schatten) nur bis dort, weiter weg ein Fernmodell aus zwei Kisten (24 Dreiecke, ohne Schatten).
static func knoten(id: String, plan: Dictionary, farbe: Color, sicht: float = 0.0, nah: float = 0.0) -> Node3D:
	var b := float(plan["breite"])
	var h := float(plan["hoehe"])
	var l := float(plan["laenge"])
	var schluessel := "%s|%.2f|%.2f|%.2f|%s" % [id, b, h, l, farbe.to_html(false)]
	if not _cache.has(schluessel):
		var kiste := BoxMesh.new()
		kiste.size = Vector3(b, h, l)
		var m := MeshyForm.passend(id, kiste, "kiste", DREHUNG)
		if m != null:
			var ton := Color.WHITE.lerp(farbe, 0.4)
			for s in m.get_surface_count():
				var mat := m.surface_get_material(s)
				if mat is BaseMaterial3D:
					var neu := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					neu.albedo_color = ton
					m.surface_set_material(s, neu)
			m = MeshyForm.mit_lod(m)
		_cache[schluessel] = m
	var mesh: Mesh = _cache[schluessel]
	if mesh == null:
		return null
	var wurzel := Node3D.new()
	var mi := MeshInstance3D.new()  # text-ok: Klassenname
	mi.mesh = mesh
	mi.position = Vector3(0, h * 0.5, 0)
	if nah > 0.0:
		mi.visibility_range_end = nah
		mi.visibility_range_end_margin = 6.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		var fern := MeshInstance3D.new()  # text-ok: Klassenname
		fern.mesh = _fernform(b, h, l)
		fern.position = Vector3(0, 0, 0)
		fern.material_override = _fern_material(farbe)
		fern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fern.visibility_range_begin = nah
		fern.visibility_range_begin_margin = 6.0
		fern.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if sicht > 0.0:
			fern.visibility_range_end = sicht
		wurzel.add_child(fern)
	elif sicht > 0.0:
		mi.visibility_range_end = sicht
	wurzel.add_child(mi)
	return wurzel


static var _fern_formen: Dictionary = {}
static var _fern_materialien: Dictionary = {}


## Fernmodell: Unterbau und Kabine als zwei Kisten (Ursprung am Boden, Mitte des Autos).
static func _fernform(b: float, h: float, l: float) -> Mesh:
	var schluessel := "%.2f|%.2f|%.2f" % [b, h, l]
	if not _fern_formen.has(schluessel):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for teil in [[Vector3(b, h * 0.5, l), Vector3(0, h * 0.5 * 0.5 + 0.1, 0)], [Vector3(b * 0.9, h * 0.4, l * 0.5), Vector3(0, h * 0.6 + h * 0.2, -l * 0.04)]]:
			var kiste := BoxMesh.new()
			kiste.size = teil[0]
			var a := kiste.get_mesh_arrays()
			var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in a[Mesh.ARRAY_INDEX]:
				st.set_normal(normalen[i])
				st.add_vertex(ecken[i] + (teil[1] as Vector3))
		_fern_formen[schluessel] = st.commit()
	return _fern_formen[schluessel]


static func _fern_material(farbe: Color) -> Material:
	var schluessel := farbe.to_html(false)
	if not _fern_materialien.has(schluessel):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.4, 0.4, 0.42).lerp(farbe, 0.85)  # kraeftiger als das Netz: Fernmodell wirkt sonst blass
		m.roughness = 0.5
		m.metallic = 0.3
		_fern_materialien[schluessel] = m
	return _fern_materialien[schluessel]


## AP146: Auto fuer den Hof. zustand wie FahrzeugModell.baue (schmutz, glanz); Kratzer, Rost, Dellen und Ausbleichen
## setzt danach FahrzeugZustand.anwenden. null, wenn Modell oder Maske fehlen.
static func hof_knoten(id: String, plan: Dictionary, lack: Color, zustand: Dictionary = {}) -> Node3D:
	var mesh := _roh(id, plan)
	if mesh == null:
		return null
	var h := float(plan["hoehe"])
	var rad := float(plan["raddurchmesser"]) * 0.5
	var m := _lackmaterial(id, mesh, plan, lack, zustand)
	m.set_shader_parameter("hoehe_halb", h * 0.5)
	m.set_shader_parameter("achsen", Vector4(radstand(mesh), rad, rad * 1.2, 0.0))
	var wurzel := Node3D.new()
	wurzel.name = "Modell"
	var mi := MeshInstance3D.new()  # text-ok: Klassenname
	mi.name = "Karosserie"  # text-ok: Knotenname
	mi.mesh = mesh
	mi.material_override = m
	mi.position = Vector3(0, h * 0.5, 0)
	wurzel.add_child(mi)
	return wurzel


## In die Masse des Bauplans eingepasstes Netz mit dem Material des Modells (Mitte im Ursprung, Front -Z).
static func _roh(id: String, plan: Dictionary) -> Mesh:
	if id == "" or not ResourceLoader.exists(MeshyForm.ORDNER + id + "_maske.png"):
		return null
	var b := float(plan["breite"])
	var h := float(plan["hoehe"])
	var l := float(plan["laenge"])
	var schluessel := "roh|%s|%.2f|%.2f|%.2f" % [id, b, h, l]
	if not _cache.has(schluessel):
		var kiste := BoxMesh.new()
		kiste.size = Vector3(b, h, l)
		var form := MeshyForm.passend(id, kiste, "kiste", DREHUNG)
		_cache[schluessel] = MeshyForm.mit_lod(form) if form != null else null
	var mesh: Mesh = _cache[schluessel]
	return mesh if mesh != null and mesh.surface_get_material(0) is BaseMaterial3D else null


static func _lackmaterial(id: String, roh: Mesh, plan: Dictionary, lack: Color, zustand: Dictionary) -> ShaderMaterial:
	var quelle := roh.surface_get_material(0) as BaseMaterial3D
	var glanz := float(zustand.get("glanz", 0.6))
	var m := ShaderMaterial.new()
	m.shader = LACK_SHADER
	m.set_shader_parameter("tex_farbe", quelle.albedo_texture)
	m.set_shader_parameter("tex_maske", load(MeshyForm.ORDNER + id + "_maske.png"))
	m.set_shader_parameter("tex_normal", quelle.normal_texture)
	m.set_shader_parameter("tex_orm", quelle.roughness_texture)
	m.set_shader_parameter("farbe", lack)
	m.set_shader_parameter("hoehe", float(plan["hoehe"]))
	m.set_shader_parameter("rauheit", clampf(0.46 - glanz * 0.24, 0.16, 0.9))
	m.set_shader_parameter("metall", 0.10 + glanz * 0.12)
	m.set_shader_parameter("klarlack", clampf(glanz, 0.0, 1.0))
	m.set_shader_parameter("klarlack_rauheit", clampf(0.30 - glanz * 0.27, 0.03, 0.5))
	m.set_shader_parameter("flakes", 0.55 if lack.s < 0.2 else 0.25)
	m.set_shader_parameter("schmutz", float(zustand.get("schmutz", 0.2)))
	m.set_shader_parameter("masse", Vector4(float(plan["laenge"]), float(plan["breite"]), float(plan["hoehe_unterbau"]), float(plan.get("bodenfreiheit", 0.14))))
	return m


## AP147: Auto zum Fahren. Liefert {} ohne Modell, sonst "modell" (Karosserie und Fernform, Ursprung am Boden, Front -Z),
## "raeder" {Vector2i(seite, achse): MeshInstance3D um die Nabe, Versatz schon gesetzt}, "netz" (Karosserie ohne Raeder)
## und "schild" (Lage des Preisschilds im Modell). seite/achse wie in FahrbaresAuto: +X, +Z vorn.
static func fahr_knoten(id: String, plan: Dictionary, lack: Color, zustand: Dictionary = {}, abgefahren: float = 0.0) -> Dictionary:
	var roh := _roh(id, plan)
	if roh == null:
		return {}
	var b := float(plan["breite"])
	var h := float(plan["hoehe"])
	var l := float(plan["laenge"])
	var achsabstand := float(plan["radstand"])
	var rad := float(plan["raddurchmesser"]) * 0.5
	var schluessel := "fahr|%s|%.2f|%.2f|%.2f|%.2f|%.2f" % [id, b, h, l, achsabstand, rad]
	if not _cache.has(schluessel):
		_cache[schluessel] = _zerlege(id, roh, b, h, l, achsabstand, rad)
	var teile: Dictionary = _cache[schluessel]
	if teile.is_empty():
		return {}
	var m := _lackmaterial(id, roh, plan, lack, zustand)
	m.set_shader_parameter("hoehe_halb", 0.0)
	m.set_shader_parameter("achsen", Vector4(achsabstand, rad, rad * 1.2, 0.0))
	var wurzel := Node3D.new()
	wurzel.name = "Modell"
	var mi := MeshInstance3D.new()  # text-ok: Klassenname
	mi.name = "Karosserie"  # text-ok: Knotenname
	mi.mesh = teile["karosserie"]
	mi.material_override = m
	_nur_nah(mi)
	wurzel.add_child(mi)
	var kasten := MeshInstance3D.new()  # text-ok: Klassenname
	kasten.name = "Radkasten"  # text-ok: Knotenname
	kasten.mesh = teile["radkasten"]
	kasten.material_override = _radkasten_material()
	_nur_nah(kasten)
	wurzel.add_child(kasten)
	var fern := MeshInstance3D.new()  # text-ok: Klassenname
	fern.name = "Fern"  # text-ok: Knotenname
	fern.mesh = _fernform(b, h, l)
	fern.material_override = _fern_material(lack)
	fern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fern.visibility_range_begin = NAH_M
	fern.visibility_range_begin_margin = 4.0
	fern.visibility_range_end = 600.0
	wurzel.add_child(fern)
	var quelle := roh.surface_get_material(0) as BaseMaterial3D
	var gummi := ShaderMaterial.new()
	gummi.shader = RAD_SHADER
	gummi.set_shader_parameter("tex_farbe", quelle.albedo_texture)
	gummi.set_shader_parameter("tex_normal", quelle.normal_texture)
	gummi.set_shader_parameter("tex_orm", quelle.roughness_texture)
	gummi.set_shader_parameter("abgefahren", abgefahren)
	gummi.set_shader_parameter("radius", rad)
	var raeder := {}
	for ecke: Vector2i in teile["raeder"]:
		var r := MeshInstance3D.new()  # text-ok: Klassenname
		r.name = "Reifen"  # text-ok: Knotenname
		r.mesh = teile["raeder"][ecke]["mesh"]
		r.material_override = gummi
		r.position = Vector3(float(teile["raeder"][ecke]["x"]), 0, 0)
		_nur_nah(r)
		raeder[ecke] = r
	return {"modell": wurzel, "raeder": raeder, "netz": teile["karosserie"], "schild": teile["schild"]}


static func _nur_nah(mi: MeshInstance3D) -> void:
	mi.visibility_range_end = NAH_M
	mi.visibility_range_end_margin = 4.0


## Schneidet die vier Raeder aus dem eingepassten Netz (Zylinder um die Radlage aus daten/meshy_autos.json) und zieht die
## Karosserie stueckweise so, dass die Radlaeufe auf Radstand und Radradius des Fahrzeugs liegen. Die Raeder sind rund mit
## dem Durchmesser des Bauplans; sie duerfen nur entlang der Achse versetzt sein, sonst eiern sie beim Rollen.
static func _zerlege(id: String, roh: Mesh, b: float, h: float, l: float, achsabstand: float, rad: float) -> Dictionary:
	var lage: Dictionary = _daten()["modelle"].get(id, {}).get("rad", {})
	if lage.is_empty():
		return {}
	var szene: Node = (load(MeshyForm.ORDNER + id + ".glb") as PackedScene).instantiate()
	var urform := (szene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.get_aabb()  # text-ok: Klassenname
	szene.free()
	var c := urform.get_center()
	var s := urform.size
	var z_innen := float(lage["z"][0])
	var z_aussen := float(lage["z"][1])
	var r_modell := float(lage["radius"])
	var nabe_hoch := (float(lage["y"]) - urform.position.y) * h / s.y  # Nabenhoehe ueber dem Boden im eingepassten Netz
	var felder := roh.surface_get_arrays(0)
	var ecken: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var folge: PackedInt32Array = felder[Mesh.ARRAY_INDEX]
	var zu := PackedInt32Array()
	zu.resize(ecken.size())
	zu.fill(-1)
	var naben := [["vorn", 1, 1], ["vorn", -1, 1], ["hinten", 1, -1], ["hinten", -1, -1]]  # Lage, seite, achse
	for i in ecken.size():
		var p := ecken[i]
		var urlage := Vector3(p.z * s.x / l + c.x, p.y * s.y / h + c.y, -p.x * s.z / b + c.z)
		for k in 4:
			var seite: int = naben[k][1]
			if Vector2(urlage.x - float(lage[naben[k][0]]), urlage.y - float(lage["y"])).length() <= r_modell * 1.04 \
					and urlage.z * seite >= z_innen - 0.006 and urlage.z * seite <= z_aussen + 0.006:
				zu[i] = k
				break
	var stapel := [[], [], [], [], []]  # je Rad die Ecken der Dreiecke, zuletzt der Rumpf (Array wird per Verweis gefuellt)
	for t in range(0, folge.size(), 3):
		var k := zu[folge[t]]
		if k < 0 or zu[folge[t + 1]] != k or zu[folge[t + 2]] != k:
			k = 4
		(stapel[k] as Array).append_array([folge[t], folge[t + 1], folge[t + 2]])
	var raeder := {}
	for k in 4:
		if (stapel[k] as Array).is_empty():
			return {}
		var seite: int = naben[k][1]
		# Mitte und Groesse aus dem geschnittenen Netz selbst, damit jedes Rad genau rund um seine Nabe laeuft
		var kiste := AABB(ecken[stapel[k][0]], Vector3.ZERO)
		for i: int in stapel[k]:
			kiste = kiste.expand(ecken[i])
		var nabe := kiste.get_center()
		var streck := Vector3(1.0, 2.0 * rad / kiste.size.y, 2.0 * rad / kiste.size.z)
		raeder[Vector2i(seite, int(naben[k][2]))] = {"mesh": _radnetz(felder, PackedInt32Array(stapel[k]), nabe, streck), "x": -nabe.x}
	# Karosserie: Boden auf y = 0, Naben auf Radradius, Radlaeufe auf den Radstand
	var z_vorn := (float(lage["vorn"]) - c.x) * l / s.x
	var z_hinten := (float(lage["hinten"]) - c.x) * l / s.x
	var neu := ecken.duplicate()
	for i in neu.size():
		var p := neu[i]
		p.y = _stueck(p.y + h * 0.5, [0.0, nabe_hoch, h], [0.0, rad, h])
		p.z = _stueck(p.z, [-l * 0.5, z_vorn, z_hinten, l * 0.5], [-l * 0.5, -achsabstand * 0.5, achsabstand * 0.5, l * 0.5])
		neu[i] = p
	var rest := felder.duplicate()
	rest[Mesh.ARRAY_VERTEX] = neu
	rest[Mesh.ARRAY_INDEX] = PackedInt32Array(stapel[4])
	var karosserie := ArrayMesh.new()
	karosserie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rest)
	karosserie = MeshyForm.mit_lod(karosserie)
	return {"karosserie": karosserie, "raeder": raeder, "schild": _schildlage(karosserie, l),
		"radkasten": _radkaesten(z_innen * b / s.z, achsabstand, rad)}


## Dunkle Halbscheibe hinter jedem Rad: manche Netze sind dort offen, bei eingeschlagenen Raedern saehe man hindurch.
static func _radkaesten(x: float, achsabstand: float, rad: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := rad * 1.18
	for seite in [-1, 1]:
		for achse in [-1, 1]:
			var mitte := Vector3(seite * x, rad, achse * achsabstand * 0.5)
			var rand: Array = []
			for i in 13:
				var w := lerpf(-0.45, PI + 0.45, i / 12.0)
				rand.append(mitte + Vector3(0.0, sin(w) * r, cos(w) * r))
			for i in 12:
				for p: Vector3 in [mitte, rand[i], rand[i + 1]]:
					st.set_normal(Vector3(seite, 0, 0))
					st.add_vertex(p)
	return st.commit()


static func _radkasten_material() -> StandardMaterial3D:
	if _radkasten == null:
		_radkasten = StandardMaterial3D.new()
		_radkasten.albedo_color = Color(0.045, 0.045, 0.05)
		_radkasten.roughness = 1.0
		_radkasten.metallic_specular = 0.05
		_radkasten.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _radkasten


## Lineare Abbildung in Stuecken: von[i] wird zu nach[i].
static func _stueck(w: float, von: Array, nach: Array) -> float:
	var i := 0
	while i < von.size() - 2 and w > float(von[i + 1]):
		i += 1
	return remap(w, float(von[i]), float(von[i + 1]), float(nach[i]), float(nach[i + 1]))


## Ein Rad als eigenes Netz: Nabe im Ursprung, um 180 Grad gedreht (das fahrbare Auto faehrt nach +Z), rund gestreckt.
static func _radnetz(felder: Array, folge: PackedInt32Array, nabe: Vector3, streck: Vector3) -> ArrayMesh:
	var pos: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = felder[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = felder[Mesh.ARRAY_TEX_UV]
	var tan: PackedFloat32Array = felder[Mesh.ARRAY_TANGENT] if felder[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
	var dreh := Vector3(-1, 1, -1)
	var p2 := PackedVector3Array()
	var n2 := PackedVector3Array()
	var uv2 := PackedVector2Array()
	var t2 := PackedFloat32Array()
	var neu_folge := PackedInt32Array()
	var nummer := {}
	for i in folge:
		if not nummer.has(i):
			nummer[i] = p2.size()
			p2.append((pos[i] - nabe) * streck * dreh)
			n2.append((nrm[i] / streck).normalized() * dreh)
			uv2.append(uv[i])
			if not tan.is_empty():
				t2.append_array(PackedFloat32Array([-tan[i * 4], tan[i * 4 + 1], -tan[i * 4 + 2], tan[i * 4 + 3]]))
		neu_folge.append(nummer[i])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p2
	a[Mesh.ARRAY_NORMAL] = n2
	a[Mesh.ARRAY_TEX_UV] = uv2
	if not t2.is_empty():
		a[Mesh.ARRAY_TANGENT] = t2
	a[Mesh.ARRAY_INDEX] = neu_folge
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return MeshyForm.mit_lod(mesh)


## Hoehe der Oberflaeche ueber dem Punkt (x, z), -1 ohne Treffer. Fuer Zettel und Laub auf der Karosserie.
static func oberkante(mesh: Mesh, x: float, z: float) -> float:
	var felder := mesh.surface_get_arrays(0)
	return _treffer(felder[Mesh.ARRAY_VERTEX], felder[Mesh.ARRAY_INDEX], x, z)


static func _treffer(ecken: PackedVector3Array, folge: PackedInt32Array, x: float, z: float) -> float:
	var hoch := -1.0
	var von := Vector3(x, 10.0, z)
	for t in range(0, folge.size(), 3):
		var treffer: Variant = Geometry3D.ray_intersects_triangle(von, Vector3.DOWN, ecken[folge[t]], ecken[folge[t + 1]], ecken[folge[t + 2]])
		if treffer != null:
			hoch = maxf(hoch, (treffer as Vector3).y)
	return hoch


## Lage des Preisschilds auf der Windschutzscheibe: im Laengsprofil von vorn die erste Stelle auf 80 Prozent der Hoehe.
static func _schildlage(mesh: Mesh, l: float) -> Transform3D:
	var felder := mesh.surface_get_arrays(0)
	var ecken: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var folge: PackedInt32Array = felder[Mesh.ARRAY_INDEX]
	var streifen := PackedInt32Array()  # AP171: nur Dreiecke an der Schildlinie, sonst stockt es bei 24.000 Dreiecken
	for t in range(0, folge.size(), 3):
		var xa := ecken[folge[t]].x
		var xb := ecken[folge[t + 1]].x
		var xc := ecken[folge[t + 2]].x
		if minf(xa, minf(xb, xc)) <= SCHILD_X + 0.001 and maxf(xa, maxf(xb, xc)) >= SCHILD_X - 0.001:
			streifen.append_array([folge[t], folge[t + 1], folge[t + 2]])
	var profil: Array = []
	var top := 0.0
	for i in int(l / 0.05) + 1:
		var z := -l * 0.5 + i * 0.05
		var y := _treffer(ecken, streifen, SCHILD_X, z)
		profil.append(Vector2(z, y))
		top = maxf(top, y)
	for i in range(2, profil.size() - 2):
		if (profil[i] as Vector2).y >= top * 0.8:
			var steig: float = maxf((profil[i + 2] as Vector2).y - (profil[i - 2] as Vector2).y, 0.02)
			var basis := Basis(Vector3.RIGHT, atan2(0.2, steig))
			return Transform3D(basis, Vector3(SCHILD_X, (profil[i] as Vector2).y, (profil[i] as Vector2).x) + basis * Vector3(0, 0, -0.03))
	return Transform3D(Basis.IDENTITY, Vector3(SCHILD_X, top, 0.0))


## Abstand der Achsen im eingepassten Netz: Mittel der Aufstandspunkte vorn und hinten.
static func radstand(mesh: Mesh) -> float:
	var unten := mesh.get_aabb().position.y + 0.03
	var summe := 0.0
	var anzahl := 0
	for p in (mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		if p.y < unten:
			summe += absf(p.z)
			anzahl += 1
	return 2.0 * summe / anzahl if anzahl > 0 else mesh.get_aabb().size.z * 0.6
