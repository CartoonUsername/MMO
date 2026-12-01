extends Node3D
## Autostudio (Pruefszene fuer die Fahrzeugoptik, 2026-12-01): alle Bauformen nebeneinander im Licht der Welt,
## dazu Nahaufnahmen. Start: autostudio.tscn -- --auto-bilder <ordner>. Nur Ansicht, kein Spielstand.

const FARBEN := ["rot", "silber", "dunkelblau", "weiss", "schwarz", "gruen", "gelb", "grau", "blau", "braun"]


func _ready() -> void:
	Licht.baue(self)
	var boden := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 120)
	boden.mesh = pm
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://shader/boden.gdshader")
	bm.set_shader_parameter("farbe", Color(0.40, 0.41, 0.43))
	bm.set_shader_parameter("trocken", 0.0)
	boden.material_override = bm
	add_child(boden)
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var farben: Dictionary = Daten.fahrzeuge.get("lackfarben", {})
	var namen := typen.keys()
	var x := -float(namen.size() - 1) * 1.6
	var i := 0
	for n in namen:
		var fname: String = FARBEN[i % FARBEN.size()]
		var farbe: Color = Daten.farbe(fname) if farben.has(fname) else Color.from_hsv(float(i) / namen.size(), 0.6, 0.7)
		var m := FahrzeugModell.baue(typen[n], farbe, {"schmutz": 0.05, "glanz": 0.85})
		if OS.get_cmdline_user_args().has("--gebacken"):
			FahrzeugModell.backe(m)  # wie Verkehr und Hof
		m.position = Vector3(x, 0, 0)
		m.rotation_degrees = Vector3(0, 215 if i % 2 == 0 else 145, 0)  # abwechselnd Front und Heck zur Kamera
		add_child(m)
		x += 3.2
		i += 1
	var ordner := _argument("--auto-bilder")
	if ordner != "":
		_bilder.call_deferred(ordner)


func _argument(name: String) -> String:
	var a := OS.get_cmdline_user_args()
	for k in a.size():
		if a[k] == name and k + 1 < a.size():
			return a[k + 1]
	return ""


func _bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var kamera := Camera3D.new()
	kamera.fov = 50
	add_child(kamera)
	kamera.current = true
	for blick in [["studio-1-reihe", Vector3(0, 6.5, 17), Vector3(0, 0.6, 0)],
			["studio-2-nah", Vector3(-6.0, 1.5, 4.6), Vector3(-9.6, 0.7, 0)],
			["studio-3-nah", Vector3(3.2, 1.3, 4.2), Vector3(0.0, 0.7, 0)]]:
		kamera.look_at_from_position(blick[1], blick[2])
		for f in 10:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ordner.path_join(blick[0] + ".png"))
		print("Bild: " + blick[0])
	print("STUDIO-FERTIG")
	get_tree().quit()
