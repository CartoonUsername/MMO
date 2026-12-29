extends Node3D
## Hauptszene: Umgebung, Licht, Hof, Kamera und die Bedienoberflaeche.
## Zweck dieser Stufe: die Kernschleife lesbar machen. Links der Bestand mit Standzeit-Ampel,
## rechts die Kalkulation des gewaehlten Fahrzeugs, mit T der Tagesabschluss - also genau der
## Unterschied zwischen Spanne je Auto und dem, was am Ende uebrig bleibt (Vorgabe V8).

const BLICKE := {
	KEY_1: {"name": "hof.blick_uebersicht.option", "ziel": Vector3(23, 0, 15), "abstand": 46.0, "hoehe": 38.0, "drehung": 35.0},
	KEY_2: {"name": "hof.blick_ausstellung.option", "ziel": Vector3(14, 0, 5), "abstand": 22.0, "hoehe": 16.0, "drehung": 12.0},
	KEY_3: {"name": "hof.blick_einzelfahrzeug.option", "ziel": Vector3(4.4, 0.8, 5.5), "abstand": 8.5, "hoehe": 11.0, "drehung": 42.0},
	KEY_4: {"name": "hof.blick_werkstatt.option", "ziel": Vector3(25, 1, 28), "abstand": 20.0, "hoehe": 14.0, "drehung": 200.0},
	KEY_5: {"name": "hof.blick_vogelperspektive.option", "ziel": Vector3(23, 0, 17), "abstand": 56.0, "hoehe": 72.0, "drehung": 0.0},
}

var kamera: Camera3D
var hof: HofBauer
var ui: Oberflaeche
var ziel := Vector3(23, 0, 15)
var abstand := 46.0
var hoehe_grad := 38.0
var drehung_grad := 35.0
var blick_name := "hof.blick_uebersicht.option"  ## Schluessel; angezeigt wird T.t(blick_name)
var dreht_sich := false
var zeigt_messleiste := true
var zeigt_raster := false
var zeigt_zustand := false
var messleiste: Node3D
var raster: Node3D
var markierung: Node3D
var maus_bewegt := 0.0
var drehbuch_fenster: DrehbuchFenster


func _ready() -> void:
	_umgebung()
	hof = HofBauer.new()
	hof.name = "Hof"
	add_child(hof)
	# mit Spielstand zeigt der Hof den Ausbaustand (AP27), ohne den Endzustand aus hof.json
	if Spielstand.aktuell("platz_1") != "":
		var r := Spielstand.laden("platz_1", Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"), Daten.k("verhandlung"))
		if r["ok"] and (r["spiel"] as KernSpiel).konfig.get("ausbau", false):
			hof.ausbau = (r["spiel"] as KernSpiel).ausbau.duplicate(true)
	if "--ohne-texturen" in OS.get_cmdline_user_args():
		Texturen.aus = true  # AP120: Vorher-Bild aus demselben Stand, Hof mit Rechenmustern wie vorher
	hof.baue()
	_messleiste()
	_raster()
	_markierung()
	_kamera()
	ui = Oberflaeche.new()
	ui.name = "Oberflaeche"
	add_child(ui)
	ui.fahrzeug_gewaehlt.connect(_auf_fahrzeug_gewaehlt)
	_setze_blick(BLICKE[KEY_1])
	drehbuch_fenster = DrehbuchFenster.new()
	drehbuch_fenster.name = "Drehbuch"
	add_child(drehbuch_fenster)
	_verarbeite_kommandozeile()


## Der Prolog (K4a) ist die Einleitung: einmal beim ersten Start, danach mit G.
func _zeige_prolog_beim_ersten_start() -> void:
	const MERKER := "user://prolog_gesehen"
	if FileAccess.file_exists(MERKER) or Daten.k("drehbuch").is_empty():
		return
	var leser := DrehbuchLeser.new(Daten.k("drehbuch"))
	drehbuch_fenster.oeffne(Daten.k("drehbuch"), leser.szenen("hauptgeschichte", "prolog"))
	var datei := FileAccess.open(MERKER, FileAccess.WRITE)
	if datei:
		datei.store_string("1")


## G: die ganze Hauptgeschichte zum Lesen, Szene fuer Szene (N springt weiter).
func _zeige_geschichte() -> void:
	var leser := DrehbuchLeser.new(Daten.k("drehbuch"))
	drehbuch_fenster.oeffne(Daten.k("drehbuch"), leser.szenen("hauptgeschichte"))


# ---------------------------------------------------------------- Umgebung ----
func _umgebung() -> void:
	Licht.baue(self)  # gleiches Licht wie Welt und Autostudio (AP62; vorher eigenes, flaches Mittagslicht)
	var fuell := DirectionalLight3D.new()
	fuell.rotation_degrees = Vector3(-24, 58, 0)
	fuell.light_energy = 0.25
	fuell.light_color = Color(0.78, 0.84, 0.95)
	add_child(fuell)


func _messleiste() -> void:
	messleiste = Node3D.new()
	messleiste.name = "Messleiste"
	add_child(messleiste)
	var start := Vector3(3.0, 0.03, 11.5)
	for i in 10:
		var stueck := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(1.0, 0.03, 0.30)
		stueck.mesh = b
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.95, 0.95, 0.92) if i % 2 == 0 else Color(0.15, 0.16, 0.18)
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


