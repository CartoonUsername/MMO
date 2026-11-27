extends Node3D
## Hauptszene des Grafik-Grundgeruests: Umgebung, Licht, Hof, Kamera, Messleiste und Anzeige.
## Zweck dieser Stufe: beweisen, dass Masse, Daten und Darstellung zusammenpassen - nicht, dass es huebsch ist.
## Steuerung: Maus ziehen = drehen, Rad = Abstand, WASD = verschieben, 1 bis 5 = feste Blicke,
## M = Messleiste, R = Raster, Z = Zustandsfarben, Leertaste = langsame Drehung.

const BLICKE := {
	KEY_1: {"name": "Uebersicht", "ziel": Vector3(23, 0, 15), "abstand": 46.0, "hoehe": 38.0, "drehung": 35.0},
	KEY_2: {"name": "Ausstellung", "ziel": Vector3(14, 0, 5), "abstand": 22.0, "hoehe": 16.0, "drehung": 12.0},
	KEY_3: {"name": "Einzelfahrzeug", "ziel": Vector3(4.4, 0.8, 5.5), "abstand": 8.5, "hoehe": 11.0, "drehung": 42.0},
	KEY_4: {"name": "Werkstatt", "ziel": Vector3(25, 1, 28), "abstand": 20.0, "hoehe": 14.0, "drehung": 200.0},
	KEY_5: {"name": "Vogelperspektive", "ziel": Vector3(23, 0, 17), "abstand": 56.0, "hoehe": 72.0, "drehung": 0.0},
}

var kamera: Camera3D
var hof: HofBauer
var ziel := Vector3(23, 0, 15)
var abstand := 46.0
var hoehe_grad := 38.0
var drehung_grad := 35.0
var dreht_sich := false
var zeigt_messleiste := true
var zeigt_raster := false
var zeigt_zustand := false
var anzeige: Label
var hinweis: Label
var messleiste: Node3D
var raster: Node3D


func _ready() -> void:
	_umgebung()
	hof = HofBauer.new()
	hof.name = "Hof"
	add_child(hof)
	hof.baue()
	_messleiste()
	_raster()
	_kamera()
	_anzeige()
	_setze_blick(BLICKE[KEY_1])
	_verarbeite_kommandozeile()


# ---------------------------------------------------------------- Umgebung ----
func _umgebung() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color(0.38, 0.52, 0.70)
	mat.sky_horizon_color = Color(0.72, 0.76, 0.80)
	mat.ground_bottom_color = Color(0.26, 0.28, 0.26)
	mat.ground_horizon_color = Color(0.60, 0.62, 0.60)
	mat.sun_angle_max = 12.0
	sky.sky_material = mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.2
	env.ssao_enabled = true
	env.ssao_intensity = 1.1
	env.ssao_radius = 1.4
	env.fog_enabled = true
	env.fog_light_color = Color(0.70, 0.75, 0.80)
	env.fog_density = 0.0016
	we.environment = env
	add_child(we)

	var sonne := DirectionalLight3D.new()
	sonne.rotation_degrees = Vector3(-46, -124, 0)
	sonne.light_energy = 1.25
	sonne.light_color = Color(1.0, 0.97, 0.90)
	sonne.shadow_enabled = true
	sonne.directional_shadow_max_distance = 140.0
	sonne.directional_shadow_blend_splits = true
	add_child(sonne)

	var fuell := DirectionalLight3D.new()
	fuell.rotation_degrees = Vector3(-24, 58, 0)
	fuell.light_energy = 0.28
	fuell.light_color = Color(0.78, 0.84, 0.95)
	fuell.shadow_enabled = false
	add_child(fuell)


# ---------------------------------------------------------------- Messleiste ----
## Legt einen 10-Meter-Massstab und Beschriftungen in die Szene, damit man die Groessen pruefen kann.
func _messleiste() -> void:
	messleiste = Node3D.new()
	messleiste.name = "Messleiste"
	add_child(messleiste)
	var start := Vector3(3.0, 0.03, 11.5)
	for i in 10:
		var hell := i % 2 == 0
		var stueck := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(1.0, 0.03, 0.30)
		stueck.mesh = b
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.95, 0.95, 0.92) if hell else Color(0.15, 0.16, 0.18)
		m.roughness = 0.8
		stueck.material_override = m
		stueck.position = start + Vector3(i + 0.5, 0, 0)
		messleiste.add_child(stueck)
	var beschriftung := Label3D.new()
	beschriftung.text = "10 m"
	beschriftung.font_size = 52
	beschriftung.pixel_size = 0.0045
	beschriftung.position = start + Vector3(5.0, 0.5, 0)
	beschriftung.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	beschriftung.modulate = Color(1, 0.86, 0.35)
	beschriftung.outline_size = 16
	beschriftung.outline_modulate = Color(0, 0, 0, 0.8)
	messleiste.add_child(beschriftung)

	# Einen Stellplatz vermassen: 2,75 x 5,50 m (Ausstellungsplatz)
	var typ: Dictionary = Daten.hof["stellplatz_typen"]["ausstellung"]
	var pos: Vector3 = hof.platz_positionen["ausstellung_vorn:0"]["pos"]
	var text := Label3D.new()
	text.text = "Stellplatz %.2f x %.2f m" % [float(typ["breite"]), float(typ["laenge"])]
	text.font_size = 44
	text.pixel_size = 0.0035
	text.position = pos + Vector3(0, 2.6, 0)
	text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	text.modulate = Color(0.75, 0.92, 1.0)
	text.outline_size = 14
	text.outline_modulate = Color(0, 0, 0, 0.8)
	messleiste.add_child(text)


