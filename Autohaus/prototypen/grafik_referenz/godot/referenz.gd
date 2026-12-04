extends Node3D
# AP124 Grafik-Referenz, Godot 4.7 (Vorschlag Claude). Getrennt vom Spiel; nutzt nur CC0-Assets aus hole_assets.sh
# und zwei aus dem Spiel exportierte Fahrzeuge. Kameras, Tageszeiten und Aufloesung kommen aus ../szene.json,
# damit die Unreal-Fassung dieselben Werte nutzt.
#
# Aufrufe (nach `godot --headless --path . --import`):
#   godot --path . -- --bilder <ordner> [--stufe hoch|ohne_gi]   Screenshots + Messzeilen, danach Ende
#   godot --path . -- --export-glb <datei.glb>                  ganze Szene (ohne Himmel) fuer Unreal
#   godot --path .                                              freie Ansicht, Tasten 1-4 Kamera, T Tageszeit

const TEX := "res://assets/texturen/"
var daten: Dictionary
var umgebung: WorldEnvironment
var sonne: DirectionalLight3D
var kamera: Camera3D
var innen: Node3D
var laternen: Node3D
var stufe := "hoch"
var praefix := "godot"
var _mat_cache := {}


## Erweiterungspunkt fuer abgeleitete Szenen (AP121 Fahrzeug-Referenz): vor dem Aufbau aufgerufen.
func _vorbereiten() -> void:
	pass


func _ready() -> void:
	daten = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../szene.json")))
	var args := OS.get_cmdline_user_args()
	if "--stufe" in args:
		stufe = args[args.find("--stufe") + 1]
	_vorbereiten()
	_baue_licht()
	_baue_boden()
	_baue_schauraum()
	_baue_werkstatt()
	_baue_ausstattung()
	_baue_vegetation()
	_baue_fahrzeuge()
	_baue_kameras()
	setze_zeit("tag")
	setze_kamera(daten["kameras"].keys()[0])
	if "--bilder" in args:
		_bilder.call_deferred(args[args.find("--bilder") + 1])
	elif "--export-glb" in args:
		_export.call_deferred(args[args.find("--export-glb") + 1])


# ---------------------------------------------------------------- Materialien
func tri(name_: String, mass_m: float, toenung := Color.WHITE, rau_min := 0.0, metall := 0.0) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [name_, mass_m, toenung.to_html()]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.resource_name = "Tex_" + name_
	m.albedo_texture = load(TEX + name_ + "/albedo.jpg")
	m.albedo_color = toenung
	m.normal_enabled = true
	m.normal_texture = load(TEX + name_ + "/normal.jpg")
	m.normal_scale = 1.4
	m.roughness_texture = load(TEX + name_ + "/rau.jpg")
	m.roughness = 1.0
	m.metallic = metall
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / mass_m
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_cache[key] = m
	return m


func flach(name_: String, farbe: Color, rau: float, metall := 0.0, leucht := 0.0) -> StandardMaterial3D:
	if _mat_cache.has(name_):
		return _mat_cache[name_]
	var m := StandardMaterial3D.new()
	m.resource_name = name_
	m.albedo_color = farbe
	m.roughness = rau
	m.metallic = metall
	if leucht > 0.0:
		m.emission_enabled = true
		m.emission = farbe
		m.emission_energy_multiplier = leucht
	_mat_cache[name_] = m
	return m


func glas() -> StandardMaterial3D:
	if _mat_cache.has("Glas_Fassade"):
		return _mat_cache["Glas_Fassade"]
	var m := StandardMaterial3D.new()
	m.resource_name = "Glas_Fassade"
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.10, 0.14, 0.15, 0.2)
	m.roughness = 0.03
	m.metallic = 0.0
	m.metallic_specular = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_cache["Glas_Fassade"] = m
	return m


