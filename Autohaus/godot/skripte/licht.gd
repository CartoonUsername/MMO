class_name Licht
extends RefCounted
## Licht "Modellhof" fuer Welt und Autostudio (Kap. 05; Vorschlag Claude 2026-12-01): tief stehende, warme
## Nachmittagssonne, Himmel mit warmem Horizont, leichter Dunst fuer Tiefe. Gibt das Environment zurueck.


static var _env: Environment
static var _sonne: DirectionalLight3D
static var _himmel: ShaderMaterial
const HIMMEL_SHADER := preload("res://shader/himmel.gdshader")
const PFAD_DATEN := "res://daten/licht.json"  ## AP119: Lichtwerte je Tageszeit als Daten (Kap. 05 Paragraf 4.2)
static var L := {}


## Liest godot/daten/licht.json einmal; fehlt die Datei, gelten die Werte vor AP119, damit nichts dunkel bleibt.
static func daten() -> Dictionary:
	if L.is_empty():
		var f := FileAccess.open(PFAD_DATEN, FileAccess.READ)
		var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
		L = d if d is Dictionary else {
			"umgebung": {"himmel_anteil": 0.0, "farbe_tag": [0.62, 0.66, 0.74], "farbe_abend": [0.45, 0.50, 0.68], "energie_tag": 0.75, "energie_abend": 0.35},
			"sonne": {"energie_tag": 1.35, "energie_abend": 0.75}, "belichtung": {"tag": 1.1, "abend": 1.1},
			"nebel": {"dichte_tag": 0.00045, "dichte_abend": 0.00045, "farbe_abend": [0.85, 0.60, 0.45]},
			"glow": {"staerke": 0.35, "bloom": 0.04, "schwelle": 1.0}}
	return L


static func _farbe(werte: Array) -> Color:
	return Color(float(werte[0]), float(werte[1]), float(werte[2]))


## AP163: Abendfarben, Sterne und Mond aus daten/licht.json; fehlt ein Wert, gilt der Vorgabewert im Shader.
static func _himmel_farben(hm: ShaderMaterial, h: Dictionary) -> void:
	for name in ["sonnen_ton", "gegen_ton", "zenit_ton"]:  # text-ok: Schluessel
		if h.has(name):
			var w: Array = h[name]
			hm.set_shader_parameter(name, Vector3(float(w[0]), float(w[1]), float(w[2])))
	for name in ["glut", "horizont_gegen"]:  # text-ok: Schluessel
		if h.has(name):
			hm.set_shader_parameter(name, _farbe(h[name]))
	for name in ["sterne_anteil", "mond_radius_grad"]:  # text-ok: Schluessel
		if h.has(name):
			hm.set_shader_parameter(name, float(h[name]))
	var azimut := deg_to_rad(float(h.get("mond_azimut_grad", 135.0)))
	var hoehe := deg_to_rad(float(h.get("mond_hoehe_grad", 25.0)))
	hm.set_shader_parameter("mond_u", Vector3(sin(azimut) * cos(hoehe), sin(hoehe), -cos(azimut) * cos(hoehe)))


