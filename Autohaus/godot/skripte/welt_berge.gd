class_name WeltBerge
extends RefCounted
## AP144 (Vorschlag Claude 2026-12-29, Inhaber: „Silhouette bauen“): ferne Bergkette rund um die flache Region Grauthal.
## Zwei gestaffelte Kamm-Reihen aus einem einzigen Netz (ein Zeichenaufruf, rund 1.400 Dreiecke), ohne Fremddaten und
## ohne Plugin: die Kammlinie ist eine Summe ganzzahliger Sinusschwingungen mit festen Phasen (schliesst sich nahtlos,
## immer gleich). Der Nebel der Umgebung ist fuer die Kette aus (er bleicht sie sonst ganz aus), die Dunstfarbe steckt in den Daten: die hintere Reihe ist heller, blauer und hoeher.
## Zahlen in weltkarte.berge. Nur Darstellung, keine Spielregel, keine Kollision.

const KULISSE_EBENE := 1 << 9  # Ebene 10: Kulisse, die Kartenkamera blendet sie aus (wie die Huegel)


static var _stoff: StandardMaterial3D  ## AP150: die Kette ist unbeleuchtet, Abend und Nacht toenen sie hier


## Tageslicht der Kette (Licht.tageszeit): weiss am Tag, warm am Abend, dunkelblau in der Nacht.
static func toenen(farbe: Color) -> void:
	if _stoff != null:
		_stoff.albedo_color = farbe


## Baut die Kette und gibt die Zahl der Dreiecke zurueck (0, wenn weltkarte.berge fehlt).
static func baue(eltern: Node3D, karte: Dictionary) -> int:
	var d: Dictionary = karte.get("berge", {})
	if d.is_empty():
		return 0
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var mitte := Vector2((mn[0] + mx[0]) * 0.5, (mn[1] + mx[1]) * 0.5)
	var halb := Vector2((mx[0] - mn[0]) * 0.5, (mx[1] - mn[1]) * 0.5)
	var n := int(d["segmente"])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(d["seed"])
	var phasen: Array = []
	for i in 5:
		phasen.append(rng.randf() * TAU)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dreiecke := 0
	for reihe in d["reihen"]:
		var abstand := float(reihe["abstand_m"])
		var h_min := float(reihe["hoehe_min_m"])
		var h_max := float(reihe["hoehe_max_m"])
		var versatz := float(reihe["phasenversatz"])
		var fuss := Color(reihe["farbe_fuss"][0], reihe["farbe_fuss"][1], reihe["farbe_fuss"][2])
		var kamm := Color(reihe["farbe_kamm"][0], reihe["farbe_kamm"][1], reihe["farbe_kamm"][2])
		var unten := -float(d["fuss_tiefe_m"])
		var spitzen: Array[Vector3] = []
		var kaempfer: Array[Vector3] = []
		for i in n + 1:
			var w := float(i % n) / n * TAU
			var richtung := Vector2(cos(w), sin(w))
			var s := minf(halb.x / maxf(0.001, absf(richtung.x)), halb.y / maxf(0.001, absf(richtung.y)))
			var p := mitte + richtung * (s + abstand)
			var v := _kammwert(w + versatz, phasen)
			var h := lerpf(h_min, h_max, pow(v, float(d["schaerfe"])))
			spitzen.append(Vector3(p.x, h, p.y))
			kaempfer.append(Vector3(p.x, unten, p.y))
		for i in n:
			var a0 := kaempfer[i]
			var a1 := kaempfer[i + 1]
			var b0 := spitzen[i]
			var b1 := spitzen[i + 1]
			# Normale: nach oben und zur Mitte der Region, damit die Sonne die Hang-Seite hell macht
			var nach_innen := Vector3(mitte.x - a0.x, 0.0, mitte.y - a0.z).normalized()
			var nrm := (Vector3.UP * 0.6 + nach_innen * 0.8).normalized()
			_dreieck(st, a0, b0, a1, fuss, kamm, nrm)
			_dreieck(st, a1, b0, b1, fuss, kamm, nrm)
			dreiecke += 2
	var mi := MeshInstance3D.new()
	mi.name = "Bergkette"  # text-ok: Knotenname
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # sonst ist die Kette gegen die Abendsonne fast schwarz
	mat.disable_fog = true  # Nebel auf 3 bis 4 km schluckt jede Farbe; die Dunstfarbe steckt deshalb in den Daten
	mi.material_override = mat
	_stoff = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = KULISSE_EBENE
	mi.extra_cull_margin = 2000.0  # das Netz ist riesig, die Sichtpruefung soll es nicht zu frueh verwerfen
	eltern.add_child(mi)
	return dreiecke


## Kammhoehe 0..1 an einem Winkel: ganzzahlige Harmonische (3, 7, 13, 29, 61) schliessen sich nahtlos.
static func _kammwert(w: float, phasen: Array) -> float:
	var s := 0.55 * sin(3.0 * w + phasen[0]) + 0.30 * sin(7.0 * w + phasen[1]) + 0.20 * sin(13.0 * w + phasen[2]) \
		+ 0.12 * sin(29.0 * w + phasen[3]) + 0.07 * sin(61.0 * w + phasen[4])
	return clampf(0.5 + 0.5 * s / 1.24, 0.0, 1.0)  # 1,24 = Summe der Anteile, sonst flach gekappte Kuppen (AP163)


static func _dreieck(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, fuss: Color, kamm: Color, nrm: Vector3) -> void:
	for ecke in [a, b, c]:
		st.set_color(fuss if ecke.y <= 0.0 else kamm.lerp(fuss, clampf(1.0 - ecke.y / 400.0, 0.0, 0.7)))
		st.set_normal(nrm)
		st.add_vertex(ecke)