## Leuchtender Rahmen auf dem Boden um das gewaehlte Fahrzeug.
func _markierung() -> void:
	markierung = Node3D.new()
	markierung.name = "Markierung"
	markierung.visible = false
	add_child(markierung)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.29, 0.64, 1.0)
	m.emission_enabled = true
	m.emission = Color(0.20, 0.50, 0.95)
	m.emission_energy_multiplier = 1.6
	for i in 4:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1, 0.05, 0.10) if i < 2 else Vector3(0.10, 0.05, 1)
		mi.mesh = bm
		mi.material_override = m
		markierung.add_child(mi)
	var pfeil := MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 0.0
	kegel.bottom_radius = 0.34
	kegel.height = 0.7
	pfeil.mesh = kegel
	pfeil.material_override = m
	pfeil.rotation_degrees = Vector3(180, 0, 0)
	pfeil.name = "Pfeil"
	markierung.add_child(pfeil)


func _kamera() -> void:
	kamera = Camera3D.new()
	kamera.fov = 55.0
	kamera.far = 400.0
	add_child(kamera)


func _setze_blick(b: Dictionary) -> void:
	ziel = b["ziel"]
	abstand = b["abstand"]
	hoehe_grad = b["hoehe"]
	drehung_grad = b["drehung"]
	blick_name = String(b["name"])
	_bewege_kamera()


func _bewege_kamera() -> void:
	var h := deg_to_rad(clampf(hoehe_grad, 4.0, 88.0))
	var d := deg_to_rad(drehung_grad)
	kamera.position = ziel + Vector3(abstand * cos(h) * sin(d), abstand * sin(h), abstand * cos(h) * cos(d))
	kamera.look_at(ziel, Vector3.UP)
	if ui:
		ui.aktualisiere_kopf(T.t(blick_name), abstand)


func _auf_fahrzeug_gewaehlt(id: String) -> void:
	var knoten := hof.get_node_or_null("Fahrzeug_" + id)
	if knoten == null:
		markierung.visible = false
		return
	var typ: Dictionary = knoten.get_meta("typ")
	var l := float(typ["laenge"]) + 0.5
	var b := float(typ["breite"]) + 0.5
	markierung.visible = true
	markierung.position = knoten.position + Vector3(0, 0.03, 0)
	markierung.rotation = knoten.rotation
	var kinder := markierung.get_children()
	(kinder[0] as MeshInstance3D).mesh.size = Vector3(b, 0.05, 0.10)
	kinder[0].position = Vector3(0, 0, -l * 0.5)
	(kinder[1] as MeshInstance3D).mesh.size = Vector3(b, 0.05, 0.10)
	kinder[1].position = Vector3(0, 0, l * 0.5)
	(kinder[2] as MeshInstance3D).mesh.size = Vector3(0.10, 0.05, l)
	kinder[2].position = Vector3(-b * 0.5, 0, 0)
	(kinder[3] as MeshInstance3D).mesh.size = Vector3(0.10, 0.05, l)
	kinder[3].position = Vector3(b * 0.5, 0, 0)
	kinder[4].position = Vector3(0, float(typ["hoehe"]) + 1.1, 0)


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
		ziel += richtung.rotated(Vector3.UP, deg_to_rad(drehung_grad)).normalized() * delta * abstand * 0.45
		_bewege_kamera()
	if markierung.visible:
		var pfeil: Node3D = markierung.get_child(4)
		pfeil.position.y += sin(Time.get_ticks_msec() / 360.0) * 0.004