static func baue(eltern: Node) -> Environment:
	# Licht "Modellhof" (Kap. 05): tief stehende, warme Nachmittagssonne, Himmel mit warmem Horizont, leichter Dunst
	# fuer Tiefe. Vorschlag Claude 2026-12-01; vorher flaches Mittagslicht, das alles grau wirken liess.
	var umgebung := WorldEnvironment.new()
	var env := Environment.new()
	var himmel := Sky.new()
	var hm := ShaderMaterial.new()  # eigener Himmel aus Panoramen (AP150)
	hm.shader = HIMMEL_SHADER
	for name in ["tag", "abend", "regen"]:  # text-ok: Dateinamen
		hm.set_shader_parameter(name + "_bild", load("res://assets/himmel/%s.jpg" % name))  # text-ok: Uniform und Pfad
	var su: Array = daten().get("himmel", {}).get("sonne_u", [0.6, 0.56, 0.4])
	hm.set_shader_parameter("sonne_u", Vector3(float(su[0]), float(su[1]), float(su[2])))
	hm.set_shader_parameter("helligkeit", float(daten().get("himmel", {}).get("helligkeit", 1.25)))
	_himmel_farben(hm, daten().get("himmel", {}))
	himmel.sky_material = hm
	himmel.process_mode = Sky.PROCESS_MODE_INCREMENTAL  # AP100: Spiegelungen ueber mehrere Bilder nachfuehren
	env.background_mode = Environment.BG_SKY
	env.sky = himmel
	var d := daten()
	# AP119: Umgebungslicht anteilig aus dem Himmel (Godot 4.7 ambient_light_sky_contribution), Rest neutrale Farbe.
	# Vorher nur feste Farbe: Schattenseiten blieben grau bis schwarz (Phase A, 05c Paragraf 3.1).
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = float(d["umgebung"]["himmel_anteil"])
	env.ambient_light_color = _farbe(d["umgebung"]["farbe_tag"])
	env.ambient_light_energy = float(d["umgebung"]["energie_tag"])
	# AgX (Godot 4.4+, Kontrast seit 4.6) haelt Farbtoene in hellen Flaechen besser als ACES; Recherche 2026-12-01
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.1
	env.tonemap_agx_contrast = float(d.get("bild", {}).get("agx_kontrast", 1.4))
	env.fog_enabled = true
	env.fog_density = float(d["nebel"]["dichte_tag"])
	env.fog_light_color = Color(0.80, 0.80, 0.78)
	env.fog_sun_scatter = 0.12
	env.fog_sky_affect = float(d["nebel"].get("himmel_anteil", 1.0))  # AP145: sonst legt sich der Nebel grau ueber den ganzen Himmel
	env.fog_aerial_perspective = float(d["nebel"].get("luftperspektive", 0.6))  # Ferne nimmt die Himmelsfarbe an: mehr Tiefe fuer wenig Kosten
	var g := Einstellungen.grafik()  # Grafikstufe (AP66)
	env.ssao_enabled = bool(g["ssao"])
	RenderingServer.environment_set_ssao_quality(int(g["ssao_q"]), int(g["ssao_q"]) < 2, 0.5, 2, 50.0, 300.0)
	env.ssil_enabled = bool(g["ssil"])  # Kontaktschatten an Hauskanten und unter Autos (Forward+; im Kompatibilitaetsmodus ohne Wirkung)
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.6
	env.glow_enabled = bool(g["glow"])
	env.glow_intensity = float(d["glow"]["staerke"])  # AP119: Glow nur auf Leuchtendes (Schwelle 1,0)
	env.glow_bloom = float(d["glow"]["bloom"])
	env.glow_hdr_threshold = float(d["glow"]["schwelle"])
	env.adjustment_enabled = true
	env.adjustment_saturation = float(d.get("bild", {}).get("saettigung", 1.06))
	env.adjustment_contrast = 1.0  # Kontrast kommt aus AgX, adjustment_contrast verschiebt Farbtoene
	umgebung.environment = env
	eltern.add_child(umgebung)
	var sonne := DirectionalLight3D.new()
	sonne.rotation_degrees = Vector3(-34, -38, 0)
	sonne.light_color = Color(1.0, 0.92, 0.80)
	sonne.light_energy = float(d["sonne"]["energie_tag"])
	sonne.shadow_enabled = true
	sonne.shadow_blur = 1.5
	sonne.directional_shadow_max_distance = float(d["sonne"].get("schatten_m", 160.0))  # AP179
	sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS  # AP142: zwei statt vier Schattenstufen, jede Stufe zeichnet die Szene erneut
	sonne.directional_shadow_split_1 = float(d["sonne"].get("schatten_naher_anteil", 0.12))
	sonne.directional_shadow_blend_splits = true  # keine sichtbaren Kanten zwischen den Schattenstufen
	eltern.add_child(sonne)
	_env = env
	_sonne = sonne
	_himmel = hm
	RenderingServer.global_shader_parameter_set("abend", 0.0)
	_regen = 0.0
	wetter(0.0, 0.0, 0.0)
	return env


## Wetter und Jahreszeit (AP79, Kap. 05 §4.3; Vorschlag Claude 2026-12-02): nur Optik. regen 0..1 macht Belaege nass,
## den Himmel grau und dichter bewoelkt und die Sonne schwaecher; schnee und herbst faerben Wiesen, Laub und Daecher.
static var _regen := 0.0
static var abend_wert := 0.0  ## fuer den Ton (Voegel schweigen abends)
static var herbst_wert := 0.0
static var schnee_wert := 0.0
static var morgen_wert := 0.0
static var uhr_minuten := 720.0  ## AP109: zuletzt gesetzte Uhrzeit (Tagesablauf der Menschen); ohne Tagesuhr Mittag
static var wochentag := 0  ## AP110: 0 Montag bis 6 Sonntag (Spieltag 1 = Montag, Vorschlag Claude); Markt, Baustellen
static var monat := 6      ## AP111: Monat der Spielwelt (1 bis 12); Hafenfest, Innungsstand