func _raster() -> void:
	raster = Node3D.new()
	raster.name = "Raster"
	raster.visible = false
	add_child(raster)
	var b := float(Daten.hof["grundstueck"]["breite"])
	var t := float(Daten.hof["grundstueck"]["tiefe"])
	for x in range(0, int(b) + 1, 5):
		raster.add_child(_linie(Vector3(x, 0.025, t * 0.5), Vector3(0.04, 0.01, t)))
	for z in range(0, int(t) + 1, 5):
		raster.add_child(_linie(Vector3(b * 0.5, 0.025, z), Vector3(b, 0.01, 0.04)))


func _linie(pos: Vector3, groesse: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = groesse
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.95, 0.95, 0.35)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 1.0
	mi.material_override = m
	mi.position = pos
	return mi


# ---------------------------------------------------------------- Kamera und Anzeige ----
func _kamera() -> void:
	kamera = Camera3D.new()
	kamera.fov = 55.0
	kamera.far = 400.0
	add_child(kamera)


func _anzeige() -> void:
	var schicht := CanvasLayer.new()
	add_child(schicht)

	var rahmen := PanelContainer.new()
	rahmen.position = Vector2(16, 16)
	rahmen.custom_minimum_size = Vector2(420, 0)
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.05, 0.07, 0.10, 0.80)
	stil.corner_radius_top_left = 8
	stil.corner_radius_top_right = 8
	stil.corner_radius_bottom_left = 8
	stil.corner_radius_bottom_right = 8
	stil.content_margin_left = 14
	stil.content_margin_right = 14
	stil.content_margin_top = 10
	stil.content_margin_bottom = 10
	rahmen.add_theme_stylebox_override("panel", stil)
	schicht.add_child(rahmen)

	anzeige = Label.new()
	anzeige.add_theme_font_size_override("font_size", 15)
	anzeige.add_theme_color_override("font_color", Color(0.90, 0.93, 0.97))
	rahmen.add_child(anzeige)

	var rahmen2 := PanelContainer.new()
	rahmen2.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	rahmen2.position = Vector2(16, -64)
	rahmen2.add_theme_stylebox_override("panel", stil)
	schicht.add_child(rahmen2)
	hinweis = Label.new()
	hinweis.add_theme_font_size_override("font_size", 13)
	hinweis.add_theme_color_override("font_color", Color(0.75, 0.80, 0.86))
	hinweis.text = "Maus ziehen: drehen · Rad: Abstand · WASD: verschieben · 1-5: feste Blicke · M: Messleiste · R: Raster · Z: Zustandsfarben · Leertaste: drehen"
	rahmen2.add_child(hinweis)
	_aktualisiere_anzeige("Uebersicht")


func _aktualisiere_anzeige(blick: String) -> void:
	var g: Dictionary = Daten.hof["grundstueck"]
	var s: Dictionary = hof.statistik
	var zeilen := [
		"AUTOHAUS - Grafik-Grundgeruest (Graubox)",
		"Grundstueck %.0f x %.0f m = %.0f m2" % [float(g["breite"]), float(g["tiefe"]), float(s.get("grundstueck_qm", 0))],
		"Stellplaetze: %d   Fahrzeuge aus JSON: %d" % [int(s.get("stellplaetze", 0)), int(s.get("fahrzeuge", 0))],
		"Blick: %s   Abstand %.0f m" % [blick, abstand],
	]
	if Daten.fehler.size() > 0:
		zeilen.append("DATENFEHLER: %d (siehe Protokoll)" % Daten.fehler.size())
	else:
		zeilen.append("Datenpruefung: in Ordnung")
	anzeige.text = "\n".join(zeilen)


func _setze_blick(b: Dictionary) -> void:
	ziel = b["ziel"]
	abstand = b["abstand"]
	hoehe_grad = b["hoehe"]
	drehung_grad = b["drehung"]
	_bewege_kamera()
	_aktualisiere_anzeige(String(b["name"]))


func _bewege_kamera() -> void:
	var h := deg_to_rad(clampf(hoehe_grad, 4.0, 88.0))
	var d := deg_to_rad(drehung_grad)
	var pos := ziel + Vector3(
		abstand * cos(h) * sin(d),
		abstand * sin(h),
		abstand * cos(h) * cos(d)
	)
	kamera.position = pos
	kamera.look_at(ziel, Vector3.UP)