func _unhandled_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion and (ereignis.button_mask & MOUSE_BUTTON_MASK_LEFT):
		maus_bewegt += ereignis.relative.length()
		drehung_grad -= ereignis.relative.x * 0.35
		hoehe_grad = clampf(hoehe_grad + ereignis.relative.y * 0.25, 4.0, 88.0)
		_bewege_kamera()
	elif ereignis is InputEventMouseButton:
		var k: Dictionary = Daten.hof["kamera"]
		if ereignis.button_index == MOUSE_BUTTON_LEFT:
			if ereignis.pressed:
				maus_bewegt = 0.0
			elif maus_bewegt < 6.0:
				_klick_auf_fahrzeug(ereignis.position)
		elif ereignis.pressed and ereignis.button_index == MOUSE_BUTTON_WHEEL_UP:
			abstand = clampf(abstand * 0.9, float(k["min_abstand"]), float(k["max_abstand"]))
			_bewege_kamera()
		elif ereignis.pressed and ereignis.button_index == MOUSE_BUTTON_WHEEL_DOWN:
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
			ui.zeige_meldung(T.t("hof.zustandsfarben_an.meldung" if zeigt_zustand else "hof.zustandsfarben_aus.meldung"))
		elif ereignis.keycode == KEY_SPACE:
			dreht_sich = not dreht_sich
		elif ereignis.keycode == KEY_T:
			ui.zeige_bilanz(not ui.bilanz_rahmen.visible)
		elif ereignis.keycode == KEY_B:
			ui.schalte_liste()
		elif ereignis.keycode == KEY_G:
			_zeige_geschichte()
		elif ereignis.keycode == KEY_F1:
			ui.setze_sortierung("standtage")
		elif ereignis.keycode == KEY_F2:
			ui.setze_sortierung("preis")
		elif ereignis.keycode == KEY_F3:
			ui.setze_sortierung("ertrag")


func _klick_auf_fahrzeug(bildschirm: Vector2) -> void:
	var von := kamera.project_ray_origin(bildschirm)
	var nach := von + kamera.project_ray_normal(bildschirm) * 400.0
	var abfrage := PhysicsRayQueryParameters3D.create(von, nach)
	abfrage.collision_mask = 2
	var treffer := get_world_3d().direct_space_state.intersect_ray(abfrage)
	if treffer.is_empty():
		return
	var knoten: Node = treffer["collider"]
	while knoten != null and not knoten.name.begins_with("Fahrzeug_"):
		knoten = knoten.get_parent()
	if knoten == null:
		return
	var f: Dictionary = knoten.get_meta("fahrzeug")
	var id := String(f.get("id", ""))
	if float(f.get("preis_eur", 0)) <= 0:
		ui.zeige_meldung(T.t("hof.kein_bestand.meldung"))
		return
	ui.waehle(id)


func _zustandsfarben(an: bool) -> void:
	# Kanon zustandsstufen: 1 = neuwertig (gruen) bis 5 = nicht fahrbereit (rot)
	var skala := {1: Color(0.20, 0.70, 0.45), 2: Color(0.45, 0.72, 0.25), 3: Color(0.85, 0.78, 0.18), 4: Color(0.85, 0.45, 0.12), 5: Color(0.75, 0.15, 0.15)}
	for kind in hof.get_children():
		if not kind.name.begins_with("Fahrzeug_"):
			continue
		var f: Dictionary = kind.get_meta("fahrzeug")
		for teil in kind.find_children("*", "MeshInstance3D", true, false):  # text-ok: Klassenname
			var m := (teil as MeshInstance3D).material_override as ShaderMaterial
			if m == null or not m.shader in [FahrzeugModell.LACK_SHADER, MeshyAuto.LACK_SHADER]:
				continue
			if an:
				if not m.has_meta("alt"):
					m.set_meta("alt", m.get_shader_parameter("farbe"))
				m.set_shader_parameter("farbe", skala[int(f.get("zustand", 3))])
			elif m.has_meta("alt"):
				m.set_shader_parameter("farbe", m.get_meta("alt"))


