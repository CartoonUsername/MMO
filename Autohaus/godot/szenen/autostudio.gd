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
	if OS.get_cmdline_user_args().has("--zustand"):
		_zustandsreihen()
		var ziel_z := _argument("--auto-bilder")
		if ziel_z != "":
			_zustandsbilder.call_deferred(ziel_z)
		return
	if OS.get_cmdline_user_args().has("--modelle"):
		pm.size = Vector2(160, 420)
		boden.position = Vector3(0, 0, -170)
		_modellreihen()
		var ziel := _argument("--auto-bilder")
		if ziel != "":
			_modellbilder.call_deferred(ziel)
		return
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


## AP113: alle Katalogmodelle nach Bauplan, je Marke nach Baujahr, fuenf je Reihe (eine Reihe je Bild).
## Start: autostudio.tscn -- --modelle --auto-bilder <ordner>
const REIHE := 5
const REIHE_ABSTAND := 22.0
const AUTO_ABSTAND := 4.6
var _reihen: Array = []  # [name, z, autos]


func _modellreihen() -> void:
	var nach_marke := {}
	for t in FahrzeugFormen.aus_daten():
		if not nach_marke.has(t["marke"]):
			nach_marke[t["marke"]] = []
		nach_marke[t["marke"]].append(t)
	var marken := nach_marke.keys()
	marken.sort()
	var z := 0.0
	var i := 0
	var dreiecke: Array = []
	for marke in marken:
		var liste: Array = nach_marke[marke]
		liste.sort_custom(func(a, b): return int(a["baujahr"]) < int(b["baujahr"]) or (a["baujahr"] == b["baujahr"] and str(a["modell"]) < str(b["modell"])))
		for start in range(0, liste.size(), REIHE):
			var teil: Array = liste.slice(start, start + REIHE)
			var autos: Array = []
			for j in teil.size():
				var t: Dictionary = teil[j]
				var fname: String = FARBEN[i % FARBEN.size()]
				var m := FahrzeugModell.baue(t, Daten.farbe(fname), {"schmutz": 0.05, "glanz": 0.85})
				dreiecke.append(_dreiecke(m))
				FahrzeugModell.backe(m)
				m.position = Vector3((j - (REIHE - 1) * 0.5) * AUTO_ABSTAND, 0, z)
				m.rotation_degrees = Vector3(0, 214, 0)  # Front schraeg zur Kamera
				m.name = str(t["modell"])
				add_child(m)
				autos.append(m)
				i += 1
			_reihen.append(["studio-modelle-%02d-%s" % [_reihen.size() + 1, marke], z, autos])
			z -= REIHE_ABSTAND
	dreiecke.sort()
	print("STUDIO-MODELLE modelle=%d reihen=%d dreiecke_min=%d median=%d max=%d" % [i, _reihen.size(),
		dreiecke[0], dreiecke[dreiecke.size() / 2], dreiecke[-1]])


static func _dreiecke(n: Node) -> int:
	var s := 0
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m: Mesh = (n as MeshInstance3D).mesh
		for f in m.get_surface_count():
			var a := m.surface_get_arrays(f)
			var idx = a[Mesh.ARRAY_INDEX]
			s += (idx.size() if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	for k in n.get_children():
		s += _dreiecke(k)
	return s


func _modellbilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var kamera := Camera3D.new()
	kamera.fov = 40
	add_child(kamera)
	kamera.current = true
	for r in _reihen:
		var z: float = r[1]
		for andere in _reihen:  # nur die eigene Reihe zeigen, damit nichts dahinter stoert
			for m in andere[2]:
				(m as Node3D).visible = andere == r
		kamera.look_at_from_position(Vector3(0.6, 4.2, z + 19.0), Vector3(0.3, 0.6, z))
		for f in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ordner.path_join(str(r[0]) + ".png"))
		print("Bild: " + str(r[0]))
	print("STUDIO-FERTIG")
	get_tree().quit()


## AP114: Zustandsstufen 1 bis 5 (Lack, Karosserie, Reifen) an zwei Modellen, dahinter das Bild vor AP114
## (fest Schmutz 0,15 und Glanz 0,6). Start: autostudio.tscn -- --zustand --auto-bilder <ordner>
const ZUSTAND_ALTER := [2.0, 5.0, 10.0, 15.0, 22.0]


func _zustandsreihen() -> void:
	var zd := FahrzeugZustand.daten()
	var plaene := {}
	for t in FahrzeugFormen.aus_daten():
		plaene[t["modell"]] = t
	var reihen := [["vorlander_kurant", "silber", 0.0, true], ["mirell_velmara", "rot", -7.0, true], ["mirell_velmara", "rot", -14.0, false]]
	for r in reihen:
		var plan: Dictionary = plaene.get(r[0], FahrzeugFormen.aus_daten()[0])
		for stufe in range(1, 6):
			var o := FahrzeugZustand.aus_stufe(zd, stufe, ZUSTAND_ALTER[stufe - 1], stufe * 101)
			var bau := FahrzeugZustand.baudaten(o) if r[3] else {"schmutz": 0.15, "glanz": 0.6}
			var m := FahrzeugModell.baue(plan, Daten.farbe(str(r[1])), bau)
			FahrzeugModell.backe(m)
			if r[3]:
				FahrzeugZustand.anwenden(m, o)
			m.position = Vector3((stufe - 3) * 4.4, 0, float(r[2]))
			m.rotation_degrees = Vector3(0, 236, 0)  # Fahrerseite und Front zur Kamera
			m.name = "Stufe_%d_%s" % [stufe, "neu" if r[3] else "vorher"]
			add_child(m)


func _zustandsbilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var kamera := Camera3D.new()
	kamera.fov = 40
	add_child(kamera)
	kamera.current = true
	for blick in [["zustand-1-reihen", Vector3(0.0, 6.0, 15.0), Vector3(0, 0.2, -6.0)],
			["zustand-2-nah-stufe4", Vector3(3.8, 1.2, 4.2), Vector3(4.4, 0.6, 0.0)],
			["zustand-3-nah-stufe5", Vector3(8.4, 1.1, 3.8), Vector3(8.8, 0.55, 0.0)],
			["zustand-4-rot-nah", Vector3(5.0, 1.6, -2.6), Vector3(6.6, 0.7, -7.0)],
			["zustand-5-aus-40m", Vector3(4.0, 3.5, 40.0), Vector3(0, 0.6, -2.0)]]:
		kamera.look_at_from_position(blick[1], blick[2])
		for f in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ordner.path_join(blick[0] + ".png"))
		print("Bild: " + blick[0])
	print("STUDIO-FERTIG")
	get_tree().quit()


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
