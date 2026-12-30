class_name Laubwerk
extends RefCounted
## AP149 (Vorschlag Claude, V67): Nahform der Baeume aus Stamm, Aesten und vielen kleinen Flaechen mit echten
## Blattbuescheln (godot/assets/laub/, CC0 von ambientCG) statt der kantigen Klumpen aus Meshy. Das Netz wird in die
## Huellbox der alten Form gebaut, damit Lagen und Massstaebe der Welt weiter stimmen. Flaeche 0 Rinde, 1 Laub.

const ORDNER := "res://assets/laub/"
const SHADER := preload("res://shader/laub.gdshader")
## Id des ersetzten Meshy-Teils -> [Wuchsform, Feld im Atlas (0 Linde, 1 Ahorn, 2 Birke, 3 Nadel)]
const ARTEN := {"baum_probe": ["rund", 0], "baum_breit": ["breit", 1], "baum_birke": ["birke", 2],
	"baum_linde": ["rund", 0], "baum_fichte": ["fichte", 3], "baum_kiefer": ["kiefer", 3]}  # text-ok: Ids
## Wuchsform -> [Stammradius, Kronenmitte, halbe Kronenbreite, halbe Kronenhoehe, Bueschel, Bueschelgroesse, Rinde]
## Masse als Anteil der Baumhoehe (Radius, Mitte, Hoehe) bzw. der Kronenbreite (Breite, Groesse).
const FORMEN := {
	"rund": [0.042, 0.64, 1.00, 0.33, 190, 0.46, Color(0.40, 0.32, 0.25)],
	"breit": [0.052, 0.60, 1.05, 0.30, 200, 0.44, Color(0.37, 0.30, 0.24)],
	"birke": [0.028, 0.65, 0.98, 0.34, 150, 0.50, Color(0.95, 0.94, 0.90)],
	"fichte": [0.030, 0.55, 1.00, 0.45, 0, 1.0, Color(0.34, 0.26, 0.19)],
	"kiefer": [0.032, 0.79, 1.10, 0.20, 130, 0.50, Color(0.36, 0.23, 0.16)],
}

static var _laub: ShaderMaterial
static var _rinde: StandardMaterial3D


## Netz fuer das Teil id in der Huellbox von alt; null, wenn es dafuer kein Laubwerk gibt oder die Texturen fehlen.
static func passend(id: String, alt: Mesh) -> ArrayMesh:
	if not ARTEN.has(id) or not ResourceLoader.exists(ORDNER + "blaetter.png"):
		return null
	var box := alt.get_aabb()
	return baue(ARTEN[id][0], ARTEN[id][1], box.end.y, box.size.x * 0.5, id.hash())


## hoehe und radius in den Einheiten des Netzes (die Welt skaliert je Instanz).
static func baue(form: String, feld: int, hoehe: float, radius: float, saat: int) -> ArrayMesh:
	var f: Array = FORMEN[form]
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var holz := SurfaceTool.new()
	holz.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blatt := SurfaceTool.new()
	blatt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mitte := Vector3(0, hoehe * float(f[1]), 0)
	var halb := Vector3(radius * float(f[2]), hoehe * float(f[3]), radius * float(f[2]))
	var stamm_r: float = hoehe * float(f[0])
	var rinde: Color = f[6]
	if form == "fichte":
		_fichte(holz, blatt, rng, feld, hoehe, radius, stamm_r, rinde)
	else:
		var gabel := Vector3(0, mitte.y - halb.y * (0.8 if form != "kiefer" else 0.3), 0)
		_stamm(holz, Vector3.ZERO, gabel, stamm_r * 1.25, stamm_r * 0.75, rinde, hoehe, form == "birke")
		_stamm(holz, gabel, mitte + Vector3(0, halb.y * 0.5, 0), stamm_r * 0.75, stamm_r * 0.2, rinde, hoehe, form == "birke")
		# Die Krone besteht aus einzelnen Laubballen an Astenden: unregelmaessiger Umriss mit Luecken statt einer Kugel
		var n: int = f[4]
		var groesse: float = radius * float(f[5])
		var ballen: Array = []
		var zahl := 9
		for i in zahl:
			var y := 1.0 - 2.0 * (i + 0.5) / zahl
			var w := i * 2.39996 + rng.randf_range(-0.4, 0.4)
			var r := Vector3(cos(w) * sqrt(1.0 - y * y), y, sin(w) * sqrt(1.0 - y * y))
			ballen.append(mitte + r * halb * rng.randf_range(0.55, 0.92))
		ballen.append(mitte + Vector3(0, halb.y * 0.25, 0))
		for q: Vector3 in ballen:  # je Ballen ein Ast
			_stamm(holz, gabel.lerp(mitte, rng.randf() * 0.5), q, stamm_r * 0.42, stamm_r * 0.08, rinde, hoehe, false)
		for i in n:
			var q: Vector3 = ballen[i % ballen.size()]
			var r := Vector3(rng.randfn(0.0, 1.0), rng.randfn(0.0, 1.0), rng.randfn(0.0, 1.0)).normalized()
			var p := q + r * halb * rng.randf_range(0.12, 0.42)
			var aussen := ((p - mitte) / halb).limit_length(1.0)
			var blick := (aussen + Vector3(rng.randfn(0.0, 0.7), rng.randfn(0.0, 0.7), rng.randfn(0.0, 0.7))).normalized()
			var hell := (0.55 + 0.5 * clampf(aussen.y * 0.5 + 0.55, 0.0, 1.0)) * (0.75 + 0.25 * aussen.length())
			var g: float = groesse * rng.randf_range(0.75, 1.15)
			_flaeche(blatt, p, blick, rng.randf() * TAU, g, g, feld, mitte, hell, rng.randf())
	holz.generate_tangents()
	var netz := holz.commit()
	blatt.commit(netz)
	netz.surface_set_material(0, _rindenstoff())
	netz.surface_set_material(1, _laubstoff())
	return netz