# ---------------------------------------------------------------- Automatische Pruefung ----
func _verarbeite_kommandozeile() -> void:
	var argumente := OS.get_cmdline_user_args()
	var verzeichnis := ""
	for i in argumente.size():
		if argumente[i] == "--screenshots" and i + 1 < argumente.size():
			verzeichnis = argumente[i + 1]
	var ausbau_ordner := ""
	for i in argumente.size():
		if argumente[i] == "--ausbau-bilder" and i + 1 < argumente.size():
			ausbau_ordner = argumente[i + 1]
	if ausbau_ordner != "":
		await get_tree().process_frame
		_mache_ausbau_bilder(ausbau_ordner)
		return
	for i in argumente.size():
		if argumente[i] == "--grafik-bilder" and i + 1 < argumente.size():
			await get_tree().process_frame
			await _mache_grafik_bilder(argumente[i + 1])
			return
	if verzeichnis == "":
		return
	await get_tree().process_frame
	_mache_bilder(verzeichnis)


## Bildlauf Bau-Engine (AP27): der Hof in vier Ausbaustaenden aus K10, zwei davon mit Baustellen.
func _mache_ausbau_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var staende: Array = Daten.k("betrieb")["ausbaustaende"]
	var bilder := [
		["ausbau-1-geerbt", staende[0]["alle_stufen"], [], 15640],
		["ausbau-2-kleinhaendler-baustellen", staende[1]["alle_stufen"],
			[{"stufe": "werkstatt_halle", "rest_tage": 30}, {"stufe": "reihe_bestand_mitte_ost", "rest_tage": 2}], 15640],
		["ausbau-3-fachhaendler-nachbar", staende[2]["alle_stufen"] + ["reihe_bestand_hinten_ost", "transporterreihe"],
			[{"stufe": "nachbargrundstueck_gekauft", "rest_tage": 20}, {"stufe": "schauraum_rohbau", "rest_tage": 70}], 15640],
		["ausbau-4-institution", staende[6]["alle_stufen"], [], 21840],
		["ausbau-5-strasse", staende[6]["alle_stufen"], [], 21840,
			{"name": "", "ziel": Vector3(20, 2.0, 12), "abstand": 24.0, "hoehe": 8.0, "drehung": 160.0}],
		["ausbau-7-verkaufsraum", staende[6]["alle_stufen"], [], 21840,
			{"name": "", "ziel": Vector3(10.0, 1.8, 29.0), "abstand": 13.0, "hoehe": 9.0, "drehung": 195.0}],
		["ausbau-6-geerbt-strasse", staende[0]["alle_stufen"], [], 15640,
			{"name": "", "ziel": Vector3(18, 2.0, 8), "abstand": 22.0, "hoehe": 8.0, "drehung": 200.0}],
	]
	ui.visible = false
	hof.mit_fahrzeugen = false
	for b in bilder:
		hof.neu_bauen({"fertig": b[1], "baustellen": b[2], "grundstueck_qm10": b[3]})
		_setze_blick(b[4] if b.size() > 4 else {"name": "", "ziel": Vector3(23, 0, 22), "abstand": 62.0, "hoehe": 58.0, "drehung": 200.0})
		for i in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ordner.path_join(b[0] + ".png"))
		var soll := 0
		for st in b[1]:
			soll += int(KernAusbauDaten.STUFEN[st]["wirkung"]["stellplaetze"])
		var ist := 0
		for k in hof.platz_positionen:
			if not str(k).begins_with("werkstatt") and not str(k).begins_with("kundenparkplatz"):
				ist += 1
		print("AUSBAU-BILD %s stellplaetze 3D=%d Kern=%d %s" % [b[0], ist, soll, "GLEICH" if ist == soll else "ABWEICHUNG"])
	get_tree().quit()


