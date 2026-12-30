class_name Nahlaub
extends Node3D
## AP157 (V76, Vorschlag Claude): echte Blaetter an Hecken und Bueschen in Kameranaehe. Die Welt meldet beim Bau jede
## Hecke und jeden Busch an (die bisherige Form bleibt als Kern stehen); zwei MultiMeshes folgen der Kamera und legen
## Blattbueschel (Atlas der Baeume, AP149) um alles im Umkreis. Kostet zwei Zeichenaufrufe.

const ZELLE := 16.0
const RADIUS := 34.0
const SCHRITT := 4.0  ## neu fuellen, wenn die Kamera so weit gefahren ist
const HOECHSTENS := [700, 500]  ## Heckenstuecke, Buesche

var _orte: Array = [{}, {}]  ## je Art: Zelle -> [[Transform3D, Color]]
var _mm: Array = []
var _zuletzt := Vector3(INF, 0, INF)


## Heckenstueck als Quader (Basis = Laenge, Hoehe, Tiefe; Ursprung Mitte); lange Stuecke in rund 1 m geteilt.
func hecke(lage: Transform3D, farbe: Color) -> void:
	var n := maxi(1, roundi(lage.basis.x.length()))
	for i in n:
		var teil := Transform3D(Basis(lage.basis.x / n, lage.basis.y, lage.basis.z), lage.origin + lage.basis.x * ((i + 0.5) / n - 0.5))
		_dazu(0, teil, farbe)


## Busch mit Fuss im Ursprung, Basis = Groesse (1 = rund 1,2 m breit).
func busch(lage: Transform3D, farbe: Color) -> void:
	_dazu(1, lage, farbe)


func _dazu(art: int, lage: Transform3D, farbe: Color) -> void:
	var z := Vector2i(floori(lage.origin.x / ZELLE), floori(lage.origin.z / ZELLE))
	if not _orte[art].has(z):
		_orte[art][z] = []
	# Farbstich der Daten nur leicht uebernehmen, die Blatt-Fotos sind schon gruen
	var v := clampf(0.4 + farbe.get_luminance() * 1.0, 0.55, 0.85)
	_orte[art][z].append([lage, Color(v, v, v * 0.95)])


func baue() -> Dictionary:
	if not ResourceLoader.exists(Laubwerk.ORDNER + "blaetter.png"):
		return {}
	var formen := [_heckenblaetter(), _buschblaetter()]
	for art in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = formen[art]
		mm.instance_count = HOECHSTENS[art]
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Laubwerk._laubstoff()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 40, 2e5))  # folgt der Kamera
		add_child(mi)
		_mm.append(mm)
	var zahl := [0, 0]
	for art in 2:
		for z in _orte[art]:
			zahl[art] += _orte[art][z].size()
	return {"heckenstuecke": zahl[0], "buesche": zahl[1]}


func _process(_delta: float) -> void:
	var kam := get_viewport().get_camera_3d()
	if kam == null or _mm.is_empty() or kam.global_position.distance_to(_zuletzt) < SCHRITT:
		return
	_zuletzt = kam.global_position
	fuelle(_zuletzt)


func fuelle(mitte: Vector3) -> void:
	var m := Vector2(mitte.x, mitte.z)
	var k := int(ceil(RADIUS / ZELLE))
	var c := Vector2i(floori(m.x / ZELLE), floori(m.y / ZELLE))
	var zellen: Array = []  # naechste zuerst: wird die Hoechstzahl erreicht, fehlt nur das Ferne
	for dx in range(-k, k + 1):
		for dz in range(-k, k + 1):
			zellen.append(Vector2i(dx, dz))
	zellen.sort_custom(func(p, q): return p.length_squared() < q.length_squared())
	for art in _mm.size():
		var mm: MultiMesh = _mm[art]
		var n := 0
		for z in zellen:
			for e in _orte[art].get(c + z, []):
				var lage: Transform3D = e[0]
				if n >= HOECHSTENS[art] or Vector2(lage.origin.x, lage.origin.z).distance_squared_to(m) > RADIUS * RADIUS:
					continue
				mm.set_instance_transform(n, lage)
				mm.set_instance_color(n, e[1])
				n += 1
		mm.visible_instance_count = n


## Blaetter auf Oberseite, Laengsseiten und Enden eines Einheitswuerfels, leicht vorstehend.
static func _heckenblaetter() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1571
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# [Normale, u, v, Anzahl u, Anzahl v]
	for f in [[Vector3.UP, Vector3.RIGHT, Vector3.BACK, 5, 2], [Vector3.BACK, Vector3.RIGHT, Vector3.UP, 5, 5],
			[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP, 5, 5], [Vector3.RIGHT, Vector3.BACK, Vector3.UP, 2, 3],
			[Vector3.LEFT, Vector3.BACK, Vector3.UP, 2, 3]]:
		for i in int(f[3]):
			for k in int(f[4]):
				var a := (i + rng.randf()) / float(f[3]) - 0.5
				var b := (k + rng.randf()) / float(f[4]) - 0.5
				var p: Vector3 = f[0] * (0.5 + rng.randf_range(-0.02, 0.07)) + f[1] * a + f[2] * b
				var blick: Vector3 = (f[0] + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.4, 0.8), rng.randf_range(-0.7, 0.7))).normalized()
				var g := rng.randf_range(0.22, 0.32)
				var hell := lerpf(0.55, 1.05, clampf(p.y + 0.55, 0.0, 1.0)) * rng.randf_range(0.85, 1.1)
				Laubwerk._flaeche(st, p, blick, rng.randf() * TAU, g, g, 1 if rng.randf() < 0.65 else 0, Vector3(0, -0.2, 0), hell, rng.randf())
	return st.commit()


static func _buschblaetter() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1572
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zahl := 90
	for i in zahl:
		var y := 1.0 - 2.0 * (i + 0.5) / zahl
		var w := i * 2.39996
		var r := Vector3(cos(w) * sqrt(1.0 - y * y), y, sin(w) * sqrt(1.0 - y * y))
		var p := Vector3(0, 0.45, 0) + r * Vector3(0.62, 0.48, 0.58) * rng.randf_range(0.75, 1.08)
		if p.y < 0.03:
			p.y = rng.randf_range(0.05, 0.2)
		var blick := (r + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.2, 0.8), rng.randf_range(-0.6, 0.6))).normalized()
		var g := rng.randf_range(0.22, 0.34)
		Laubwerk._flaeche(st, p, blick, rng.randf() * TAU, g, g, [0, 2, 1][i % 3], Vector3(0, 0.25, 0),
			lerpf(0.55, 1.1, clampf(p.y, 0.0, 1.0)), rng.randf())
	return st.commit()