## Fichte: durchgehender Stamm, Quirle aus haengenden Zweigflaechen, nach oben kuerzer, dazu eine Spitze.
static func _fichte(holz: SurfaceTool, blatt: SurfaceTool, rng: RandomNumberGenerator, feld: int, hoehe: float,
		radius: float, stamm_r: float, rinde: Color) -> void:
	_stamm(holz, Vector3.ZERO, Vector3(0, hoehe * 0.92, 0), stamm_r, stamm_r * 0.15, rinde, hoehe, false)
	var quirle := 13
	for q in quirle:
		var u := float(q) / (quirle - 1)
		var y := hoehe * lerpf(0.16, 0.90, u)
		var lang := radius * lerpf(1.05, 0.22, u)
		var zweige := 7 if u < 0.7 else 5
		for i in zweige:
			var w := TAU * i / zweige + q * 0.9 + rng.randf_range(-0.2, 0.2)
			var aus := Vector3(cos(w), 0, sin(w))
			var p := Vector3(0, y, 0) + aus * lang * 0.52 - Vector3(0, lang * 0.16, 0)
			var blick := (Vector3.UP * 1.0 + aus * 0.45).normalized()
			_flaeche(blatt, p, blick, rng.randf_range(-0.3, 0.3), lang * 1.25, lang * 1.25, feld, Vector3(0, y - lang, 0),
				0.68 + 0.4 * u + rng.randf_range(-0.08, 0.08), rng.randf())
	for i in 3:  # Spitze
		var w := PI * i / 3.0
		_flaeche(blatt, Vector3(0, hoehe * 0.92, 0), Vector3(cos(w), 0, sin(w)), 0.0, radius * 0.5, hoehe * 0.16, feld,
			Vector3(0, hoehe * 0.8, 0), 1.05, rng.randf())


## Kegelstumpf zwischen zwei Punkten; die Birke bekommt dunkle Querbaender.
static func _stamm(st: SurfaceTool, a: Vector3, b: Vector3, ra: float, rb: float, farbe: Color, hoehe: float, birke: bool) -> void:
	var achse := (b - a).normalized()
	var x := achse.cross(Vector3.FORWARD if absf(achse.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(achse).normalized()
	var seiten := 8 if ra > hoehe * 0.015 else 5
	var stufen := 10 if birke else 2
	for k in stufen:
		var u0 := float(k) / stufen
		var u1 := float(k + 1) / stufen
		var c := farbe * (0.35 if birke and k % 3 == 1 else 1.0)
		c.a = 1.0
		for i in seiten:
			var ecken: Array = []
			for e in [[u0, i], [u1, i], [u1, i + 1], [u0, i + 1]]:
				var w := TAU * float(e[1]) / seiten
				var n := x * cos(w) + z * sin(w)
				ecken.append([a.lerp(b, e[0]) + n * lerpf(ra, rb, e[0]), n,
					Vector2(float(e[1]) / seiten * 2.0, a.lerp(b, e[0]).y / hoehe * 5.0)])
			for j in [0, 1, 2, 0, 2, 3]:
				st.set_color(c)
				st.set_normal(ecken[j][1])
				st.set_uv(ecken[j][2])
				st.add_vertex(ecken[j][0])


## Eine Blattflaeche: Mitte p, Flaechennormale blick, um die Normale gedreht. Die Licht-Normale zeigt aus der Krone.
static func _flaeche(st: SurfaceTool, p: Vector3, blick: Vector3, dreh: float, breit: float, hoch: float, feld: int,
		kern: Vector3, hell: float, zufall: float) -> void:
	var x := blick.cross(Vector3.UP if absf(blick.y) < 0.95 else Vector3.RIGHT).normalized().rotated(blick, dreh)
	var y := x.cross(blick).normalized()
	var uv0 := Vector2(feld % 2, floori(feld / 2.0)) * 0.5
	var ecken: Array = []
	for e in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
		var q: Vector3 = p + x * (e.x * breit * 0.5) + y * (e.y * hoch * 0.5)
		ecken.append([q, ((q - kern).normalized() + Vector3(0, 0.6, 0)).normalized(), uv0 + Vector2(e.x + 1.0, 1.0 - e.y) * 0.25])
	for j in [0, 1, 2, 0, 2, 3]:
		st.set_color(Color(hell, hell, hell, 1.0))
		st.set_normal(ecken[j][1])
		st.set_uv(ecken[j][2])
		st.set_uv2(Vector2(zufall, 0.0))
		st.add_vertex(ecken[j][0])


static func _laubstoff() -> ShaderMaterial:
	if _laub == null:
		_laub = ShaderMaterial.new()
		_laub.shader = SHADER
		_laub.set_shader_parameter("blaetter", load(ORDNER + "blaetter.png"))  # text-ok: Uniform und Dateiname
	return _laub


static func _rindenstoff() -> StandardMaterial3D:
	if _rinde == null:
		_rinde = StandardMaterial3D.new()
		_rinde.albedo_texture = load(ORDNER + "rinde.jpg")  # text-ok: Dateiname
		_rinde.vertex_color_use_as_albedo = true
		_rinde.normal_enabled = true
		_rinde.normal_texture = load(ORDNER + "rinde_normal.jpg")  # text-ok: Dateiname
		_rinde.roughness = 0.95
	return _rinde