func _mache_bilder(verzeichnis: String) -> void:
	DirAccess.make_dir_recursive_absolute(verzeichnis)
	var schritte := [
		{"datei": "1-uebersicht", "blick": KEY_1},
		{"datei": "2-ausstellung", "blick": KEY_2, "raster": true},
		{"datei": "3-fahrzeug-gewaehlt", "blick": KEY_3, "waehle": "f01"},
		{"datei": "4-langsteher", "blick": KEY_2, "waehle_laengsten": true},
		{"datei": "5-tagesabschluss", "blick": KEY_1, "bilanz": true},
		{"datei": "6-werkstatt", "blick": KEY_4},
		{"datei": "7-vogelperspektive", "blick": KEY_5, "zustand": true},
		{"datei": "8-drehbuch", "blick": KEY_1, "drehbuch": "s1_uebergabe"},
	]
	for s in schritte:
		_setze_blick(BLICKE[s["blick"]])
		raster.visible = bool(s.get("raster", false))
		ui.zeige_bilanz(bool(s.get("bilanz", false)))
		if s.has("waehle"):
			ui.waehle(String(s["waehle"]))
		if s.get("waehle_laengsten", false):
			ui.setze_sortierung("standtage")
			var laengster := ""
			var max_tage := -1.0
			for f in Daten.fahrzeuge.get("bestand", []):
				if float(f.get("preis_eur", 0)) > 0 and float(f.get("standzeit_markttage", 0)) > max_tage:
					max_tage = float(f.get("standzeit_markttage", 0))
					laengster = String(f.get("id", ""))
			if laengster != "":
				ui.waehle(laengster)
		if s.get("zustand", false):
			_zustandsfarben(true)
		if s.has("drehbuch"):
			_zustandsfarben(false)
			drehbuch_fenster.oeffne(Daten.k("drehbuch"), [s["drehbuch"]])
			for _i in 9:
				drehbuch_fenster.weiter()
		for _f in 14:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var bild := get_viewport().get_texture().get_image()
		bild.save_png(verzeichnis.path_join("ui-%s.png" % s["datei"]))
		print("Bild: ui-%s.png" % s["datei"])
	var w := Kalkulation.betrieb()
	print("FERTIG Datenfehler=%d Fahrzeuge=%d Bestandswert=%.0f Fixkosten/Monat=%.0f noetige_Verkaeufe=%.1f ueber90Tage=%d" % [
		Daten.fehler.size(), int(w["bestand"]), w["bestandswert"], w["fixkosten_monat"], w["noetige_verkaeufe_monat"], int(w["ueber_risiko"])
	])
	get_tree().quit()

## Grafik-Abnahme (AP120, Vorschlag Claude): der Hof im Endausbau aus festen Kameras auf Augenhoehe, ohne Oberflaeche,
## Tag 15:00 und Abend 19:20. Dieselben Kameras vor und nach jeder Grafikaenderung; dazu Zeichenaufrufe und Dreiecke.
const GRAFIK_KAMERAS := [
	["g1-hof-boden", Vector3(9.0, 1.7, 2.0), Vector3(17.0, 1.2, 14.0)],
	["g2-gebaeude", Vector3(16.0, 1.7, 17.0), Vector3(24.0, 2.2, 28.0)],
	["g3-auto-nah", Vector3(7.8, 1.35, 1.2), Vector3(5.0, 0.6, 5.5)],
	["g4-schauraum", Vector3(4.0, 1.7, 18.0), Vector3(10.0, 2.0, 27.0)],
]


func _mache_grafik_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	ui.visible = false
	messleiste.visible = false
	markierung.visible = false
	for zeit in [[900.0, "tag"], [1160.0, "abend"]]:
		Licht.tageszeit(zeit[0])
		for k in GRAFIK_KAMERAS:
			kamera.position = k[1]
			kamera.look_at(k[2], Vector3.UP)
			for _f in 12:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(ordner.path_join("%s-%s.png" % [k[0], zeit[1]]))
			var vp := get_viewport().get_viewport_rid()
			var dc := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
			var dr := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			print("GRAFIK-MESSUNG %s-%s DrawCalls=%d Dreiecke=%d Renderer=%s" % [k[0], zeit[1], dc, dr, RenderingServer.get_current_rendering_method()])
	get_tree().quit()