static func wetter(regen: float, schnee: float, herbst: float) -> void:
	_regen = regen
	herbst_wert = herbst
	schnee_wert = schnee
	RenderingServer.global_shader_parameter_set("nass", regen)
	RenderingServer.global_shader_parameter_set("schnee", schnee)
	RenderingServer.global_shader_parameter_set("herbst", herbst)
	if _himmel != null:
		_himmel.set_shader_parameter("anteil_regen", regen)
	if _sonne != null and is_instance_valid(_sonne):
		_sonne.light_energy *= lerpf(1.0, 0.45, regen)
		_sonne.shadow_opacity = lerpf(1.0, 0.25, regen)  # bedeckt: weiches Licht, kaum Schatten
	if _env != null:
		_env.fog_density = lerpf(float(daten()["nebel"]["dichte_tag"]), 0.0016, regen)
		var u: Dictionary = daten()["umgebung"]
		_env.ambient_light_energy = lerpf(float(u["energie_tag"]), float(u.get("energie_regen_tag", 1.15)), regen)
	_wolkenschatten_setzen()


## Tageszeit (AP71, Kap. 05 §4.2; Vorschlag Claude 2026-12-02): Sonne von Ost ueber Sued nach West, morgens und abends
## tief und warm, mittags hoch und neutral; Himmel, Umgebungslicht und Dunst folgen. Ab 17:30 golden, nach 19 Uhr
## Daemmerung mit erleuchteten Fenstern und Laternen (globaler Shaderwert `abend`). Nur Optik.
static func tageszeit(minuten: float) -> void:
	uhr_minuten = minuten
	if _sonne == null or not is_instance_valid(_sonne):
		return
	var t := clampf((minuten - 420.0) / (1140.0 - 420.0), -0.1, 1.15)  # 7 Uhr = 0, 19 Uhr = 1
	var bogen := sin(clampf(t, 0.0, 1.0) * PI)
	var tief := float(daten()["sonne"].get("hoehe_min_grad", 6.0))  # AP179: flacher fiel kaum Sonne in die Strassen
	var hoehe := lerpf(tief, 52.0, bogen)
	if t > 1.0:
		var d_t := (t - 1.0) / 0.15  # Daemmerung: ab 3 Grad wird es dunkel, zur selben Uhrzeit wie vor AP179
		hoehe = lerpf(tief, 3.0, d_t / 0.3) if d_t < 0.3 else lerpf(3.0, -4.0, (d_t - 0.3) / 0.7)
	_sonne.rotation_degrees = Vector3(-hoehe, lerpf(-115.0, 45.0, clampf(t, 0.0, 1.0)), 0)
	var warm := 1.0 - smoothstep(10.0, 34.0, hoehe)
	_sonne.light_color = Color(1.0, 0.95, 0.88).lerp(Color(1.0, 0.70, 0.45), warm)
	var d := daten()
	_sonne.light_energy = lerpf(float(d["sonne"]["energie_tag"]), float(d["sonne"]["energie_abend"]), warm) * (1.0 - smoothstep(3.0, -4.0, hoehe) * 0.9)
	var abend := smoothstep(1050.0, 1180.0, minuten)
	RenderingServer.global_shader_parameter_set("abend", abend)
	# Morgennebel (AP98): voll bis 8 Uhr, um 9:30 weg; im Herbst dichter, bei Regen ohnehin Dunst
	var morgen := (1.0 - smoothstep(480.0, 570.0, minuten)) * smoothstep(300.0, 360.0, minuten) * lerpf(0.7, 1.0, herbst_wert)
	RenderingServer.global_shader_parameter_set("morgen", morgen)
	morgen_wert = morgen
	var nebel := lerpf(float(d["nebel"]["dichte_tag"]), float(d["nebel"]["dichte_abend"]), maxf(warm * 0.5, abend))
	_env.fog_density = lerpf(nebel, 0.0016, _regen) + morgen * float(d["nebel"].get("dichte_morgen", 0.0009))
	_sonnen_hoehe = hoehe
	_wolkenschatten_setzen()
	abend_wert = abend
	# AP179: bei tiefer Sonne liegen die Strassen im Schatten, dort mehr Streulicht (Godot: Energie wirkt nur auf den
	# Farbanteil neben dem Himmel)
	var voll := lerpf(float(d["umgebung"]["energie_tag"]), float(d["umgebung"].get("energie_tief", d["umgebung"]["energie_tag"])), warm)
	var u: Dictionary = d["umgebung"]
	var nass := lerpf(float(u.get("energie_regen_tag", 1.35)), float(u.get("energie_regen_abend", 0.825)), abend)
	_env.ambient_light_energy = lerpf(lerpf(voll, float(u["energie_abend"]), abend), nass, _regen)
	_env.ambient_light_color = _farbe(d["umgebung"]["farbe_tag"]).lerp(_farbe(d["umgebung"]["farbe_abend"]), abend)
	# AP119: Belichtung je Tageszeit, damit Abend und tiefe Sonne nicht in Schwarz absaufen
	_env.tonemap_exposure = lerpf(float(d["belichtung"]["tag"]), float(d["belichtung"]["abend"]), maxf(warm * 0.5, abend))
	var nacht := smoothstep(3.0, -4.0, hoehe)
	_himmel.set_shader_parameter("horizont", Color(0.82, 0.80, 0.74).lerp(Color(0.95, 0.62, 0.40), maxf(warm * 0.6, abend)).lerp(Color(0.56, 0.58, 0.61), _regen).darkened(0.75 * nacht))
	_himmel.set_shader_parameter("anteil_abend", warm)
	_himmel.set_shader_parameter("nacht", nacht)
	var berg := Color.WHITE.lerp(Color(1.0, 0.86, 0.76), warm)
	var bedeckt := Color.WHITE.lerp(_farbe(d.get("himmel", {}).get("berge_regen", [0.80, 0.76, 0.73])), _regen)  # AP163: grau unter grauem Himmel
	WeltBerge.toenen((berg * bedeckt).lerp(Color(0.17, 0.23, 0.40), nacht))  # AP150
	_sonne.light_energy *= lerpf(1.0, 0.45, _regen)
	_env.fog_light_color = Color(0.80, 0.80, 0.78).lerp(_farbe(d["nebel"]["farbe_abend"]), maxf(warm * 0.5, abend * 0.8)).darkened(0.75 * nacht)  # AP150: nachts kein heller Dunststreifen


