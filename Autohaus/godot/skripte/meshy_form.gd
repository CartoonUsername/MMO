class_name MeshyForm
extends RefCounted
## AP129 (Vorschlag Claude, autorisiert, V36/V37): ersetzt die Form eines Weltteils durch ein Meshy-Teil (godot/assets/meshy/).
## Das Teil wird so in die Huellkurve der alten Form eingepasst, dass die vorhandenen Lagen und Massstaebe weiter stimmen:
## Hoehe (Standard) oder Breite gleich der alten Form, Unterkante gleich, Mitte in x und z gleich. Die Textur bleibt erhalten;
## das Material nimmt die Instanzfarbe als Tonung an (Helligkeitsstreuung statt Farbwechsel).

const ORDNER := "res://assets/meshy/"


## Meshy-Mesh fuer die Datei id.glb, eingepasst in alt; null, wenn die Datei fehlt (dann bleibt die alte Form).
## nach: "hoehe", "breite" oder "kiste" (alle drei Masse) bestimmt, welches Mass der alten Form das neue Teil trifft. drehen in Grad um die Hochachse.
static func passend(id: String, alt: Mesh, nach: String = "hoehe", drehen: float = 0.0, ton: Color = Color.WHITE) -> Mesh:
	var pfad := ORDNER + id + ".glb"
	if not ResourceLoader.exists(pfad):
		return null
	var wurzel: Node = (load(pfad) as PackedScene).instantiate()
	var meshes := wurzel.find_children("*", "MeshInstance3D", true, false)  # text-ok: Klassenname
	if meshes.is_empty():
		wurzel.free()
		return null
	var mi := meshes[0] as MeshInstance3D
	var quelle := mi.mesh
	var t := Transform3D.IDENTITY
	var k: Node = mi
	while k != null and k != wurzel:
		t = (k as Node3D).transform * t
		k = k.get_parent()
	var basis := Basis(Vector3.UP, deg_to_rad(drehen)) * t.basis
	var box := AABB()
	var erste := true
	for s in quelle.get_surface_count():
		for p in (quelle.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var q := basis * p + t.origin
			if erste:
				box = AABB(q, Vector3.ZERO)
				erste = false
			else:
				box = box.expand(q)
	var a := alt.get_aabb()
	var faktor := Vector3.ONE * (a.size.x / maxf(box.size.x, 0.0001) if nach == "breite" else a.size.y / maxf(box.size.y, 0.0001))
	if nach == "kiste":  # Gebaeude: alle drei Masse treffen die Huellbox (leichte Streckung, damit Kollision und Optik passen)
		faktor = Vector3(a.size.x / maxf(box.size.x, 0.0001), a.size.y / maxf(box.size.y, 0.0001), a.size.z / maxf(box.size.z, 0.0001))
	var versatz := Vector3(a.get_center().x - box.get_center().x * faktor.x, a.position.y - box.position.y * faktor.y,
		a.get_center().z - box.get_center().z * faktor.z)
	var ziel := ArrayMesh.new()
	for s in quelle.get_surface_count():
		var arr := quelle.surface_get_arrays(s)
		var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in pos.size():
			pos[i] = (basis * pos[i] + t.origin) * faktor + versatz
		arr[Mesh.ARRAY_VERTEX] = pos
		if arr[Mesh.ARRAY_NORMAL] != null:
			var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			for i in nrm.size():
				nrm[i] = ((basis * nrm[i]) / faktor).normalized()
			arr[Mesh.ARRAY_NORMAL] = nrm
		if arr[Mesh.ARRAY_TANGENT] != null:
			var tan: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
			for i in range(0, tan.size(), 4):
				var v := (basis * Vector3(tan[i], tan[i + 1], tan[i + 2])).normalized()
				tan[i] = v.x
				tan[i + 1] = v.y
				tan[i + 2] = v.z
			arr[Mesh.ARRAY_TANGENT] = tan
		ziel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := quelle.surface_get_material(s)
		if m is BaseMaterial3D:
			var neu := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
			neu.vertex_color_use_as_albedo = true
			neu.albedo_color = ton  # Gesamttoenung des Teils (z. B. Laub etwas dunkler)
			ziel.surface_set_material(s, neu)
	wurzel.free()
	return ziel


## AP156: dieselbe Form mit ungefaehr halb so vielen Dreiecken (erste LOD-Stufe von Godot), fuer mittlere Entfernungen.
## Laesst sich eine Flaeche nicht vereinfachen, bleibt sie, wie sie ist.
static func grob(form: ArrayMesh) -> ArrayMesh:
	var quelle := ImporterMesh.new()
	for s in form.get_surface_count():
		quelle.add_surface(Mesh.PRIMITIVE_TRIANGLES, form.surface_get_arrays(s))
	quelle.generate_lods(60.0, 25.0, [])
	var ziel := ArrayMesh.new()
	for s in form.get_surface_count():
		var arr := form.surface_get_arrays(s)
		if quelle.get_surface_lod_count(s) > 0:
			arr[Mesh.ARRAY_INDEX] = quelle.get_surface_lod_indices(s, 0)
		ziel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		ziel.surface_set_material(s, form.surface_get_material(s))
	return ziel


## AP171: dieselbe Form mit Godots LOD-Stufen; zur Laufzeit gebaute Netze haben sonst keine, und ferne Wagen wuerden
## mit allen Dreiecken gezeichnet. Welche Stufe zu sehen ist, waehlt Godot nach der Groesse auf dem Bildschirm.
static func mit_lod(form: Mesh) -> ArrayMesh:
	var quelle := ImporterMesh.new()
	for s in form.get_surface_count():
		quelle.add_surface(Mesh.PRIMITIVE_TRIANGLES, form.surface_get_arrays(s), [], {}, form.surface_get_material(s))
	quelle.generate_lods(60.0, 60.0, [])
	return quelle.get_mesh()


const PUTZ_SHADER := preload("res://shader/meshy_haus.gdshader")


## AP152: Material eines Hauses so ersetzen, dass die Instanzfarbe nur den Putz faerbt (shader/meshy_haus.gdshader).
static func verputzt(form: ArrayMesh, backstein: bool = false) -> ArrayMesh:
	for s in form.get_surface_count():
		var alt := form.surface_get_material(s) as BaseMaterial3D
		if alt == null:
			continue
		var m := ShaderMaterial.new()
		m.shader = PUTZ_SHADER
		m.set_shader_parameter("tex_farbe", alt.albedo_texture)
		m.set_shader_parameter("tex_normal", alt.normal_texture)
		m.set_shader_parameter("tex_rm", alt.roughness_texture)
		m.set_shader_parameter("wand_ist_ziegel", 1.0 if backstein else 0.0)
		_haus_materialien(m)
		form.surface_set_material(s, m)
	return form


## AP157/AP158: Ziegel, Dach, Putz und Holz aus beiden Texturen-Saetzen (je Haus einer, shader/meshy_haus); fehlt
## eines, bleibt die Vorlage.
static func _haus_materialien(m: ShaderMaterial) -> void:
	var stapel := Texturen.welt_stapel(["ziegel", "dach", "putz", "holz"])
	if stapel.is_empty():
		return
	for teil in ["farbe", "normal", "rau"]:
		m.set_shader_parameter("stapel_" + teil, stapel[teil])
	for name in ["mass_a", "mass_b"]:
		var w: Array = stapel[name]
		m.set_shader_parameter(name, Vector4(w[0], w[1], w[2], w[3]))
	m.set_shader_parameter("mit_satz", 1.0)


## Instanzfarben fuer ein Meshy-Teil: nur die Helligkeit der alten Farbe bleibt als Streuung um 1 erhalten.
static func neutral(farben: Array) -> Array:
	if farben.is_empty():
		return []
	var mittel := 0.0
	for c in farben:
		mittel += (c as Color).get_luminance()
	mittel /= float(farben.size())
	var aus: Array = []
	for c in farben:
		var v := clampf(1.0 + ((c as Color).get_luminance() - mittel) * 1.2, 0.8, 1.15)
		aus.append(Color(v, v, v))
	return aus