func _process(delta: float) -> void:
	if dreht_sich:
		drehung_grad = fmod(drehung_grad + delta * 8.0, 360.0)
		_bewege_kamera()
	var richtung := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): richtung.z -= 1
	if Input.is_key_pressed(KEY_S): richtung.z += 1
	if Input.is_key_pressed(KEY_A): richtung.x -= 1
	if Input.is_key_pressed(KEY_D): richtung.x += 1
	if richtung != Vector3.ZERO:
		var r := richtung.rotated(Vector3.UP, deg_to_rad(drehung_grad)).normalized()
		ziel += r * delta * abstand * 0.45
		_bewege_kamera()


func _unhandled_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion and (ereignis.button_mask & MOUSE_BUTTON_MASK_LEFT):
		drehung_grad -= ereignis.relative.x * 0.35
		hoehe_grad = clampf(hoehe_grad + ereignis.relative.y * 0.25, 4.0, 88.0)
		_bewege_kamera()
	elif ereignis is InputEventMouseButton and ereignis.pressed:
		var k: Dictionary = Daten.hof["kamera"]
		if ereignis.button_index == MOUSE_BUTTON_WHEEL_UP:
			abstand = clampf(abstand * 0.9, float(k["min_abstand"]), float(k["max_abstand"]))
			_bewege_kamera()
		elif ereignis.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			abstand = clampf(abstand * 1.1, float(k["min_abstand"]), float(k["max_abstand"]))
			_bewege_kamera()
	elif ereignis is InputEventKey and ereignis.pressed and not ereignis.echo:
		if BLICKE.has(ereignis.keycode):
			_setze_blick(BLICKE[ereignis.keycode])
		elif ereignis.keycode == KEY_M:
			zeigt_messleiste = not zeigt_messleiste
			messleiste.visible = zeigt_messleiste
		elif ereignis.keycode == KEY_R:
			zeigt_raster = not zeigt_raster
			raster.visible = zeigt_raster
		elif ereignis.keycode == KEY_Z:
			zeigt_zustand = not zeigt_zustand
			_zustandsfarben(zeigt_zustand)
		elif ereignis.keycode == KEY_SPACE:
			dreht_sich = not dreht_sich


## Faerbt die Fahrzeuge nach Zustandsnote ein - Pruefhilfe, kein Spielinhalt.
func _zustandsfarben(an: bool) -> void:
	var skala := {1: Color(0.75, 0.15, 0.15), 2: Color(0.85, 0.45, 0.12), 3: Color(0.85, 0.78, 0.18), 4: Color(0.45, 0.72, 0.25), 5: Color(0.20, 0.70, 0.45)}
	for kind in hof.get_children():
		if not kind.name.begins_with("Fahrzeug_"):
			continue
		var f: Dictionary = kind.get_meta("fahrzeug")
		for teil in kind.get_children():
			if teil is MeshInstance3D and teil.name in ["Unterbau", "Kabine"]:
				var m: StandardMaterial3D = teil.material_override
				if an:
					if not teil.has_meta("alt"):
						teil.set_meta("alt", m.albedo_color)
					m.albedo_color = skala[int(f.get("zustand", 3))]
				elif teil.has_meta("alt"):
					m.albedo_color = teil.get_meta("alt")


# ---------------------------------------------------------------- Automatische Pruefung ----
## Aufruf: godot --headless? Nein - fuer Bilder mit Fenster:
##   godot --path . --resolution 1600x900 -- --screenshots /pfad [--blick 1]
## Macht nacheinander alle festen Blicke und beendet sich. Fuer die eigene Pruefung gedacht.
func _verarbeite_kommandozeile() -> void:
	var argumente := OS.get_cmdline_user_args()
	var verzeichnis := ""
	for i in argumente.size():
		if argumente[i] == "--screenshots" and i + 1 < argumente.size():
			verzeichnis = argumente[i + 1]
	if verzeichnis == "":
		return
	await get_tree().process_frame
	_mache_bilder(verzeichnis)


func _mache_bilder(verzeichnis: String) -> void:
	DirAccess.make_dir_recursive_absolute(verzeichnis)
	var reihenfolge := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]
	var namen := ["1-uebersicht", "2-ausstellung", "3-einzelfahrzeug", "4-werkstatt", "5-vogelperspektive"]
	for i in reihenfolge.size():
		_setze_blick(BLICKE[reihenfolge[i]])
		if namen[i] == "2-ausstellung":
			zeigt_raster = true
			raster.visible = true
		else:
			raster.visible = false
		for _f in 12:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var bild := get_viewport().get_texture().get_image()
		var pfad := verzeichnis.path_join("hof-%s.png" % namen[i])
		var fehler := bild.save_png(pfad)
		print("Bild gespeichert: %s (%d)" % [pfad, fehler])
	print("FERTIG Datenfehler=%d Fahrzeuge=%d Stellplaetze=%d" % [Daten.fehler.size(), int(hof.statistik.get("fahrzeuge", 0)), int(hof.statistik.get("stellplaetze", 0))])
	get_tree().quit()