func box(groesse: Vector3, lage: Vector3, mat: Material, eltern: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = groesse
	mi.mesh = bm
	mi.material_override = mat
	mi.position = lage
	eltern.add_child(mi)
	return mi


# ---------------------------------------------------------------- Licht und Himmel
func _baue_licht() -> void:
	umgebung = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_512
	env.sky.sky_material = PanoramaSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.0
	env.ssr_enabled = true
	env.ssr_max_steps = 96
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.05
	if stufe == "hoch":
		env.ssil_enabled = true
		env.sdfgi_enabled = true
		env.sdfgi_use_occlusion = true
		env.sdfgi_cascades = 4
		env.sdfgi_min_cell_size = 0.1
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0015
	env.volumetric_fog_length = 120.0
	umgebung.environment = env
	umgebung.camera_attributes = CameraAttributesPractical.new()
	add_child(umgebung)
	sonne = DirectionalLight3D.new()
	sonne.shadow_enabled = true
	sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sonne.directional_shadow_max_distance = 90.0
	sonne.directional_shadow_blend_splits = true
	sonne.light_angular_distance = 0.6
	add_child(sonne)


func setze_zeit(name_: String) -> void:
	var z: Dictionary = daten["zeiten"][name_]
	var env := umgebung.environment
	var sky_mat := env.sky.sky_material as PanoramaSkyMaterial
	sky_mat.panorama = load("res://assets/hdri/%s.hdr" % z["hdri"])
	sky_mat.energy_multiplier = float(z["himmel"])
	sonne.rotation_degrees = Vector3(-float(z["sonne_hoehe"]), float(z["sonne_richtung"]), 0)
	var f: Array = z["sonne_farbe"]
	sonne.light_color = Color(f[0], f[1], f[2])
	sonne.light_energy = 3.4 * float(z["sonne_lux"])
	env.tonemap_exposure = float(z["belichtung"])
	env.volumetric_fog_albedo = Color(f[0], f[1], f[2]).lerp(Color.WHITE, 0.6)
	var an := bool(z["innenlicht"])
	innen.visible = an
	laternen.visible = an
	for leuchte in get_tree().get_nodes_in_group("leuchtflaeche"):
		(leuchte as MeshInstance3D).material_override = flach("Leuchte_an", Color(1.0, 0.95, 0.85), 0.5, 0.0, 6.0) if an else flach("Leuchte_aus", Color(0.85, 0.85, 0.83), 0.4)


# ---------------------------------------------------------------- Boden
func _baue_boden() -> void:
	# Parkplatz Asphalt: x -26..26, z 8..34
	box(Vector3(52, 0.1, 26), Vector3(0, -0.05, 21), tri("asphalt", 2.5, Color(0.62, 0.62, 0.62)))
	# Gehweg und Vorplatz Pflaster: x -18..18, z 2..8 (unter dem Vordach)
	box(Vector3(36, 0.1, 6), Vector3(0, 0.07, 5), tri("pflaster", 1.0))
	# Bordstein
	box(Vector3(36, 0.16, 0.18), Vector3(0, 0.06, 8.0), tri("putz", 1.0, Color(0.85, 0.85, 0.85)))
	# Umgebung ausserhalb: Wiese als einfache Flaeche (Vegetation steht in Beeten)
	box(Vector3(140, 0.1, 140), Vector3(0, -0.12, 0), flach("Wiese", Color(0.23, 0.30, 0.14), 0.95))
	# Fahrgasse hinter dem Gebaeude zur Werkstatt
	box(Vector3(16, 0.1, 18), Vector3(19, -0.04, -2), tri("asphalt", 2.5, Color(0.62, 0.62, 0.62)))
	# Stellplatzmarkierung: zwei Reihen je 9 Plaetze, 2,6 m breit, 5 m tief
	var farbe := flach("Markierung", Color(0.86, 0.86, 0.82), 0.65)
	for reihe in [[12.0, 17.0], [24.0, 29.0]]:
		for i in 10:
			var x := -11.7 + i * 2.6
			box(Vector3(0.12, 0.012, 5.0), Vector3(x, 0.006, (reihe[0] + reihe[1]) * 0.5), farbe)
		box(Vector3(23.4, 0.012, 0.12), Vector3(0, 0.006, reihe[1] if reihe[0] < 20 else reihe[0]), farbe)


# ---------------------------------------------------------------- Schauraum
func _baue_schauraum() -> void:
	var beton := tri("putz", 3.0, Color(0.93, 0.92, 0.90))
	var alu := flach("Alu_Paneel", Color(0.86, 0.87, 0.88), 0.32, 0.85)
	var profil := flach("Profil_Anthrazit", Color(0.10, 0.11, 0.12), 0.4, 0.7)
	var boden_innen := flach("Boden_poliert", Color(0.62, 0.62, 0.61), 0.12)
	# Bodenplatte innen x -12..12, z -8..2
	box(Vector3(24, 0.3, 10), Vector3(0, 0.15, -3), boden_innen)
	# Rueckwand und Seitenwaende (Sichtbeton)
	box(Vector3(24.4, 7.0, 0.4), Vector3(0, 3.5, -8.2), beton)
	box(Vector3(0.4, 7.0, 10.4), Vector3(-12.2, 3.5, -3), beton)
	box(Vector3(0.4, 7.0, 10.4), Vector3(12.2, 3.5, -3), beton)
	# Dach mit Vordach bis z = 5.5, Attika als Aluminiumband
	box(Vector3(25.2, 0.45, 14.0), Vector3(0, 7.1, -1.5), flach("Untersicht", Color(0.80, 0.80, 0.79), 0.7))
	box(Vector3(25.4, 1.0, 0.06), Vector3(0, 7.2, 5.53), alu)
	box(Vector3(0.06, 1.0, 14.0), Vector3(-12.68, 7.2, -1.5), alu)
	box(Vector3(0.06, 1.0, 14.0), Vector3(12.68, 7.2, -1.5), alu)
	# Vordachstuetzen
	for x in [-9.0, 9.0]:
		var st := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.12
		cm.bottom_radius = 0.12
		cm.height = 6.9
		cm.radial_segments = 24
		st.mesh = cm
		st.material_override = profil
		st.position = Vector3(x, 3.45, 5.0)
		add_child(st)
	# Glasfassade z = 2 mit Pfosten alle 2 m, Riegel unten und oben, Eingang x 3..6
	box(Vector3(23.8, 6.6, 0.024), Vector3(0, 3.6, 2.0), glas())
	for i in 13:
		var x := -12.0 + i * 2.0
		box(Vector3(0.07, 6.6, 0.22), Vector3(x, 3.6, 2.0), profil)
	for y in [0.33, 6.88, 2.9]:
		box(Vector3(24.0, 0.07, 0.22), Vector3(0, y, 2.0), profil)
	# Eingangsportal: Rahmen um die Doppeltuer
	box(Vector3(0.12, 2.6, 0.26), Vector3(3.0, 1.6, 2.02), profil)
	box(Vector3(0.12, 2.6, 0.26), Vector3(5.0, 1.6, 2.02), profil)
	box(Vector3(2.12, 0.12, 0.26), Vector3(4.0, 2.9, 2.02), profil)
	# Innenausbau: Akzentwand, Empfang, Lichtbaender (Leuchtflaechen schalten mit der Tageszeit)
	box(Vector3(10.0, 4.0, 0.08), Vector3(-4.0, 2.3, -7.96), flach("Akzentwand", Color(0.13, 0.14, 0.15), 0.6))
	box(Vector3(6.0, 0.12, 0.04), Vector3(-4.0, 3.6, -7.9), flach("Markenband", Color(0.95, 0.97, 1.0), 0.3, 0.0, 4.0))
	box(Vector3(3.2, 1.05, 0.9), Vector3(7.5, 0.83, -5.5), flach("Empfang", Color(0.92, 0.92, 0.91), 0.25))
	box(Vector3(3.4, 0.05, 1.0), Vector3(7.5, 1.38, -5.5), flach("Eiche", Color(0.55, 0.38, 0.22), 0.45))
	innen = Node3D.new()
	add_child(innen)
	for i in 4:
		for j in 2:
			var lb := box(Vector3(0.18, 0.04, 7.0), Vector3(-9.0 + i * 6.0, 6.86, -3.5 + j * 0.0), flach("Leuchte_aus", Color(0.85, 0.85, 0.83), 0.4))
			lb.add_to_group("leuchtflaeche")
			lb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ol := OmniLight3D.new()
		ol.position = Vector3(-9.0 + i * 6.0, 5.8, -3.0)
		ol.light_color = Color(1.0, 0.93, 0.82)
		ol.light_energy = 2.4
		ol.omni_range = 11.0
		ol.shadow_enabled = i % 2 == 0
		innen.add_child(ol)
	# Downlights unter dem Vordach
	for i in 6:
		var sl := SpotLight3D.new()
		sl.position = Vector3(-10.0 + i * 4.0, 6.85, 4.0)
		sl.rotation_degrees = Vector3(-90, 0, 0)
		sl.light_color = Color(1.0, 0.9, 0.76)
		sl.light_energy = 4.0
		sl.spot_range = 9.0
		sl.spot_angle = 38.0
		innen.add_child(sl)


# ---------------------------------------------------------------- Werkstatt
func _baue_werkstatt() -> void:
	var blech := tri("blech", 2.0, Color(0.82, 0.84, 0.86), 0.0, 0.35)
	var tor := tri("tor", 1.2, Color(0.90, 0.91, 0.92), 0.0, 0.5)
	# Halle x 14..28, z -18..-4, Hoehe 7
	box(Vector3(14, 7, 14), Vector3(21, 3.5, -11), blech)
	box(Vector3(14.4, 0.5, 14.4), Vector3(21, 7.2, -11), flach("Dachrand", Color(0.32, 0.34, 0.36), 0.5, 0.6))
	box(Vector3(14.1, 0.6, 14.1), Vector3(21, 0.3, -11), tri("putz", 1.5, Color(0.55, 0.56, 0.57)))
	for i in 3:
		box(Vector3(3.6, 4.2, 0.1), Vector3(16.5 + i * 4.5, 2.1, -3.97), tor)


# ---------------------------------------------------------------- Ausstattung
func _baue_ausstattung() -> void:
	var alu := flach("Alu_Paneel", Color(0.86, 0.87, 0.88), 0.32, 0.85)
	# Pylon mit Leuchtfeld (ohne Markennamen)
	box(Vector3(1.4, 7.5, 0.5), Vector3(-16.0, 3.75, 9.5), alu)
	box(Vector3(1.0, 1.0, 0.52), Vector3(-16.0, 6.3, 9.5), flach("Pylon_Feld", Color(0.15, 0.45, 0.85), 0.3, 0.0, 1.5))
	# Laternen am Parkplatz
	laternen = Node3D.new()
	add_child(laternen)
	var mast := flach("Mast", Color(0.25, 0.26, 0.27), 0.45, 0.8)
	for p in [Vector3(-13, 0, 20.5), Vector3(0, 0, 20.5), Vector3(13, 0, 20.5)]:
		box(Vector3(0.16, 8.0, 0.16), p + Vector3(0, 4.0, 0), mast)
		var kopf := box(Vector3(0.9, 0.12, 0.35), p + Vector3(0, 8.0, 0), mast)
		var fl := box(Vector3(0.8, 0.02, 0.28), p + Vector3(0, 7.93, 0), flach("Leuchte_aus", Color(0.85, 0.85, 0.83), 0.4))
		fl.add_to_group("leuchtflaeche")
		kopf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var sl := SpotLight3D.new()
		sl.position = p + Vector3(0, 7.85, 0)
		sl.rotation_degrees = Vector3(-90, 0, 0)
		sl.light_color = Color(1.0, 0.86, 0.66)
		sl.light_energy = 9.0
		sl.spot_range = 14.0
		sl.spot_angle = 55.0
		sl.shadow_enabled = true
		laternen.add_child(sl)
	# Pflanzkuebel aus Beton am Eingang
	for x in [1.6, 6.4]:
		box(Vector3(0.9, 0.7, 0.9), Vector3(x, 0.47, 3.4), tri("putz", 1.0, Color(0.75, 0.75, 0.74)))
	# Beete aus Beton-Einfassung am Gehweg
	for x in [-15.0, 15.0]:
		box(Vector3(5.5, 0.3, 4.0), Vector3(x, 0.2, 5.0), flach("Erde", Color(0.16, 0.12, 0.09), 0.95))


# ---------------------------------------------------------------- Vegetation (Poly Haven, CC0)
func _modell(pfad: String, lage: Vector3, dreh := 0.0, mass := 1.0) -> Node3D:
	var ps: PackedScene = load(pfad)
	var n := ps.instantiate() as Node3D
	n.position = lage
	n.rotation_degrees.y = dreh
	n.scale = Vector3.ONE * mass
	add_child(n)
	return n


func _baue_vegetation() -> void:
	_modell("res://assets/modelle/jacaranda_tree/jacaranda_tree.gltf", Vector3(-21, 0, 6), 30.0, 0.9)
	_modell("res://assets/modelle/jacaranda_tree/jacaranda_tree.gltf", Vector3(21, 0, 12), 140.0, 0.8)
	var i := 0
	for x in [-17.0, -15.5, -14.0, -13.0]:
		for z in [3.8, 5.4, 6.4]:
			_modell("res://assets/modelle/shrub_0%d/shrub_0%d.gltf" % [2 if i % 2 == 0 else 4, 2 if i % 2 == 0 else 4], Vector3(x + (i % 3) * 0.2, 0.3, z), i * 47.0, 0.9 + (i % 3) * 0.15)
			_modell("res://assets/modelle/shrub_0%d/shrub_0%d.gltf" % [4 if i % 2 == 0 else 2, 4 if i % 2 == 0 else 2], Vector3(-x - (i % 2) * 0.2, 0.3, z + 0.1), i * 71.0, 0.9 + (i % 2) * 0.2)
			i += 1
	for x in [1.6, 6.4]:
		_modell("res://assets/modelle/potted_plant_02/potted_plant_02.gltf", Vector3(x, 0.82, 3.4), x * 30.0, 1.6)


# ---------------------------------------------------------------- Fahrzeuge (aus dem Spiel exportiert)
func _fahrzeug(pfad: String, lage: Vector3, dreh: float, lack: Color) -> Node3D:
	var n := _modell(pfad, lage, dreh)
	# Boden: tiefster Punkt der Raeder auf lage.y (der Export behaelt den Ursprung des Spielmodells)
	var tief := INF
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = (mi as MeshInstance3D).get_aabb()
		var tr: Transform3D = n.global_transform.affine_inverse() * (mi as MeshInstance3D).global_transform
		for i in 8:
			tief = minf(tief, (tr * bb.get_endpoint(i)).y)
	if tief != INF:
		n.position.y = lage.y - tief
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for s in m.mesh.get_surface_count():
			var alt := m.mesh.surface_get_material(s)
			var nm := alt.resource_name if alt else ""
			if nm == "Lack":
				var l := StandardMaterial3D.new()
				l.resource_name = "Lack"
				l.albedo_color = lack
				l.metallic = 0.55
				l.roughness = 0.32
				l.clearcoat_enabled = true
				l.clearcoat = 1.0
				l.clearcoat_roughness = 0.04
				m.set_surface_override_material(s, l)
			elif nm == "Glas":
				var g := StandardMaterial3D.new()
				g.resource_name = "Autoglas"
				g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				g.albedo_color = Color(0.03, 0.04, 0.05, 0.75)
				g.roughness = 0.02
				g.metallic_specular = 1.0
				m.set_surface_override_material(s, g)
			elif nm == "Chrom":
				m.set_surface_override_material(s, flach("Chrom_neu", Color(0.9, 0.9, 0.92), 0.08, 1.0))
	return n


func _baue_fahrzeuge() -> void:
	var coupe := "res://assets/fahrzeug/sportwagen_coupe.glb"
	var limo := "res://assets/fahrzeug/obere_mittelklasse.glb"
	_fahrzeug(coupe, Vector3(0.6, 0.0, 10.2), 200.0, Color(0.05, 0.12, 0.32))
	_fahrzeug(limo, Vector3(-3.0, 0.3, -2.5), 150.0, Color(0.62, 0.63, 0.64))
	_fahrzeug(coupe, Vector3(5.5, 0.3, -3.5), 215.0, Color(0.55, 0.05, 0.04))
	var farben := [Color(0.9, 0.9, 0.9), Color(0.02, 0.02, 0.02), Color(0.3, 0.32, 0.34), Color(0.12, 0.2, 0.12)]
	var k := 0
	for x in [-10.4, -7.8, 7.8, 13.0]:
		_fahrzeug(limo if k % 2 == 0 else coupe, Vector3(x, 0.0, 26.5), 0.0 if k % 2 == 0 else 180.0, farben[k])
		k += 1


# ---------------------------------------------------------------- Kameras, Bilder, Messung
func _kamera_lage(k: Dictionary) -> Array:
	return [Vector3(k["pos"][0], k["pos"][1], k["pos"][2]), Vector3(k["ziel"][0], k["ziel"][1], k["ziel"][2])]


func _baue_kameras() -> void:
	var gruppe := Node3D.new()
	gruppe.name = "Kameras"
	add_child(gruppe)
	for n in daten["kameras"]:
		var c := Camera3D.new()
		c.name = n
		gruppe.add_child(c)
		var k: Dictionary = daten["kameras"][n]
		var lage := _kamera_lage(k)
		c.position = lage[0]
		c.look_at(lage[1])
		c.fov = float(k["fov"])


func setze_kamera(n: String) -> void:
	kamera = get_node("Kameras/" + n) as Camera3D
	kamera.make_current()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed:
		var namen: Array = daten["kameras"].keys()
		var nr := (e as InputEventKey).keycode - KEY_1
		if nr >= 0 and nr < namen.size():
			setze_kamera(namen[nr])
		elif (e as InputEventKey).keycode == KEY_T:
			setze_zeit("abend" if sonne.light_energy > 2.5 else "tag")


func _bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var vp := get_viewport().get_viewport_rid()
	var renderer := str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	var args := OS.get_cmdline_user_args()
	var bilder_n := int(args[args.find("--frames") + 1]) if "--frames" in args else 40
	var nur := args[args.find("--nur") + 1] if "--nur" in args else ""
	for zeit in daten["zeiten"]:
		if nur != "" and not nur.contains(zeit) and nur.contains(":"):
			continue
		setze_zeit(zeit)
		for n in daten["kameras"]:
			if nur != "" and not nur.contains(n):
				continue
			setze_kamera(n)
			var t0 := Time.get_ticks_msec()
			for f in bilder_n:  # SDFGI und SSR brauchen Bilder zum Einschwingen
				await RenderingServer.frame_post_draw
			var ms := float(Time.get_ticks_msec() - t0) / bilder_n
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/%s-%s-%s-%s.png" % [ordner, praefix, stufe, zeit, n])
			print("REFERENZ-MESSUNG %s %s %s DrawCalls=%d Objekte=%d Dreiecke=%d TexturMB=%.1f VideoMB=%.1f ms_pro_Bild_SOFTWARE=%.0f Renderer=%s Treiber=%s" % [
				stufe, zeit, n,
				RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
				RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME),
				RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0,
				ms, renderer, RenderingServer.get_video_adapter_name()])
	get_tree().quit()


func _export(datei: String) -> void:
	# Fuer Unreal: ganze Szene ohne Himmel und Licht; Kameras gehen als glTF-Kameras mit.
	umgebung.queue_free()
	sonne.queue_free()
	innen.queue_free()
	for sl in laternen.find_children("*", "SpotLight3D", true, false):
		sl.queue_free()
	await get_tree().process_frame
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var e := doc.append_from_scene(self, st)
	var e2 := doc.write_to_filesystem(st, datei)
	print("REFERENZ-EXPORT ", datei, " append=", e, " write=", e2)
	get_tree().quit()
