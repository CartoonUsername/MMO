extends "res://referenz.gd"
# AP121 Fahrzeug-Referenzszene (Vorschlag Claude): Premium-Limousine L1 in derselben Umgebung wie die
# Autohaus-Referenz. Acht Ansichten je Tageszeit; mit --alt steht stattdessen die bisherige Spiel-Limousine
# (obere_mittelklasse, exportiert aus FahrzeugModell.baue) an derselben Stelle.
#
#   godot --path . res://fahrzeug_referenz.tscn -- --bilder <ordner> [--alt] [--lack tiefblau] [--frames 12]

const PREMIUM := "res://assets/premium/limousine_l1.glb"
const ALT := "res://assets/fahrzeug/obere_mittelklasse.glb"
const DATEN := "res://assets/premium/fahrzeug_szene.json"
const LAGE := Vector3(0.0, 0.0, 12.6)
const DREHUNG := 200.0  # Front (-Z) zeigt schraeg zur Kamera, Schauraum im Hintergrund
var fz_daten: Dictionary
var alt := false
var lack_name := "tiefblau"
var auto: Node3D
var bremse := true


func _vorbereiten() -> void:
	fz_daten = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
	var args := OS.get_cmdline_user_args()
	alt = "--alt" in args
	if "--lack" in args:
		lack_name = args[args.find("--lack") + 1]
	praefix = "alt" if alt else "l1-" + lack_name
	daten["kameras"] = fz_daten["kameras"]


func _kamera_lage(k: Dictionary) -> Array:
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(DREHUNG)), LAGE)
	return [t * Vector3(k["pos"][0], k["pos"][1], k["pos"][2]), t * Vector3(k["ziel"][0], k["ziel"][1], k["ziel"][2])]


func _baue_fahrzeuge() -> void:
	if alt:
		auto = _fahrzeug(ALT, LAGE, DREHUNG, Color(0.05, 0.12, 0.32))
		return
	auto = _modell(PREMIUM, LAGE, DREHUNG)
	_materialien(auto)
	# Kollision: einfache Huelle aus zwei Quadern (Unterbau, Kabine) wie im Spiel ueblich
	var koerper := StaticBody3D.new()
	koerper.name = "Kollision"
	for q in [[Vector3(1.90, 0.80, 5.0), Vector3(0, 0.58, 0)], [Vector3(1.55, 0.48, 2.6), Vector3(0, 1.22, 0.3)]]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = q[0]
		cs.shape = bs
		cs.position = q[1]
		koerper.add_child(cs)
	auto.add_child(koerper)


func setze_zeit(name_: String) -> void:
	super.setze_zeit(name_)
	# Sonne fuer die Fahrzeugbilder von vorn rechts auf das Auto (Hoehe bleibt aus szene.json)
	sonne.rotation_degrees.y = DREHUNG + float(fz_daten.get("sonne_versatz", 140.0))
	if auto and not alt:
		_lichter(name_ == "abend")


# ---------------------------------------------------------------- Materialien nach Namen (PBR)
var _mats := {}