## Wolkenschatten (AP100, Kap. 05b Nr. 99; Vorschlag Claude 2026-12-03): die Schatten auf dem Boden laufen in den Shadern
## mit TIME. Staerke `wolkenschatten`: nur bei Sonne und lockeren Wolken, bei Regen und nachts null.
static var _sonnen_hoehe := 30.0
static var _zug_zeit := 0.0
static var _zug_takt := 0.0


## Ziehende Wolken (AP151): das Himmelsbild dreht sich langsam hin und zurueck, viermal je Sekunde ein kleines Stueck
## (Spiegelungen werden schrittweise nachgefuehrt, PROCESS_MODE_INCREMENTAL).
static func wolken_ziehen(delta: float) -> void:
	if _himmel == null:
		return
	_zug_zeit += delta
	_zug_takt -= delta
	if _zug_takt <= 0.0:
		_zug_takt = 0.25
		var h: Dictionary = daten().get("himmel", {})
		var weit := float(h.get("zug_grad", 20.0)) / 360.0
		_himmel.set_shader_parameter("zug", weit * sin(TAU * _zug_zeit / float(h.get("zug_periode_s", 600.0))))


static var wolkenschatten_wert := 0.0
static var karte_offen := false  ## in der Kartenansicht keine Wolkenschatten (sehen von oben wie Tarnflecken aus)


static func _wolkenschatten_setzen() -> void:
	wolkenschatten_wert = (1.0 - _regen) * smoothstep(3.0, 18.0, _sonnen_hoehe) * (1.0 - abend_wert) * 0.45
	RenderingServer.global_shader_parameter_set("wolkenschatten", 0.0 if karte_offen else wolkenschatten_wert)


static func karte_setzen(offen: bool) -> void:
	if offen == karte_offen:
		return
	karte_offen = offen
	_wolkenschatten_setzen()
