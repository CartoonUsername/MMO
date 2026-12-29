class_name MeshyAuto
extends RefCounted
## AP129e (V38, Vorschlag Claude, autorisiert): Meshy-Autos fuer Verkehr und parkende Wagen der Welt; seit AP146 (V63) auch auf
## dem Hof (hof_knoten: umfaerbbarer Lack mit Rost, Dellen und Schmutz). Das Teil wird in die Masse des Bauplans eingepasst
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
const NAH_M := 70.0  ## AP135: Meshy-Netz nur bis hierher
static var _cache: Dictionary = {}


## Datei fuer einen Grundtyp; w in 0..1 waehlt unter mehreren; leer, wenn es keine gibt oder die Datei fehlt.
static func id_fuer(basis: String, w: float) -> String:
	var liste: Array = ID_JE_TYP.get(basis, [])
	if liste.is_empty():
		return ""
	var id: String = liste[int(w * liste.size()) % liste.size()]
	return id if ResourceLoader.exists(MeshyForm.ORDNER + id + ".glb") else ""


## Knoten mit dem eingepassten Auto; farbe tont den Lack (0.4 zu Weiss gemischt), sicht > 0 setzt die Sichtweite. nah > 0 (AP135):
## das Meshy-Netz (~3.500 Dreiecke, wirft Schatten) nur bis dort, weiter weg ein Fernmodell aus zwei Kisten (24 Dreiecke, ohne Schatten).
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
	var pfad := MeshyForm.ORDNER + id + "_maske.png"
	if id == "" or not ResourceLoader.exists(pfad):
		return null
	var b := float(plan["breite"])
	var h := float(plan["hoehe"])
	var l := float(plan["laenge"])
	var schluessel := "roh|%s|%.2f|%.2f|%.2f" % [id, b, h, l]
	if not _cache.has(schluessel):
		var kiste := BoxMesh.new()
		kiste.size = Vector3(b, h, l)
		_cache[schluessel] = MeshyForm.passend(id, kiste, "kiste", DREHUNG)
	var mesh: Mesh = _cache[schluessel]
	if mesh == null:
		return null
	var quelle := mesh.surface_get_material(0) as BaseMaterial3D
	if quelle == null:
		return null
	var glanz := float(zustand.get("glanz", 0.6))
	var m := ShaderMaterial.new()
	m.shader = LACK_SHADER
	m.set_shader_parameter("tex_farbe", quelle.albedo_texture)
	m.set_shader_parameter("tex_maske", load(pfad))
	m.set_shader_parameter("tex_normal", quelle.normal_texture)
	m.set_shader_parameter("tex_orm", quelle.roughness_texture)
	m.set_shader_parameter("farbe", lack)
	m.set_shader_parameter("rauheit", clampf(0.46 - glanz * 0.24, 0.16, 0.9))
	m.set_shader_parameter("metall", 0.10 + glanz * 0.12)
	m.set_shader_parameter("klarlack", clampf(glanz, 0.0, 1.0))
	m.set_shader_parameter("klarlack_rauheit", clampf(0.30 - glanz * 0.27, 0.03, 0.5))
	m.set_shader_parameter("flakes", 0.55 if lack.s < 0.2 else 0.25)
	m.set_shader_parameter("schmutz", float(zustand.get("schmutz", 0.2)))
	m.set_shader_parameter("hoehe_halb", h * 0.5)
	var rad := float(plan["raddurchmesser"]) * 0.5
	m.set_shader_parameter("masse", Vector4(l, b, float(plan["hoehe_unterbau"]), float(plan.get("bodenfreiheit", 0.14))))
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