func _mat(name_: String) -> Material:
	if _mats.has(name_):
		return _mats[name_]
	var m := StandardMaterial3D.new()
	m.resource_name = name_
	var lacke: Dictionary = fz_daten["lacke"]
	match name_:
		"Lack", "Lack_Spiegel":
			var l: Dictionary = lacke[lack_name]
			m.albedo_color = Color(l["farbe"][0], l["farbe"][1], l["farbe"][2])
			m.metallic = float(l["metall"])
			m.roughness = float(l["rauheit"])
			m.clearcoat_enabled = true
			m.clearcoat = 1.0
			m.clearcoat_roughness = float(l["klarlack_rauheit"])
			# Metallic-Flakes: feine Rausch-Normalkarte, triplanar (das Netz hat keine UVs)
			var nt := NoiseTexture2D.new()
			nt.width = 512
			nt.height = 512
			nt.seamless = true
			nt.as_normal_map = true
			nt.bump_strength = 2.0  # feine Flakes statt Orangenhaut
			var fn := FastNoiseLite.new()
			fn.frequency = 0.9
			nt.noise = fn
			m.normal_enabled = true
			m.normal_texture = nt
			m.normal_scale = float(l["flakes"])
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * 6.0
		"Glas_Scheibe":
			_glas(m, Color(0.02, 0.025, 0.03, 0.62))
		"Glas_Scheinwerfer":
			_glas(m, Color(0.9, 0.92, 0.95, 0.10))
		"Glas_Rueckleuchte":
			_glas(m, Color(0.45, 0.02, 0.02, 0.55))
		"Gummi":
			m.albedo_color = Color(0.03, 0.03, 0.032)
			m.roughness = 0.88
		"Felge":
			m.albedo_color = Color(0.72, 0.73, 0.75)
			m.metallic = 1.0
			m.roughness = 0.24
		"Chrom_Muttern", "Chrom_Griffe", "Chrom_Endrohre", "Zierleiste_Chrom":
			m.albedo_color = Color(0.92, 0.92, 0.94)
			m.metallic = 1.0
			m.roughness = 0.06
		"Reflektor", "Spiegelglas":
			m.albedo_color = Color(0.85, 0.86, 0.88)
			m.metallic = 1.0
			m.roughness = 0.04 if name_ == "Spiegelglas" else 0.12
		"Bremsscheibe":
			m.albedo_color = Color(0.42, 0.42, 0.43)
			m.metallic = 0.9
			m.roughness = 0.42
		"Bremssattel":
			m.albedo_color = Color(0.62, 0.04, 0.03)
			m.roughness = 0.3
			m.clearcoat_enabled = true
		"Grill_Rahmen":
			m.albedo_color = Color(0.25, 0.25, 0.27)
			m.metallic = 0.95
			m.roughness = 0.15
		"Grill_Gitter", "Schwarz_Glanz", "Schwarz_Glanz_Spiegelfuss":
			m.albedo_color = Color(0.012, 0.012, 0.014)
			m.roughness = 0.1
			m.clearcoat_enabled = true
		"Kunststoff_Schwarz":
			m.albedo_color = Color(0.03, 0.03, 0.032)
			m.roughness = 0.6
		"Radhaus":
			m.albedo_color = Color(0.02, 0.02, 0.02)
			m.roughness = 0.95
		"Kennzeichen":
			m.albedo_color = Color(0.92, 0.92, 0.88)
			m.roughness = 0.4
		"Innen_Leder":
			m.albedo_color = Color(0.30, 0.17, 0.09)
			m.roughness = 0.55
		"Innen_Dunkel", "Innen_Lenkrad":
			m.albedo_color = Color(0.045, 0.045, 0.05)
			m.roughness = 0.6
		"Innen_Verkleidung":
			m.albedo_color = Color(0.09, 0.085, 0.08)
			m.roughness = 0.75
		"Innen_Alu":
			m.albedo_color = Color(0.8, 0.8, 0.82)
			m.metallic = 1.0
			m.roughness = 0.3
		"Innen_Display":
			m.albedo_color = Color(0.02, 0.03, 0.05)
			m.roughness = 0.05
			m.emission_enabled = true
			m.emission = Color(0.10, 0.28, 0.55)
			m.emission_energy_multiplier = 1.2
		"Licht_Tagfahr", "Licht_Projektor", "Licht_Rueck", "Licht_Brems", "Licht_Blinker", "Licht_Blinker_Spiegel", "Licht_Rueckfahr":
			var f: Dictionary = fz_daten["lichter"][name_.replace("_Spiegel", "")]
			m.albedo_color = Color(f["farbe"][0], f["farbe"][1], f["farbe"][2])
			m.roughness = 0.3
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = 0.0
		_:
			push_warning("Fahrzeug-Material ohne Zuordnung: " + name_)
			m.albedo_color = Color(0.5, 0.5, 0.5)
	_mats[name_] = m
	return m


func _glas(m: StandardMaterial3D, f: Color) -> void:
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = f
	m.roughness = 0.02
	m.metallic_specular = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED


func _materialien(n: Node3D) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var nm := m.mesh.surface_get_material(0).resource_name if m.mesh.surface_get_material(0) else ""
		var lod := -1
		if nm.contains("_LOD"):
			lod = int(nm.get_slice("_LOD", 1))
			nm = nm.get_slice("_LOD", 0)
		m.material_override = _mat(nm)
		# Sichtweiten: LOD0 bis 25 m, LOD1 bis 70 m, LOD2 darueber (nur Karosserie-Lack hat Stufen)
		if lod == 1:
			m.visibility_range_begin = 25.0
			m.visibility_range_end = 70.0
		elif lod == 2:
			m.visibility_range_begin = 70.0
		elif nm == "Lack" and lod == -1:
			m.visibility_range_end = 25.0


func _lichter(abend: bool) -> void:
	var stufen: Dictionary = fz_daten["lichter"]
	for name_ in stufen:
		var e: float = float(stufen[name_]["abend" if abend else "tag"])
		if name_ == "Licht_Brems" and not bremse:
			e = 0.0
		(_mat(name_) as StandardMaterial3D).emission_energy_multiplier = e
		if _mats.has(name_ + "_Spiegel"):
			(_mats[name_ + "_Spiegel"] as StandardMaterial3D).emission_energy_multiplier = e
	if abend and not auto.has_node("Scheinwerfer_L"):
		for s in [-1, 1]:
			var sl := SpotLight3D.new()
			sl.name = "Scheinwerfer_L" if s < 0 else "Scheinwerfer_R"
			sl.position = Vector3(s * 0.65, 0.66, -2.45)
			sl.rotation_degrees = Vector3(-4, 0, 0)
			sl.light_color = Color(0.95, 0.97, 1.0)
			sl.light_energy = 6.0
			sl.spot_range = 30.0
			sl.spot_angle = 22.0
			sl.shadow_enabled = true
			auto.add_child(sl)
