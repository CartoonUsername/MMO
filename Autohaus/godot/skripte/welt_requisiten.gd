class_name WeltRequisiten
extends RefCounted
## Meshes fuer die Kleinteile der Welt (Kap. 05b, Runde 1, AP63; Vorschlag Claude 2026-12-01). Jedes Mesh traegt seine
## Farben als Vertexfarbe, damit eine Objektart mit einem Material und einem Zeichenaufruf auskommt (MultiMesh).
## Ausrichtung: -Z zeigt zur Strasse, +Y nach oben, Fuss im Ursprung. Nur Form, keine Spielregel.

const HOLZ := Color(0.45, 0.33, 0.22)
const STAHL := Color(0.22, 0.23, 0.25)
const WEISS := Color(0.90, 0.90, 0.88)


## Teil eines Meshes mit Lage und Farbe in einen SurfaceTool kopieren (Dreiecke, Normalen mitgedreht).
## Mit `kugel_anteil` > 0 wird die Normale zur Richtung vom Punkt `kugel_mitte` hin gemischt (Kugelnormalen fuer Kronen).
static func teil(st: SurfaceTool, form: PrimitiveMesh, lage: Transform3D, farbe: Color, kugel_mitte: Vector3 = Vector3.ZERO,
		kugel_anteil: float = 0.0) -> void:
	var a := form.get_mesh_arrays()
	var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var indizes: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var folge: Array = Array(indizes) if indizes.size() > 0 else range(ecken.size())
	for i in folge:
		st.set_color(farbe)
		var p := lage * ecken[i]
		var nrm := (lage.basis * normalen[i]).normalized()
		if kugel_anteil > 0.0:
			nrm = nrm.lerp((p - kugel_mitte).normalized(), kugel_anteil).normalized()
		st.set_normal(nrm)
		st.add_vertex(p)


static func kiste(st: SurfaceTool, groesse: Vector3, mitte: Vector3, farbe: Color) -> void:
	var b := BoxMesh.new()
	b.size = groesse
	teil(st, b, Transform3D(Basis(), mitte), farbe)


static func walze(st: SurfaceTool, radius: float, hoehe: float, lage: Transform3D, farbe: Color, segmente: int = 8) -> void:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = hoehe
	c.radial_segments = segmente
	c.rings = 0  # AP156: ein Zwischenring aendert an einer geraden Walze nichts, kostet aber die Haelfte des Mantels
	teil(st, c, lage, farbe)


static func _fertig(st: SurfaceTool) -> ArrayMesh:
	return st.commit()


static func _neu() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Wuerfel 1 x 1 x 1 mit weisser Vertexfarbe (Instanzfarbe gibt den Ton).
static func einheitswuerfel() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3.ONE, Vector3.ZERO, Color.WHITE)
	return _fertig(st)


## AP156: unsichtbarer Schattenwerfer eines Hauses im Einheitswuerfel: Waende etwas eingerueckt (sonst laege das Netz im
## eigenen Schatten), darauf ein Walmdach. 22 Dreiecke statt rund 4.000.
static func haus_huelle() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.84, 0.55, 0.84), Vector3(0, -0.225, 0), Color.WHITE)
	var unten: Array = [Vector3(-0.46, 0.05, -0.46), Vector3(0.46, 0.05, -0.46), Vector3(0.46, 0.05, 0.46), Vector3(-0.46, 0.05, 0.46)]
	var oben: Array = [Vector3(-0.12, 0.4, -0.12), Vector3(0.12, 0.4, -0.12), Vector3(0.12, 0.4, 0.12), Vector3(-0.12, 0.4, 0.12)]
	var flaechen: Array = [[oben[0], oben[1], oben[2], oben[3]]]
	for i in 4:
		flaechen.append([unten[i], unten[(i + 1) % 4], oben[(i + 1) % 4], oben[i]])
	for f in flaechen:
		var normale: Vector3 = (f[2] - f[0]).cross(f[1] - f[0]).normalized()
		if normale.dot(f[0] + f[2]) < 0.0:
			normale = -normale
		# im Uhrzeigersinn von aussen = Vorderseite
		var reihe := [0, 1, 2, 0, 2, 3] if (f[1] - f[0]).cross(f[2] - f[0]).dot(normale) < 0.0 else [0, 2, 1, 0, 3, 2]
		for v in reihe:
			st.set_color(Color.WHITE)
			st.set_normal(normale)
			st.add_vertex(f[v])
	return _fertig(st)


## AP174: Garage oder Schuppen im Einheitswuerfel (Mitte im Ursprung): Waende, dunkleres Flachdach mit Rand und ein Tor
## auf der Strassenseite (+X). Die Farbe je Haus kommt aus der Instanz.
static func nebengebaeude() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.98, 0.94, 0.98), Vector3(0, -0.03, 0), Color.WHITE)
	kiste(st, Vector3(1.0, 0.06, 1.0), Vector3(0, 0.47, 0), Color(0.34, 0.34, 0.36))
	kiste(st, Vector3(0.02, 0.72, 0.7), Vector3(0.49, -0.14, 0), Color(0.62, 0.62, 0.64))
	return _fertig(st)


## Satteldach: Prisma, Grundflaeche 1 x 1 bei y = 0, First entlang X in Hoehe 1. Giebel in Hellgrau, Flaechen weiss.
static func satteldach() -> ArrayMesh:
	var st := _neu()
	var a := Vector3(-0.5, 0, -0.5)
	var b := Vector3(0.5, 0, -0.5)
	var c := Vector3(0.5, 0, 0.5)
	var d := Vector3(-0.5, 0, 0.5)
	var f1 := Vector3(-0.5, 1, 0)
	var f2 := Vector3(0.5, 1, 0)
	for flaeche in [[a, f1, f2, b], [c, f2, f1, d]]:
		var n: Vector3 = (flaeche[1] - flaeche[0]).cross(flaeche[3] - flaeche[0]).normalized()
		# im Uhrzeigersinn von aussen (Godot-Vorderseite); vorher umgekehrt, man sah von aussen ins Dach (AP103)
		for v in [flaeche[0], flaeche[2], flaeche[1], flaeche[0], flaeche[3], flaeche[2]]:
			st.set_color(Color.WHITE)
			st.set_normal(n)
			st.add_vertex(v)
	for giebel in [[a, d, f1], [b, f2, c]]:
		var n: Vector3 = (giebel[1] - giebel[0]).cross(giebel[2] - giebel[0]).normalized()
		for v in [giebel[0], giebel[2], giebel[1]]:
			st.set_color(Color(0.62, 0.60, 0.56))  # Giebel heller als die Ziegel
			st.set_normal(n)
			st.add_vertex(v)
	return _fertig(st)


# ------------------------------------------------------------------ Runde 12 (AP103; Vorschlag Claude 2026-12-03)
## Vieleck als Faecher in den SurfaceTool. Ecken gegen den Uhrzeigersinn von aussen gesehen angeben (die Normale
## (e1 - e0) x (e2 - e0) zeigt nach aussen); geschrieben wird im Uhrzeigersinn, denn Godot zeigt nur Dreiecke, die von
## vorn im Uhrzeigersinn liegen (sonst sieht man von aussen ins Dach hinein, AP103).
static func _flaeche(st: SurfaceTool, ecken: Array, farbe: Color) -> void:
	var n: Vector3 = (ecken[1] - ecken[0]).cross(ecken[2] - ecken[0]).normalized()
	for i in range(1, ecken.size() - 1):
		for v in [ecken[0], ecken[i + 1], ecken[i]]:
			st.set_color(farbe)
			st.set_normal(n)
			st.add_vertex(v)


## Dreieck von beiden Seiten sichtbar (duenne Flaechen wie Segel oder Fluegel): je Seite eine Flaeche mit eigener Normale.
static func _doppelseitig(st: SurfaceTool, ecken: Array, farbe: Color) -> void:
	_flaeche(st, ecken, farbe)
	_flaeche(st, [ecken[0], ecken[2], ecken[1]], farbe)


## AP178: Prisma im Einheitswuerfel ueber einem Vieleck (Punkte gegen den Uhrzeigersinn von oben, x und z in -0,5..0,5),
## flache Seiten und Deckel: Turmschaefte mit gefasten Ecken und runde Tuerme.
static func prisma(punkte: Array) -> ArrayMesh:
	var st := _neu()
	var deckel: Array = []
	for i in punkte.size():
		var p: Vector2 = punkte[i]
		var q: Vector2 = punkte[(i + 1) % punkte.size()]
		_flaeche(st, [Vector3(p.x, -0.5, p.y), Vector3(q.x, -0.5, q.y), Vector3(q.x, 0.5, q.y), Vector3(p.x, 0.5, p.y)], Color.WHITE)
		deckel.append(Vector3(p.x, 0.5, p.y))
	_flaeche(st, deckel, Color.WHITE)
	return _fertig(st)


static func turm_fase(fase: float = 0.18) -> ArrayMesh:
	var a := 0.5 - fase
	return prisma([Vector2(0.5, a), Vector2(0.5, -a), Vector2(a, -0.5), Vector2(-a, -0.5), Vector2(-0.5, -a), Vector2(-0.5, a),
		Vector2(-a, 0.5), Vector2(a, 0.5)])


static func turm_rund(seiten: int = 16) -> ArrayMesh:
	var punkte: Array = []
	for i in seiten:
		var w := TAU * i / seiten
		punkte.append(Vector2(cos(w), -sin(w)) * 0.5)
	return prisma(punkte)


## Walmdach: Grundflaeche 1 x 1 bei y = 0, First entlang X von -0,25 bis 0,25 in Hoehe 1; vier geneigte Flaechen,
## keine Giebel (Oberdorne, Seegrund).
static func walmdach() -> ArrayMesh:
	var st := _neu()
	var a := Vector3(-0.5, 0, -0.5)
	var b := Vector3(0.5, 0, -0.5)
	var c := Vector3(0.5, 0, 0.5)
	var d := Vector3(-0.5, 0, 0.5)
	var f1 := Vector3(-0.25, 1, 0)
	var f2 := Vector3(0.25, 1, 0)
	_flaeche(st, [a, f1, f2, b], Color.WHITE)
	_flaeche(st, [c, f2, f1, d], Color.WHITE)
	_flaeche(st, [d, f1, a], Color.WHITE)
	_flaeche(st, [b, f2, c], Color.WHITE)
	return _fertig(st)


## Mansarddach: unten steile Flaechen bis 0,65 Hoehe (um 0,4 eingerueckt), darueber ein flaches Satteldach mit grauen
## Giebeln; Grundflaeche 1 x 1, First entlang X in Hoehe 1 (Mitte, Villen in Seegrund).
static func mansarddach() -> ArrayMesh:
	var st := _neu()
	var a := Vector3(-0.5, 0, -0.5)
	var b := Vector3(0.5, 0, -0.5)
	var c := Vector3(0.5, 0, 0.5)
	var d := Vector3(-0.5, 0, 0.5)
	var k := 0.5 - 0.4 * 0.5  # Einrueckung der Knickkante zur Mitte hin
	var ka := Vector3(-0.5, 0.65, -k)
	var kb := Vector3(0.5, 0.65, -k)
	var kc := Vector3(0.5, 0.65, k)
	var kd := Vector3(-0.5, 0.65, k)
	var f1 := Vector3(-0.5, 1, 0)
	var f2 := Vector3(0.5, 1, 0)
	var giebel := Color(0.62, 0.60, 0.56)
	_flaeche(st, [a, ka, kb, b], Color.WHITE)
	_flaeche(st, [c, kc, kd, d], Color.WHITE)
	_flaeche(st, [ka, f1, f2, kb], Color.WHITE)
	_flaeche(st, [kc, f2, f1, kd], Color.WHITE)
	_flaeche(st, [a, d, kd, f1, ka], giebel)
	_flaeche(st, [b, kb, f2, kc, c], giebel)
	return _fertig(st)


## Gaube (Dachfenster): Koerper mit zinkgrauen Wangen und weiss gerahmtem Fenster nach -Z, 1,5 m breit, 1,0 m hoch,
## 1,6 m tief; Fuss im Ursprung. Das Fenster leuchtet abends schwach (Alpha < 1 im Requisiten-Shader). Das Dach darueber
## ist ein eigenes Mesh (gaube_dach), damit es mit dem Ziegel-Shader in der Farbe des Hausdachs gezeichnet wird; frueher
## hell verputzt mit festem Ziegelrot, von weitem sah das wie ein Klimageraet aus (AP103).
static func gaube() -> ArrayMesh:
	var st := _neu()
	var zink := Color(0.40, 0.41, 0.43)
	kiste(st, Vector3(1.5, 1.0, 1.6), Vector3(0, 0.5, 0.2), zink)
	kiste(st, Vector3(1.04, 0.74, 0.04), Vector3(0, 0.52, -0.6), WEISS)  # Fensterrahmen
	kiste(st, Vector3(0.9, 0.62, 0.05), Vector3(0, 0.52, -0.61), Color(0.20, 0.24, 0.28, 0.6))
	kiste(st, Vector3(1.1, 0.07, 0.1), Vector3(0, 0.15, -0.64), WEISS)  # Sohlbank
	_flaeche(st, [Vector3(-0.75, 1.0, -0.6), Vector3(0, 1.45, -0.6), Vector3(0.75, 1.0, -0.6)], zink)  # Giebeldreieck
	return _fertig(st)


## Dach der Gaube (zu gaube()): zwei Ziegelflaechen mit 10 cm Ueberstand, Vertexfarbe weiss, Farbe aus der Instanz.
static func gaube_dach() -> ArrayMesh:
	var st := _neu()
	var a := Vector3(-0.85, 0.96, -0.68)
	var b := Vector3(0.85, 0.96, -0.68)
	var c := Vector3(0.85, 0.96, 1.0)
	var d := Vector3(-0.85, 0.96, 1.0)
	var f1 := Vector3(0, 1.5, -0.68)
	var f2 := Vector3(0, 1.5, 1.0)
	_flaeche(st, [a, d, f2, f1], Color.WHITE)
	_flaeche(st, [b, f1, f2, c], Color.WHITE)
	return _fertig(st)


## Material fuer alle Requisiten: Albedo aus Vertex- mal Instanzfarbe; Teile mit Alpha < 1 leuchten abends (AP71).
const REQUISIT_SHADER := preload("res://shader/requisit.gdshader")
const LEUCHTE := Color(1.0, 0.92, 0.75, 0.0)  ## Vertexfarbe fuer Leuchtflaechen


static func material(rauheit: float = 0.8) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = REQUISIT_SHADER
	m.set_shader_parameter("rauheit", rauheit)
	var holz := Texturen.welt("holz")
	if not holz.is_empty():
		m.set_shader_parameter("mit_holz", 1.0)
		m.set_shader_parameter("holz_tex", holz["farbe"])
		m.set_shader_parameter("holz_mass", float(holz["mass_m"]))
		var zweit := Texturen.welt("holz", 1)
		m.set_shader_parameter("holz_tex_b", zweit.get("farbe", holz["farbe"]))
		m.set_shader_parameter("holz_mass_b", float(zweit.get("mass_m", holz["mass_m"])))
	return m


## AP157: Metall (Laternen, Masten): verzinkter Stahl statt Mattlack.
static func metallstoff() -> ShaderMaterial:
	var m := material(0.42)
	m.set_shader_parameter("metall", 0.65)
	return m


## Material fuer Ziegeldaecher (AP103): Ziegelreihen, Moos, Schnee und Naesse aus der Weltlage.
const DACH_SHADER := preload("res://shader/dach.gdshader")


static func dach_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = DACH_SHADER
	var s := Texturen.welt("dach")  # AP178
	if not s.is_empty():
		m.set_shader_parameter("mit_foto", 1.0)
		m.set_shader_parameter("tex_dach", s["farbe"])
		m.set_shader_parameter("tex_dach_n", s["normal"])
	return m


## Laterne (AP157 neu): Sockelhuelse, verjuengter Mast, gebogener Ausleger zur Strasse (-Z), Leuchtenkopf mit Glas.
static func laterne() -> ArrayMesh:
	var st := _neu()
	var verzinkt := Color(0.50, 0.52, 0.54)
	var dunkel := Color(0.30, 0.32, 0.34)
	_kegel(st, 0.13, 0.11, 0.55, Vector3(0, 0.275, 0), dunkel)
	kiste(st, Vector3(0.09, 0.3, 0.02), Vector3(0, 0.85, -0.085), dunkel)  # Wartungsklappe
	_kegel(st, 0.085, 0.05, 5.25, Vector3(0, 3.15, 0), verzinkt)
	var bogen := [Vector3(0, 5.72, 0), Vector3(0, 6.0, -0.16), Vector3(0, 6.12, -0.55), Vector3(0, 6.1, -1.05)]
	for i in bogen.size() - 1:
		var von: Vector3 = bogen[i]
		var nach: Vector3 = bogen[i + 1]
		var richtung := (nach - von).normalized()
		balken(st, Vector3(0.06, 0.06, von.distance_to(nach) + 0.04),
			Transform3D(Basis.looking_at(richtung, Vector3.RIGHT), (von + nach) * 0.5), verzinkt)
	var kopf := SphereMesh.new()
	kopf.radial_segments = 8
	kopf.rings = 3
	teil(st, kopf, Transform3D(Basis().scaled(Vector3(0.32, 0.17, 0.64)), Vector3(0, 6.07, -1.3)), dunkel)
	teil(st, kopf, Transform3D(Basis().scaled(Vector3(0.22, 0.09, 0.42)), Vector3(0, 5.99, -1.33)), LEUCHTE)
	return _fertig(st)


## AP176: ferne Laterne, 48 statt rund 240 Dreiecke (Mast, Ausleger, Kopf, Leuchtflaeche).
static func laterne_fern() -> ArrayMesh:
	var st := _neu()
	var verzinkt := Color(0.50, 0.52, 0.54)
	kiste(st, Vector3(0.13, 6.0, 0.13), Vector3(0, 3.0, 0), verzinkt)
	kiste(st, Vector3(0.06, 0.06, 1.1), Vector3(0, 6.08, -0.55), verzinkt)
	kiste(st, Vector3(0.3, 0.13, 0.6), Vector3(0, 6.07, -1.3), Color(0.30, 0.32, 0.34))
	kiste(st, Vector3(0.2, 0.03, 0.4), Vector3(0, 5.99, -1.33), LEUCHTE)
	return _fertig(st)


## AP176: fernes Schilf, drei Halme (36 Dreiecke), etwas dicker als nah, damit die Buschel von weitem gleich dicht wirken.
static func schilf_fern() -> ArrayMesh:
	var st := _neu()
	for i in 3:
		var w := TAU * i / 3.0
		var h := 1.6 + 0.3 * i
		kiste(st, Vector3(0.12, h, 0.12), Vector3(cos(w) * 0.25, h * 0.5, sin(w) * 0.25), Color(0.55, 0.60, 0.32))
	return _fertig(st)


## AP176: Huegelkuppe = obere Haelfte einer Kugel mit Radius 1, dieselben Ecken wie SphereMesh mit 10 Seiten und 5 Ringen
## (alle 30 Grad). Die untere Haelfte steckte immer im Boden.
static func kuppe(seiten: int = 10, baender: int = 3) -> ArrayMesh:
	var st := _neu()
	var punkt := func(i: int, j: int) -> Vector3:
		var v := PI * 0.5 * j / baender
		var u := TAU * i / seiten
		return Vector3(sin(u) * sin(v), cos(v), cos(u) * sin(v))
	for j in range(1, baender + 1):
		for i in range(1, seiten + 1):
			var ecken: Array[Vector3] = [punkt.call(i - 1, j - 1), punkt.call(i, j - 1), punkt.call(i - 1, j),
				punkt.call(i, j - 1), punkt.call(i, j), punkt.call(i - 1, j)]
			for k in range(3 if j == 1 else 0, 6):  # am Scheitel faellt ein Dreieck zusammen
				st.set_normal(ecken[k])
				st.add_vertex(ecken[k])
	return _fertig(st)


static func _kegel(st: SurfaceTool, unten: float, oben: float, hoch: float, mitte: Vector3, farbe: Color) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = unten
	c.top_radius = oben
	c.height = hoch
	c.radial_segments = 8
	c.rings = 0
	teil(st, c, Transform3D(Basis(), mitte), farbe)


## Linde in Baumscheibe (Nr. 21; AP94 neu): Stamm mit Aesten und unregelmaessiger Krone wie die Laubbaeume, 6,8 m.
static func linde() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.4, 0.02, 1.4), Vector3(0, 0.01, 0), Color(0.26, 0.22, 0.18))
	_laubbaum(st, 0, 6.8, 11)
	return _fertig(st)


## AP177: ferne Linde, Stamm und Krone aus zwei groben Ballen (unter 100 Dreiecke), gleiche Hoehe und Laubfarbe wie nah.
static func linde_fern() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.24, 3.4, 0.24), Vector3(0, 1.7, 0), Color(0.30, 0.23, 0.16))
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 6
	ball.rings = 2
	var laub := Color(0.27, 0.40, 0.20)
	teil(st, ball, Transform3D(Basis().scaled(Vector3(2.1, 1.9, 2.1)), Vector3(0, 4.3, 0)), laub)
	teil(st, ball, Transform3D(Basis().scaled(Vector3(1.4, 1.3, 1.4)), Vector3(0.2, 5.6, 0.1)), laub)
	return _fertig(st)


## Laubbaum (AP94; Vorschlag Claude 2026-12-02) in Einheitsgroesse (Hoehe etwa 1, die Welt skaliert je Instanz).
## art 0 rund (Linde, Ahorn), 1 breit (Kastanie, Eiche), 2 schlank (Birke mit heller Rinde).
static func laubbaum(art: int) -> ArrayMesh:
	var st := _neu()
	_laubbaum(st, art, 1.0, 21 + art)
	return _fertig(st)


## Farbe heller oder dunkler, Alpha bleibt 1 (Alpha < 1 heisst im Requisiten-Shader "leuchtet").
static func _ton(c: Color, f: float) -> Color:
	return Color(c.r * f, c.g * f, c.b * f, 1.0)


## Stamm, drei Aeste und eine Krone aus 12 bis 16 Ballen auf einer nach oben betonten Ellipsoidschale, dazu ein
## dunkler Kern gegen Luecken. Vertexfarbe unten und innen dunkler (gebackene Verschattung), Kugelnormalen zur
## Kronenmitte fuer weiches Licht (Recherche R13). Gruen bleibt "Laub" fuer Herbst, Winter und Wind im Shader.
static func _laubbaum(st: SurfaceTool, art: int, m: float, saat: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var birke := art == 2
	var rinde := Color(0.84, 0.83, 0.79) if birke else Color(0.30, 0.23, 0.16)
	var laub := Color(0.36, 0.48, 0.22) if birke else (Color(0.25, 0.38, 0.18) if art == 1 else Color(0.27, 0.40, 0.20))
	var stamm_h: float = [0.46, 0.40, 0.56][art]
	var stamm_r: float = [0.034, 0.042, 0.022][art]
	var mitte := Vector3(0, [0.66, 0.60, 0.68][art], 0)
	var breit: float = [0.32, 0.42, 0.19][art]
	var hoch: float = [0.30, 0.26, 0.33][art]
	var c := CylinderMesh.new()
	c.top_radius = stamm_r * 0.55
	c.bottom_radius = stamm_r
	c.height = stamm_h
	c.radial_segments = 7
	c.rings = 1
	teil(st, c, Transform3D(Basis().scaled(Vector3.ONE * m), Vector3(0, stamm_h * 0.5 * m, 0)), rinde)
	if birke:  # dunkle Querflecken auf der Birkenrinde
		for k in 5:
			kiste(st, Vector3(stamm_r * 2.05, 0.012, stamm_r * 1.2) * m, Vector3(0, (0.08 + k * 0.08) * m, 0), Color(0.18, 0.17, 0.16))
	for i in 3:
		var w := TAU * i / 3.0 + 0.5
		var a := CylinderMesh.new()
		a.top_radius = stamm_r * 0.22
		a.bottom_radius = stamm_r * 0.5
		a.height = 0.26
		a.radial_segments = 5
		a.rings = 1
		var b := Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, 0.75)
		var fuss := Vector3(0, stamm_h * 0.82, 0)
		teil(st, a, Transform3D(b.scaled(Vector3.ONE * m), (fuss + b * Vector3(0, 0.13, 0)) * m), rinde)
	var ball := SphereMesh.new()
	ball.radial_segments = 7  # AP94: 7 x 4 statt 9 x 6, halb so viele Dreiecke (1400 Baeume plus Schatten)
	ball.rings = 4
	teil(st, ball, Transform3D(Basis().scaled(Vector3(breit * 1.55, hoch * 1.5, breit * 1.55) * m), mitte * m), _ton(laub, 0.62), mitte * m, 0.85)
	var n := 16 if birke else 12 + art * 2
	for k in n:
		var u := rng.randf_range(-0.35, 1.0)
		var phi := rng.randf() * TAU
		var s := sqrt(1.0 - u * u)
		var richtung := Vector3(s * cos(phi), u, s * sin(phi))
		var p := mitte + Vector3(richtung.x * breit, richtung.y * hoch, richtung.z * breit) * rng.randf_range(0.6, 0.9)
		var g := rng.randf_range(0.09, 0.14) if birke else rng.randf_range(0.13, 0.21)
		var hell := clampf(0.66 + 0.4 * (richtung.y * 0.5 + 0.5), 0.62, 1.06) * rng.randf_range(0.92, 1.06)
		teil(st, ball, Transform3D(Basis().scaled(Vector3(g * 2.0, g * 1.7, g * 2.0) * m), p * m), _ton(laub, hell), mitte * m, 0.7)


## Bank mit Muelleimer daneben (Nr. 22, 23); Sitzflaeche zur Strasse.
static func bank() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.8, 0.06, 0.45), Vector3(0, 0.45, 0), HOLZ)
	kiste(st, Vector3(1.8, 0.35, 0.05), Vector3(0, 0.75, 0.22), HOLZ)
	for x in [-0.8, 0.8]:
		kiste(st, Vector3(0.06, 0.45, 0.45), Vector3(x, 0.22, 0), STAHL)
		kiste(st, Vector3(0.06, 0.55, 0.05), Vector3(x, 0.7, 0.24), STAHL)
	walze(st, 0.22, 0.8, Transform3D(Basis(), Vector3(1.55, 0.4, 0.05)), Color(0.20, 0.34, 0.24), 10)
	walze(st, 0.23, 0.05, Transform3D(Basis(), Vector3(1.55, 0.82, 0.05)), STAHL, 10)
	return _fertig(st)


## Poller mit weissem Band (Nr. 24).
static func poller() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.1, 0.9, Transform3D(Basis(), Vector3(0, 0.45, 0)), STAHL, 6)  # AP156: 6 statt 8 Seiten, es stehen Hunderte da
	walze(st, 0.102, 0.08, Transform3D(Basis(), Vector3(0, 0.78, 0)), WEISS, 6)
	return _fertig(st)


## Bushaltestelle: Wartehaeuschen (Rueckwand aus Glas, Dach, Bank) und Haltestellenmast (Nr. 7).
static func haltestelle() -> ArrayMesh:
	var st := _neu()
	var glas := Color(0.42, 0.52, 0.58)
	kiste(st, Vector3(3.4, 0.1, 1.7), Vector3(0, 2.5, 0.15), Color(0.30, 0.31, 0.33))
	kiste(st, Vector3(3.2, 2.2, 0.04), Vector3(0, 1.3, 0.85), glas)
	for x in [-1.6, 1.6]:
		kiste(st, Vector3(0.08, 2.45, 0.08), Vector3(x, 1.22, 0.85), STAHL)
		kiste(st, Vector3(0.04, 2.2, 1.2), Vector3(x, 1.3, 0.3), glas)
	kiste(st, Vector3(2.2, 0.06, 0.4), Vector3(0, 0.48, 0.6), HOLZ)
	kiste(st, Vector3(2.6, 0.02, 0.3), Vector3(0, 2.44, 0.4), LEUCHTE)
	walze(st, 0.04, 2.6, Transform3D(Basis(), Vector3(2.3, 1.3, -0.3)), STAHL, 6)
	walze(st, 0.245, 0.02, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(2.3, 2.45, -0.34)), Color(0.55, 0.56, 0.58), 16)
	return _schildflaeche(_fertig(st), Vector3(2.3, 2.45, -0.354), 0.48, 0.48, 2, 16)


const SCHILDER := "res://assets/schilder/schilder.png"  ## tools/baue_schilder.py, 4 x 2 Felder
static var _schild_stoff: StandardMaterial3D


## AP157: flache Schildflaeche (Vorderseite nach -Z) aus Feld `feld` des Atlas an ein fertiges Netz haengen.
## ecken: 4 = Rechteck breit x hoch, mehr = runde Scheibe.
static func _schildflaeche(netz: ArrayMesh, mitte: Vector3, breit: float, hoch: float, feld: int, ecken: int = 4) -> ArrayMesh:
	if netz.get_surface_count() > 0:
		netz.surface_set_material(0, material(0.55))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var punkte: Array = []
	if ecken == 4:
		punkte = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	else:
		for i in ecken:
			var w := TAU * i / ecken
			punkte.append(Vector2(cos(w), sin(w)))
	var zelle := Vector2(feld % 4, feld / 4)
	for i in range(1, punkte.size() - 1):
		for k in [0, i, i + 1]:
			var e: Vector2 = punkte[k]
			st.set_normal(Vector3(0, 0, -1))
			# von -Z gesehen liegt +X links
			st.set_uv((zelle + Vector2(0.5 - e.x * 0.497, 0.5 - e.y * 0.497)) * Vector2(0.25, 0.5))
			st.add_vertex(mitte + Vector3(e.x * breit * 0.5, e.y * hoch * 0.5, 0.0))
	st.generate_tangents()
	netz = st.commit(netz)
	if _schild_stoff == null:
		_schild_stoff = StandardMaterial3D.new()
		_schild_stoff.albedo_texture = Texturen.textur(SCHILDER)
		_schild_stoff.roughness = 0.35  # Reflexfolie
		_schild_stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
		_schild_stoff.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	netz.surface_set_material(netz.get_surface_count() - 1, _schild_stoff)
	return netz


## Ortstafel (Nr. 6; AP157 mit Ortsnamen): zwei Pfosten, gelbe Tafel 1,5 x 1,0 m; ort = Index in WeltBauer.SCHILD_ORTE.
static func ortstafel(ort: int = 0) -> ArrayMesh:
	var st := _neu()
	for x in [-0.55, 0.55]:
		walze(st, 0.04, 2.4, Transform3D(Basis(), Vector3(x, 1.2, 0.05)), Color(0.6, 0.6, 0.62), 6)
	kiste(st, Vector3(1.52, 1.02, 0.025), Vector3(0, 2.0, 0), Color(0.55, 0.56, 0.58))
	return _schildflaeche(_fertig(st), Vector3(0, 2.0, -0.016), 1.5, 1.0, 3 + ort)


## Leitpfosten: weiss mit schwarzem Band (Nr. 5).
static func leitpfosten() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.12, 1.0, 0.1), Vector3(0, 0.5, 0), WEISS)
	kiste(st, Vector3(0.125, 0.25, 0.105), Vector3(0, 0.82, 0), Color(0.08, 0.08, 0.08))
	return _fertig(st)


## Strommast aus Holz mit Querholm und zwei Isolatoren (Nr. 57); Leitungen baut die Welt als Linienzug.
static func strommast() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.13, 9.0, Transform3D(Basis(), Vector3(0, 4.5, 0)), Color(0.36, 0.28, 0.20), 6)
	kiste(st, Vector3(1.8, 0.12, 0.12), Vector3(0, 8.5, 0), Color(0.36, 0.28, 0.20))
	for x in [-0.75, 0.75]:
		walze(st, 0.05, 0.25, Transform3D(Basis(), Vector3(x, 8.7, 0)), Color(0.75, 0.75, 0.72), 6)
	return _fertig(st)


## Fussgaengerueberweg (Nr. 7a; AP157 mit Bildzeichen).
static func schild_fussgaenger() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.035, 2.6, Transform3D(Basis(), Vector3(0, 1.3, 0.05)), Color(0.62, 0.63, 0.65), 8)
	kiste(st, Vector3(0.62, 0.62, 0.025), Vector3(0, 2.3, 0), Color(0.55, 0.56, 0.58))
	return _schildflaeche(_fertig(st), Vector3(0, 2.3, -0.016), 0.6, 0.6, 1)


## Tempo-Schild (Nr. 8; AP157 mit Zahl): runde Tafel mit rotem Rand auf Mast.
static func schild_tempo() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.035, 2.5, Transform3D(Basis(), Vector3(0, 1.25, 0.05)), Color(0.62, 0.63, 0.65), 8)
	walze(st, 0.305, 0.02, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 2.2, 0.004)), Color(0.55, 0.56, 0.58), 20)
	return _schildflaeche(_fertig(st), Vector3(0, 2.2, -0.012), 0.6, 0.6, 0, 20)


## Sheddach (Nr. 38): sechs Zaehne auf der Grundflaeche 1 x 1 (y 0..1), steile Glasflaechen nach -X, schraege
## Dachflaechen in Weiss (Instanzfarbe gibt den Ton). Fuer die alten Drahtziehereien in Walbek.
static func sheddach() -> ArrayMesh:
	var st := _neu()
	var glas := Color(0.32, 0.40, 0.46)
	for i in 6:
		var x0 := -0.5 + float(i) / 6.0
		var x1 := x0 + 1.0 / 6.0
		var a := Vector3(x0, 0, -0.5)
		var b := Vector3(x0, 1, -0.5)
		var c := Vector3(x1, 0, -0.5)
		var a2 := Vector3(x0, 0, 0.5)
		var b2 := Vector3(x0, 1, 0.5)
		var c2 := Vector3(x1, 0, 0.5)
		for f in [[a, a2, b2, b, glas, Vector3(-1, 0, 0)], [b, b2, c2, c, Color.WHITE, Vector3(1, 1.0 / 6.0, 0).normalized()]]:
			for v in [f[0], f[2], f[1], f[0], f[3], f[2]]:  # Uhrzeigersinn von aussen (AP103)
				st.set_color(f[4])
				st.set_normal(f[5])
				st.add_vertex(v)
		for g in [[a, b, c], [a2, c2, b2]]:  # Giebeldreiecke
			for v in [g[0], g[2], g[1]]:
				st.set_color(Color(0.8, 0.8, 0.78))
				st.set_normal(Vector3(0, 0, -1) if g[0] == a else Vector3(0, 0, 1))
				st.add_vertex(v)
	return _fertig(st)


## Seecontainer 12 m (Nr. 40): Rippen an den Seiten, Tueren hinten; Instanzfarbe gibt die Farbe.
static func container() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.44, 2.59, 12.2), Vector3(0, 1.295, 0), Color.WHITE)
	for i in 14:
		var z := -5.7 + i * 0.88
		for x in [-1.235, 1.235]:
			kiste(st, Vector3(0.04, 2.4, 0.12), Vector3(x, 1.3, z), Color(0.82, 0.82, 0.82))
	kiste(st, Vector3(2.3, 2.4, 0.06), Vector3(0, 1.3, 6.12), Color(0.85, 0.85, 0.85))
	kiste(st, Vector3(0.05, 2.4, 0.08), Vector3(0, 1.3, 6.16), Color(0.5, 0.5, 0.5))
	return _fertig(st)


## Container aus der Ferne (AP141): eine einzige Kiste, 12 statt 372 Dreiecke; Farbe wie Rippen und Wand gemittelt.
static func container_fern() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.44, 2.59, 12.2), Vector3(0, 1.295, 0), Color(0.93, 0.93, 0.93))
	return _fertig(st)


## Portalkran am Kai (Nr. 41): vier Beine, Portal, Ausleger uebers Wasser (-Z), Fuehrerhaus.
static func hafenkran() -> ArrayMesh:
	var st := _neu()
	var gelb := Color(0.88, 0.66, 0.16)
	var dunkel := Color(0.20, 0.20, 0.22)
	for x in [-5.0, 5.0]:
		for z in [-4.0, 4.0]:
			kiste(st, Vector3(0.8, 14.0, 0.8), Vector3(x, 7.0, z), gelb)
	for x in [-5.0, 5.0]:
		kiste(st, Vector3(0.9, 1.2, 9.0), Vector3(x, 14.4, 0), gelb)
	kiste(st, Vector3(11.0, 1.2, 0.9), Vector3(0, 14.4, -4.0), gelb)
	kiste(st, Vector3(11.0, 1.2, 0.9), Vector3(0, 14.4, 4.0), gelb)
	kiste(st, Vector3(3.0, 3.0, 4.0), Vector3(0, 16.5, 0), gelb)
	kiste(st, Vector3(2.2, 2.0, 2.4), Vector3(1.4, 16.4, -2.6), Color(0.85, 0.85, 0.82))
	kiste(st, Vector3(2.0, 0.8, 2.2), Vector3(1.4, 16.8, -3.0), Color(0.25, 0.32, 0.38))
	kiste(st, Vector3(1.4, 1.4, 34.0), Vector3(0, 18.0, -12.0), gelb)
	kiste(st, Vector3(0.12, 10.0, 0.12), Vector3(0, 12.5, -24.0), dunkel)  # Seil
	kiste(st, Vector3(2.6, 0.4, 1.4), Vector3(0, 7.4, -24.0), dunkel)  # Haken/Spreader
	kiste(st, Vector3(2.0, 2.0, 5.0), Vector3(0, 18.0, 6.5), Color(0.40, 0.40, 0.42))  # Gegengewicht
	return _fertig(st)


## Palettenstapel mit Gitterbox (Nr. 42).
static func paletten() -> ArrayMesh:
	var st := _neu()
	for i in 4:
		kiste(st, Vector3(1.2, 0.14, 0.8), Vector3(0, 0.07 + i * 0.15, 0), HOLZ)
	kiste(st, Vector3(1.2, 0.9, 0.8), Vector3(1.4, 0.45, 0), Color(0.55, 0.57, 0.58))
	kiste(st, Vector3(1.1, 0.8, 0.7), Vector3(1.4, 0.48, 0), Color(0.62, 0.48, 0.30))
	return _fertig(st)


## Nadelbaum (Nr. 78): Stamm und drei gestaffelte Kegel, 10 m hoch (Lage skaliert); Kugelnormalen fuer weiche Schattierung.
static func nadelbaum() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.2, 3.0, Transform3D(Basis(), Vector3(0, 1.5, 0)), Color(0.30, 0.22, 0.15), 6)
	for k in [[2.0, 2.2, 3.8], [4.4, 1.7, 3.2], [6.6, 1.15, 3.0]]:
		var c := CylinderMesh.new()
		c.top_radius = 0.02
		c.bottom_radius = k[1]
		c.height = k[2]
		c.radial_segments = 9
		c.rings = 1
		teil(st, c, Transform3D(Basis(), Vector3(0, float(k[0]) + float(k[2]) * 0.5, 0)), Color(0.20, 0.32, 0.20), Vector3(0, 4.5, 0), 0.5)
	return _fertig(st)


## Busch (Nr. 80): drei abgeflachte Ballen, etwa 1 m hoch.
static func busch() -> ArrayMesh:
	var st := _neu()
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 5
	for b in [[Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 1.1)], [Vector3(0.45, 0.35, 0.2), Vector3(0.8, 0.7, 0.8)], [Vector3(-0.4, 0.32, -0.25), Vector3(0.85, 0.65, 0.8)]]:
		teil(st, ball, Transform3D(Basis().scaled(b[1]), b[0]), Color(0.28, 0.40, 0.22), Vector3(0, 0.2, 0), 0.7)
	return _fertig(st)


## AP155: kleiner Busch im Garten (zwei grobe Ballen, rund 70 Dreiecke, weil es tausende sind).
static func busch_klein() -> ArrayMesh:
	var st := _neu()
	var ball := SphereMesh.new()
	ball.radial_segments = 6
	ball.rings = 3
	for b in [[Vector3(0, 0.4, 0), Vector3(1.0, 0.95, 0.95)], [Vector3(0.38, 0.28, 0.18), Vector3(0.7, 0.65, 0.7)]]:
		teil(st, ball, Transform3D(Basis().scaled(b[1]), b[0]), Color(0.27, 0.39, 0.20), Vector3(0, 0.2, 0), 0.7)
	return _fertig(st)


## AP155: Gartenbaum von weitem (Stamm und ein grober Ballen, rund 50 Dreiecke) in den Massen des nahen Baums `vorbild`.
static func baum_fern(vorbild: AABB) -> ArrayMesh:
	var st := _neu()
	var h := vorbild.end.y
	var r := vorbild.size.x * 0.5
	kiste(st, Vector3(r * 0.16, h * 0.4, r * 0.16), Vector3(0, h * 0.2, 0), Color(0.30, 0.22, 0.14))
	var ball := SphereMesh.new()
	ball.radial_segments = 6
	ball.rings = 3
	teil(st, ball, Transform3D(Basis().scaled(Vector3(r * 1.7, h * 0.65, r * 1.7)), Vector3(0, h * 0.64, 0)), Color(0.24, 0.36, 0.17),
		Vector3(0, h * 0.5, 0), 0.6)
	return _fertig(st)


## Schilf (Nr. 81): Buschel aus duennen, geneigten Halmen mit braunen Kolben.
static func schilf() -> ArrayMesh:
	var st := _neu()
	for i in 9:
		var w := TAU * i / 9.0
		var neig := Basis(Vector3(cos(w), 0, sin(w)), 0.12 + 0.06 * (i % 3))
		var h := 1.5 + 0.25 * (i % 4)
		var fuss := Vector3(cos(w) * 0.25, 0, sin(w) * 0.25)
		var lage := Transform3D(neig, fuss + neig * Vector3(0, h * 0.5, 0))
		var b := BoxMesh.new()
		b.size = Vector3(0.04, h, 0.04)
		teil(st, b, lage, Color(0.55, 0.60, 0.32))
		if i % 2 == 0:
			var kolben := BoxMesh.new()
			kolben.size = Vector3(0.08, 0.25, 0.08)
			teil(st, kolben, Transform3D(neig, fuss + neig * Vector3(0, h - 0.1, 0)), Color(0.40, 0.28, 0.18))
	return _fertig(st)


## Findling (Nr. 85): grober Stein, Kugel mit wenigen Segmenten.
static func findling() -> ArrayMesh:
	var st := _neu()
	var s := SphereMesh.new()
	s.radial_segments = 7
	s.rings = 4
	teil(st, s, Transform3D(Basis(), Vector3.ZERO), Color(0.78, 0.77, 0.74))
	return _fertig(st)


## Weidezaun (Nr. 60): ein 3-m-Feld aus Holzpfahl und zwei Draehten entlang X.
static func weidezaun() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.06, 1.3, Transform3D(Basis(), Vector3(-1.5, 0.65, 0)), HOLZ, 5)
	for y in [0.55, 1.05]:
		kiste(st, Vector3(3.0, 0.025, 0.025), Vector3(0, y, 0), Color(0.55, 0.55, 0.55))
	return _fertig(st)


## Sattelzug (Nr. 43): Zugmaschine vorn (-Z) in Instanzfarbe, grauer Auflieger, Raeder; etwa 16 m lang.
static func sattelzug() -> ArrayMesh:
	var st := _neu()
	var schwarz := Color(0.08, 0.08, 0.09)
	var grau := Color(0.72, 0.73, 0.74)
	kiste(st, Vector3(2.5, 2.6, 2.3), Vector3(0, 2.3, -6.6), Color.WHITE)  # Fahrerhaus
	kiste(st, Vector3(2.3, 0.9, 0.06), Vector3(0, 2.9, -7.77), Color(0.15, 0.20, 0.26))  # Scheibe
	kiste(st, Vector3(2.4, 0.5, 2.0), Vector3(0, 0.95, -6.4), schwarz)
	kiste(st, Vector3(2.55, 3.0, 12.6), Vector3(0, 2.6, 1.3), grau)  # Auflieger
	kiste(st, Vector3(2.4, 0.3, 12.0), Vector3(0, 1.0, 1.3), schwarz)
	for z in [-6.6, -3.6, 4.2, 5.6, 7.0]:
		for x in [-1.05, 1.05]:
			walze(st, 0.5, 0.35, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.5, z)), schwarz, 12)
	return _fertig(st)


## Reifenstapel (Nr. 44): vier liegende Reifen uebereinander.
static func reifenstapel() -> ArrayMesh:
	var st := _neu()
	for i in 4:
		walze(st, 0.34, 0.22, Transform3D(Basis(), Vector3(0.02 * (i % 2), 0.11 + i * 0.22, 0)), Color(0.07, 0.07, 0.075), 14)
		walze(st, 0.18, 0.23, Transform3D(Basis(), Vector3(0.02 * (i % 2), 0.11 + i * 0.22, 0)), Color(0.18, 0.18, 0.19), 10)
	return _fertig(st)


## Vogel (Nr. 92): zwei Fluegel als flache Dreiecke, Koerper in der Mitte; Spannweite etwa 0,9 m.
static func vogel() -> ArrayMesh:
	var st := _neu()
	for seite in [-1.0, 1.0]:  # Fluegel beidseitig (von unten und oben sichtbar, AP103)
		_doppelseitig(st, [Vector3(0, 0, -0.12), Vector3(seite * 0.45, 0, 0.05), Vector3(0, 0, 0.12)], Color.WHITE)
	kiste(st, Vector3(0.08, 0.06, 0.32), Vector3.ZERO, Color(0.9, 0.9, 0.9))
	return _fertig(st)


## Radfahrer (Nr. 91): Rad aus zwei Reifen und Rahmen, Fahrer mit Instanzfarbe (Jacke); faehrt nach -Z.
static func radfahrer() -> ArrayMesh:
	var st := _neu()
	var schwarz := Color(0.08, 0.08, 0.09)
	for z in [-0.55, 0.55]:
		walze(st, 0.34, 0.05, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0, 0.34, z)), schwarz, 12)
	kiste(st, Vector3(0.05, 0.05, 1.0), Vector3(0, 0.62, 0), Color(0.5, 0.52, 0.55))
	kiste(st, Vector3(0.3, 0.6, 0.25), Vector3(0, 1.25, 0.1), Color.WHITE)  # Jacke (Instanzfarbe)
	kiste(st, Vector3(0.12, 0.55, 0.14), Vector3(0.1, 0.75, 0.05), Color(0.2, 0.22, 0.3))
	kiste(st, Vector3(0.12, 0.55, 0.14), Vector3(-0.1, 0.75, 0.05), Color(0.2, 0.22, 0.3))
	var kopf := SphereMesh.new()
	kopf.radius = 0.12
	kopf.height = 0.24
	kopf.radial_segments = 8  # AP131: Standard 64 x 32 waere ~4.000 Dreiecke je Radfahrer
	kopf.rings = 4
	teil(st, kopf, Transform3D(Basis(), Vector3(0, 1.68, 0.02)), Color(0.85, 0.68, 0.55))
	return _fertig(st)


## Brueckengelaender (Nr. 18): 2,5-m-Feld, gruen gestrichen, Pfosten und zwei Holme entlang X.
static func gelaender() -> ArrayMesh:
	var st := _neu()
	var gruen := Color(0.18, 0.36, 0.26)
	kiste(st, Vector3(0.08, 1.1, 0.08), Vector3(-1.25, 0.55, 0), gruen)
	kiste(st, Vector3(2.5, 0.08, 0.1), Vector3(0, 1.08, 0), gruen)
	kiste(st, Vector3(2.5, 0.05, 0.05), Vector3(0, 0.55, 0), gruen)
	for i in 5:
		kiste(st, Vector3(0.03, 0.5, 0.03), Vector3(-1.0 + i * 0.5, 0.8, 0), gruen)
	return _fertig(st)


## Leitplanke (Nr. 14): 4-m-Feld, verzinkt, Pfosten und Planke entlang X.
static func leitplanke() -> ArrayMesh:
	var st := _neu()
	var zink := Color(0.70, 0.72, 0.74)
	kiste(st, Vector3(0.1, 0.75, 0.1), Vector3(-2.0, 0.375, 0.08), zink)
	kiste(st, Vector3(4.0, 0.32, 0.05), Vector3(0, 0.62, 0), zink)
	kiste(st, Vector3(4.0, 0.06, 0.09), Vector3(0, 0.62, 0), Color(0.55, 0.57, 0.59))
	return _fertig(st)


## Kanaldeckel (Nr. 20): flache dunkle Scheibe mit Rand.
static func kanaldeckel() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.34, 0.012, Transform3D(Basis(), Vector3(0, 0.006, 0)), Color(0.20, 0.20, 0.21), 14)
	walze(st, 0.30, 0.016, Transform3D(Basis(), Vector3(0, 0.008, 0)), Color(0.12, 0.12, 0.13), 14)
	return _fertig(st)


## Gully am Bordstein (Nr. 20): Rost mit Schlitzen.
static func gully() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.32, 0.012, 0.52), Vector3(0, 0.006, 0), Color(0.16, 0.16, 0.17))
	for i in 5:
		kiste(st, Vector3(0.26, 0.016, 0.03), Vector3(0, 0.008, -0.2 + i * 0.1), Color(0.05, 0.05, 0.05))
	return _fertig(st)


## Schornstein auf dem Dach (Nr. 98).
static func schornstein_klein() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.6, 1.6, 0.6), Vector3(0, 0.8, 0), Color(0.55, 0.30, 0.22))
	kiste(st, Vector3(0.7, 0.12, 0.7), Vector3(0, 1.62, 0), Color(0.3, 0.3, 0.3))
	return _fertig(st)


## Segelboot (Nr. 55): Rumpf, Mast, weisses Segel; etwa 7 m lang, Bug nach -Z.
static func segelboot() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.0, 0.7, 6.0), Vector3(0, 0.2, 0), Color.WHITE)  # Rumpf (Instanzfarbe)
	kiste(st, Vector3(1.4, 0.5, 2.0), Vector3(0, 0.75, 0.8), Color(0.85, 0.82, 0.76))
	kiste(st, Vector3(0.1, 8.0, 0.1), Vector3(0, 4.5, -0.6), Color(0.85, 0.85, 0.85))
	_doppelseitig(st, [Vector3(0, 8.3, -0.55), Vector3(0, 1.2, -0.55), Vector3(0, 1.2, 2.6)], Color(0.97, 0.97, 0.95))  # Segel
	return _fertig(st)


## Bootssteg (Nr. 51): 2,5 m breit, 25 m lang nach -Z ins Wasser, auf Pfaehlen.
static func bootssteg() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.5, 0.15, 25.0), Vector3(0, 0.55, -12.5), HOLZ)
	for z in range(0, 26, 4):
		for x in [-1.1, 1.1]:
			walze(st, 0.12, 1.6, Transform3D(Basis(), Vector3(x, -0.1, -float(z))), Color(0.30, 0.22, 0.15), 6)
	return _fertig(st)


## Windrad-Turm (Nr. 75), 80 m, Gondel oben; der Rotor ist ein eigenes Mesh (dreht im Shader).
static func windrad_turm() -> ArrayMesh:
	var st := _neu()
	var c := CylinderMesh.new()
	c.top_radius = 1.2
	c.bottom_radius = 2.6
	c.height = 80.0
	c.radial_segments = 12
	c.rings = 1
	teil(st, c, Transform3D(Basis(), Vector3(0, 40.0, 0)), Color(0.92, 0.92, 0.93))
	kiste(st, Vector3(3.0, 3.2, 9.0), Vector3(0, 81.0, 1.5), Color(0.92, 0.92, 0.93))
	return _fertig(st)


## Windrad-Rotor: drei Blaetter um die Nabe im Ursprung, Drehachse Z.
static func windrad_rotor() -> ArrayMesh:
	var st := _neu()
	var nabe := SphereMesh.new()
	nabe.radius = 1.6
	nabe.height = 3.2
	nabe.radial_segments = 12  # AP131
	nabe.rings = 6
	teil(st, nabe, Transform3D(), Color(0.92, 0.92, 0.93))
	for i in 3:
		var w := TAU * i / 3.0
		var blatt := BoxMesh.new()
		blatt.size = Vector3(2.2, 42.0, 0.4)
		teil(st, blatt, Transform3D(Basis(Vector3.BACK, w), Vector3(0, 0, 0)) * Transform3D(Basis(), Vector3(0, 21.0, 0)), Color(0.94, 0.94, 0.95))
	return _fertig(st)


## Laermschutzwand (Nr. 74): 4-m-Feld, Betonsockel und gruene Elemente.
static func laermschutzwand() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(4.0, 0.6, 0.3), Vector3(0, 0.3, 0), Color(0.62, 0.62, 0.60))
	kiste(st, Vector3(3.9, 3.4, 0.2), Vector3(0, 2.3, 0), Color(0.36, 0.45, 0.36))
	kiste(st, Vector3(0.2, 4.2, 0.3), Vector3(-2.0, 2.1, 0), Color(0.45, 0.46, 0.48))
	return _fertig(st)


## Schrottauto (Nr. 76): plattgedrueckter Wagen, Instanzfarbe; mehrere uebereinander bilden einen Stapel.
static func schrottauto() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.7, 0.55, 4.0), Vector3(0, 0.275, 0), Color.WHITE)
	kiste(st, Vector3(1.4, 0.2, 1.8), Vector3(0, 0.62, 0.2), Color(0.25, 0.28, 0.30))
	return _fertig(st)


## Grabstein (Nr. 88).
static func grabstein() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.7, 1.0, 0.18), Vector3(0, 0.5, 0), Color(0.62, 0.62, 0.62))
	kiste(st, Vector3(0.9, 0.12, 1.8), Vector3(0, 0.06, 0.9), Color(0.36, 0.42, 0.28))
	return _fertig(st)


## Gartenlaube (Nr. 87) mit kleinem Zaun-Rechteck.
static func gartenlaube() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(3.0, 2.2, 2.5), Vector3(0, 1.1, 2.0), Color.WHITE)
	kiste(st, Vector3(3.4, 0.15, 2.9), Vector3(0, 2.3, 2.0), Color(0.35, 0.25, 0.18))
	for kante in [[Vector3(0, 0.5, -3.0), Vector3(8.0, 0.08, 0.05)], [Vector3(0, 0.5, 4.0), Vector3(8.0, 0.08, 0.05)],
			[Vector3(-4.0, 0.5, 0.5), Vector3(0.05, 0.08, 7.0)], [Vector3(4.0, 0.5, 0.5), Vector3(0.05, 0.08, 7.0)]]:
		kiste(st, kante[1], kante[0], HOLZ)
	for i in 3:
		kiste(st, Vector3(1.8, 0.25, 0.8), Vector3(-2.0 + i * 2.0, 0.12, -1.2), Color(0.30, 0.45, 0.22))
	return _fertig(st)


## Rundballen, liegend (Nr. 58).
static func heuballen() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.75, 1.2, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0, 0.75, 0)), Color(0.74, 0.64, 0.40), 14)
	return _fertig(st)


# ------------------------------------------------------------------ Runde 5 (AP86-AP89; Vorschlag Claude 2026-12-02)
## Quader mit beliebiger Lage (fuer schraege Streben).
static func balken(st: SurfaceTool, groesse: Vector3, lage: Transform3D, farbe: Color) -> void:
	var b := BoxMesh.new()
	b.size = groesse
	teil(st, b, lage, farbe)


## Ampel (Nr. 9): Mast, Gehaeuse mit schwarzer Kontrastblende und weissem Rand, drei Schuten; die Lampen setzt der
## Verkehr selbst (sie schalten). Lichtseite nach -Z, Lampenmitten bei y 3,42 / 3,10 / 2,78 und z -0,25.
static func ampel() -> ArrayMesh:
	var st := _neu()
	var grau := Color(0.30, 0.31, 0.33)
	var dunkel := Color(0.09, 0.09, 0.10)
	walze(st, 0.07, 3.7, Transform3D(Basis(), Vector3(0, 1.85, 0)), grau, 8)
	kiste(st, Vector3(0.70, 1.24, 0.03), Vector3(0, 3.1, 0.06), WEISS)
	kiste(st, Vector3(0.62, 1.16, 0.04), Vector3(0, 3.1, 0.04), dunkel)
	kiste(st, Vector3(0.34, 1.0, 0.26), Vector3(0, 3.1, -0.1), dunkel)
	for y in [3.42, 3.10, 2.78]:
		kiste(st, Vector3(0.30, 0.025, 0.18), Vector3(0, y + 0.15, -0.32), dunkel)
	kiste(st, Vector3(0.22, 0.22, 0.12), Vector3(0, 1.1, -0.1), dunkel)  # Taster fuer Fussgaenger
	kiste(st, Vector3(0.12, 0.06, 0.02), Vector3(0, 1.16, -0.17), Color(0.95, 0.78, 0.15))
	return _fertig(st)


## Fahrradstaender (Nr. 31): fuenf Anlehnbuegel in einer Reihe entlang X, zwei abgestellte Raeder; Buegel und Raeder
## stehen quer zur Reihe (entlang Z).
static func fahrradstaender() -> ArrayMesh:
	var st := _neu()
	var edel := Color(0.72, 0.73, 0.74)
	for i in 5:
		var x := -2.0 + i * 1.0
		for z in [-0.35, 0.35]:
			walze(st, 0.03, 0.8, Transform3D(Basis(), Vector3(x, 0.4, z)), edel, 6)
		kiste(st, Vector3(0.06, 0.06, 0.76), Vector3(x, 0.8, 0), edel)
	var rahmen := [Color(0.15, 0.30, 0.55), Color(0.62, 0.14, 0.12)]
	for k in 2:
		var x := -1.72 + k * 2.0
		var schwarz := Color(0.07, 0.07, 0.08)
		for z in [-0.52, 0.52]:
			walze(st, 0.33, 0.04, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.33, z)), schwarz, 12)
		kiste(st, Vector3(0.04, 0.04, 0.72), Vector3(x, 0.72, -0.05), rahmen[k])
		balken(st, Vector3(0.04, 0.04, 0.75), Transform3D(Basis(Vector3.RIGHT, -0.85), Vector3(x, 0.55, -0.22)), rahmen[k])
		kiste(st, Vector3(0.035, 0.55, 0.035), Vector3(x, 0.6, 0.24), rahmen[k])
		kiste(st, Vector3(0.10, 0.05, 0.24), Vector3(x, 0.88, 0.26), schwarz)
		kiste(st, Vector3(0.035, 0.62, 0.035), Vector3(x, 0.64, -0.48), rahmen[k])
		kiste(st, Vector3(0.52, 0.03, 0.03), Vector3(x, 0.96, -0.46), schwarz)
	return _fertig(st)


## Cafetisch (Nr. 27): runder Bistrotisch und zwei Stuehle (Stuehle in Instanzfarbe).
static func cafe_tisch() -> ArrayMesh:
	var st := _neu()
	var stahl := Color(0.18, 0.18, 0.19)
	walze(st, 0.36, 0.03, Transform3D(Basis(), Vector3(0, 0.74, 0)), Color(0.82, 0.80, 0.76), 14)
	walze(st, 0.03, 0.72, Transform3D(Basis(), Vector3(0, 0.37, 0)), stahl, 6)
	walze(st, 0.2, 0.02, Transform3D(Basis(), Vector3(0, 0.01, 0)), stahl, 10)
	for z in [-0.6, 0.6]:
		kiste(st, Vector3(0.42, 0.04, 0.40), Vector3(0, 0.46, z), Color.WHITE)
		kiste(st, Vector3(0.42, 0.38, 0.03), Vector3(0, 0.67, z + signf(z) * 0.2), Color.WHITE)
		for lx in [-0.18, 0.18]:
			for lz in [-0.17, 0.17]:
				kiste(st, Vector3(0.025, 0.46, 0.025), Vector3(lx, 0.23, z + lz), stahl)
	return _fertig(st)


## Doppelgarage (Nr. 50): flacher Putzbau 6,4 x 6 m mit zwei Sektionaltoren nach -Z, Leuchte ueber den Toren.
static func doppelgarage() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(6.4, 2.7, 6.0), Vector3(0, 1.35, 0), Color.WHITE)
	kiste(st, Vector3(6.7, 0.18, 6.3), Vector3(0, 2.79, 0), Color(0.32, 0.32, 0.34))
	for x in [-1.55, 1.55]:
		kiste(st, Vector3(2.5, 2.1, 0.06), Vector3(x, 1.05, -3.02), Color(0.86, 0.86, 0.84))
		for k in 4:
			kiste(st, Vector3(2.5, 0.025, 0.02), Vector3(x, 0.42 + k * 0.45, -3.06), Color(0.62, 0.62, 0.61))
	kiste(st, Vector3(0.05, 2.0, 0.9), Vector3(3.22, 1.0, 1.5), Color(0.36, 0.28, 0.22))
	kiste(st, Vector3(0.2, 0.1, 0.12), Vector3(0, 2.45, -3.08), LEUCHTE)
	return _fertig(st)


## Briefkasten und Gartenlaterne (Nr. 56) am Rand der Einfahrt; die Laterne leuchtet abends.
static func gartenpfosten() -> ArrayMesh:
	var st := _neu()
	var dunkel := Color(0.20, 0.21, 0.22)
	walze(st, 0.04, 1.0, Transform3D(Basis(), Vector3(0, 0.5, 0)), dunkel, 6)
	kiste(st, Vector3(0.38, 0.32, 0.22), Vector3(0, 1.12, 0), Color(0.22, 0.32, 0.26))
	kiste(st, Vector3(0.40, 0.04, 0.24), Vector3(0, 1.30, 0), Color(0.15, 0.15, 0.16))
	kiste(st, Vector3(0.24, 0.02, 0.01), Vector3(0, 1.18, -0.115), Color(0.08, 0.08, 0.08))
	walze(st, 0.035, 0.9, Transform3D(Basis(), Vector3(1.4, 0.45, 0)), dunkel, 6)
	walze(st, 0.11, 0.2, Transform3D(Basis(), Vector3(1.4, 1.0, 0)), LEUCHTE, 8)
	walze(st, 0.15, 0.05, Transform3D(Basis(), Vector3(1.4, 1.13, 0)), dunkel, 8)
	return _fertig(st)


## Bootsanhaenger (Nr. 52) mit Boot unter blauer Plane; Deichsel nach -Z.
static func bootsanhaenger() -> ArrayMesh:
	var st := _neu()
	var zink := Color(0.66, 0.68, 0.70)
	var schwarz := Color(0.07, 0.07, 0.08)
	for x in [-0.55, 0.55]:
		kiste(st, Vector3(0.12, 0.12, 5.0), Vector3(x, 0.45, 0.4), zink)
	kiste(st, Vector3(0.1, 0.1, 1.7), Vector3(0, 0.45, -2.6), zink)
	kiste(st, Vector3(1.2, 0.1, 0.1), Vector3(0, 0.45, -1.9), zink)
	for x in [-0.95, 0.95]:
		walze(st, 0.3, 0.18, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.3, 0.6)), schwarz, 12)
		kiste(st, Vector3(0.26, 0.05, 0.9), Vector3(x, 0.66, 0.6), zink)
	kiste(st, Vector3(1.8, 0.55, 5.0), Vector3(0, 0.85, 0.6), Color.WHITE)
	kiste(st, Vector3(1.2, 0.45, 0.9), Vector3(0, 0.9, -2.3), Color.WHITE)
	kiste(st, Vector3(1.86, 0.32, 4.6), Vector3(0, 1.28, 0.7), Color(0.16, 0.26, 0.42))
	kiste(st, Vector3(1.4, 0.06, 0.25), Vector3(0, 0.55, 3.0), Color(0.75, 0.12, 0.10))
	return _fertig(st)


## Traktor (Nr. 66): Motorhaube in Instanzfarbe, Kabine, grosse Hinterraeder; faehrt nach -Z.
static func traktor() -> ArrayMesh:
	var st := _neu()
	var schwarz := Color(0.07, 0.07, 0.08)
	var felge := Color(0.85, 0.75, 0.25)
	kiste(st, Vector3(0.95, 0.85, 2.1), Vector3(0, 1.15, -0.75), Color.WHITE)
	kiste(st, Vector3(1.0, 0.3, 0.06), Vector3(0, 1.2, -1.82), Color(0.15, 0.15, 0.16))
	kiste(st, Vector3(1.2, 0.3, 1.6), Vector3(0, 0.85, 0.8), Color(0.20, 0.20, 0.21))
	kiste(st, Vector3(1.35, 1.45, 1.35), Vector3(0, 2.15, 0.85), Color(0.30, 0.38, 0.44))
	for x in [-0.66, 0.66]:
		for z in [0.2, 1.5]:
			kiste(st, Vector3(0.06, 1.5, 0.06), Vector3(x, 2.15, z), Color(0.15, 0.15, 0.16))
	kiste(st, Vector3(1.5, 0.08, 1.5), Vector3(0, 2.92, 0.85), Color.WHITE)
	for x in [-0.98, 0.98]:
		walze(st, 0.78, 0.45, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.78, 0.9)), schwarz, 16)
		walze(st, 0.46, 0.47, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.78, 0.9)), felge, 12)
		kiste(st, Vector3(0.5, 0.06, 1.3), Vector3(x, 1.62, 0.9), Color.WHITE)
		walze(st, 0.45, 0.3, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x * 0.82, 0.45, -1.3)), schwarz, 12)
		walze(st, 0.26, 0.32, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x * 0.82, 0.45, -1.3)), felge, 10)
	walze(st, 0.05, 0.9, Transform3D(Basis(), Vector3(0.32, 2.0, -1.05)), schwarz, 6)
	return _fertig(st)


## Feldkreuz (Nr. 67) aus Holz auf Steinsockel, mit kleinem Blechdach.
static func feldkreuz() -> ArrayMesh:
	var st := _neu()
	var holz := Color(0.34, 0.25, 0.17)
	kiste(st, Vector3(0.9, 0.5, 0.9), Vector3(0, 0.25, 0), Color(0.60, 0.58, 0.54))
	kiste(st, Vector3(0.16, 3.4, 0.16), Vector3(0, 2.2, 0), holz)
	kiste(st, Vector3(1.4, 0.15, 0.16), Vector3(0, 3.1, 0), holz)
	for s in [-1.0, 1.0]:
		balken(st, Vector3(0.42, 0.03, 0.5), Transform3D(Basis(Vector3.BACK, s * 0.6), Vector3(s * 0.16, 3.98, 0)), Color(0.30, 0.32, 0.33))
	return _fertig(st)


## Wegweiser (Nr. 67): Pfosten mit drei weissen Pfeiltafeln (roter Rand), zwei nach +X, eine nach -X; ohne Schrift.
static func wegweiser() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.05, 2.9, Transform3D(Basis(), Vector3(0, 1.45, 0)), Color(0.62, 0.63, 0.65), 6)
	for t in [[2.6, 1.0], [2.3, 1.0], [2.0, -1.0]]:
		var y: float = t[0]
		var s: float = t[1]
		kiste(st, Vector3(1.10, 0.26, 0.03), Vector3(s * 0.62, y, 0), Color(0.70, 0.12, 0.10))
		kiste(st, Vector3(1.04, 0.20, 0.04), Vector3(s * 0.62, y, 0), WEISS)
		balken(st, Vector3(0.19, 0.19, 0.035), Transform3D(Basis(Vector3.BACK, PI * 0.25), Vector3(s * 1.17, y, 0)), Color(0.70, 0.12, 0.10))
	return _fertig(st)


## Schlagloch (Nr. 19): dunkle, unregelmaessige Mulde mit ausgebrochenem Rand; Groesse ueber die Instanzlage.
static func schlagloch() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.62, 0.006, Transform3D(Basis(), Vector3(0, 0.003, 0)), Color(0.20, 0.20, 0.20), 7)
	walze(st, 0.48, 0.012, Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.05, 0.006, 0.03)), Color(0.10, 0.10, 0.105), 6)
	return _fertig(st)


## Flickstelle (Nr. 19): dunklerer, rechteckiger Asphaltflicken, 1 x 1 m (Instanzlage skaliert).
static func flicken() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.0, 0.006, 1.0), Vector3(0, 0.003, 0), Color(0.21, 0.21, 0.22))
	return _fertig(st)


## Pkw fuer die Autobahn (Nr. 73): schlichte Form in Instanzfarbe, Scheiben dunkel; Leuchten (Alpha 0) setzt der
## Bewegungsshader vorn weiss und hinten rot. Faehrt nach -Z.
static func pkw() -> ArrayMesh:
	var st := _neu()
	var schwarz := Color(0.06, 0.06, 0.07)
	kiste(st, Vector3(1.8, 0.7, 4.4), Vector3(0, 0.62, 0), Color.WHITE)
	kiste(st, Vector3(1.6, 0.55, 2.3), Vector3(0, 1.24, 0.25), Color(0.16, 0.19, 0.22))
	for x in [-0.8, 0.8]:
		for z in [-1.4, 1.35]:
			walze(st, 0.32, 0.22, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x, 0.32, z)), schwarz, 10)
		kiste(st, Vector3(0.3, 0.12, 0.04), Vector3(x * 0.85, 0.78, -2.21), Color(1, 1, 1, 0))
		kiste(st, Vector3(0.3, 0.12, 0.04), Vector3(x * 0.85, 0.82, 2.21), Color(1, 1, 1, 0))
	return _fertig(st)


## Autobahnpfeiler (Nr. 73): zwei Rundstuetzen mit Querbalken unter dem Ueberbau (Oberkante 6,8 m), quer zur Fahrbahn X.
static func autobahnpfeiler() -> ArrayMesh:
	var st := _neu()
	var beton := Color(0.66, 0.66, 0.64)
	for x in [-7.0, 7.0]:
		walze(st, 0.75, 6.0, Transform3D(Basis(), Vector3(x, 3.0, 0)), beton, 12)
	kiste(st, Vector3(19.0, 1.0, 1.8), Vector3(0, 6.3, 0), beton)
	return _fertig(st)


# ------------------------------------------------------------------ Runde 8 (AP90; Vorschlag Claude 2026-12-02)
## Mensch (Fussgaenger, Wartende): Beine, Becken, Rumpf, Arme mit Haenden, Hals, Kopf, Haare, Schuhe; Blick nach -Z,
## 1,75 m. UV.x = Glied (0 fest, 1/2 Oberschenkel links/rechts, 3/4 Arm links/rechts, 5/6 Unterschenkel mit Schuh,
## AP105), UV.y = Hoehe des Drehpunkts (Huefte 0,9, Knie 0,5, Schulter 1,45); UV2.x = Bereich fuer die Farbe im Shader
## (0 Vertexfarbe, 1 Jacke, 2 Hose, 3 Haut, 4 Haare). Knie fuer Gehen mit gebeugtem Bein und fuer Sitzen.
static func figur() -> ArrayMesh:
	var st := _neu()
	var huefte := 0.9
	var knie := 0.5
	var schulter := 1.45
	for seite in [-1.0, 1.0]:
		var bein := 1.0 if seite < 0.0 else 2.0
		var schienbein := 5.0 if seite < 0.0 else 6.0
		var arm := 3.0 if seite < 0.0 else 4.0
		_figurteil(st, _box(Vector3(0.12, 0.08, 0.26)), Vector3(seite * 0.1, 0.04, -0.03), Color(0.10, 0.09, 0.08), schienbein, knie, 0.0)
		_figurteil(st, _box(Vector3(0.12, 0.46, 0.13)), Vector3(seite * 0.1, 0.29, 0.0), Color.WHITE, schienbein, knie, 2.0)
		_figurteil(st, _box(Vector3(0.135, 0.44, 0.155)), Vector3(seite * 0.1, 0.71, 0.0), Color.WHITE, bein, huefte, 2.0)
		_figurteil(st, _box(Vector3(0.09, 0.58, 0.1)), Vector3(seite * 0.245, 1.15, 0.0), Color.WHITE, arm, schulter, 1.0)
		_figurteil(st, _box(Vector3(0.08, 0.11, 0.08)), Vector3(seite * 0.245, 0.8, 0.0), Color.WHITE, arm, schulter, 3.0)
	_figurteil(st, _box(Vector3(0.34, 0.2, 0.2)), Vector3(0, 0.95, 0), Color.WHITE, 0.0, 0.0, 2.0)
	_figurteil(st, _box(Vector3(0.36, 0.28, 0.21)), Vector3(0, 1.17, 0), Color.WHITE, 0.0, 0.0, 1.0)
	_figurteil(st, _box(Vector3(0.42, 0.26, 0.23)), Vector3(0, 1.39, 0), Color.WHITE, 0.0, 0.0, 1.0)
	_figurteil(st, _box(Vector3(0.1, 0.1, 0.1)), Vector3(0, 1.56, 0), Color.WHITE, 0.0, 0.0, 3.0)
	var kopf := SphereMesh.new()
	kopf.radius = 0.11
	kopf.height = 0.25
	kopf.radial_segments = 10
	kopf.rings = 6
	_figurteil(st, kopf, Vector3(0, 1.68, 0), Color.WHITE, 0.0, 0.0, 3.0)
	var haare := SphereMesh.new()
	haare.radius = 0.118
	haare.height = 0.13
	haare.is_hemisphere = true
	haare.radial_segments = 10
	haare.rings = 3
	_figurteil(st, haare, Vector3(0, 1.70, 0.012), Color.WHITE, 0.0, 0.0, 4.0)
	return _fertig(st)


static func _box(g: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = g
	return b


static func _figurteil(st: SurfaceTool, form: PrimitiveMesh, mitte: Vector3, farbe: Color, glied: float, drehpunkt: float, bereich: float) -> void:
	var a := form.get_mesh_arrays()
	var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var indizes: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in indizes:
		st.set_color(farbe)
		st.set_uv(Vector2(glied, drehpunkt))
		st.set_uv2(Vector2(bereich, 0.0))
		st.set_normal(normalen[i])
		st.add_vertex(ecken[i] + mitte)


## Grasbueschel (AP91; AP157 neu): einzelne gebogene, spitz zulaufende Halme. UV quer und laengs (1 = Spitze),
## UV2.x waehlt den Halm in der Textur. Je Halm 2 * abschnitte - 1 Dreiecke.
static func grasbueschel(halme: int = 9, abschnitte: int = 3, hoehe: float = 0.30, breite: float = 0.018,
		streuung: float = 0.22, saat: int = 7) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for h in halme:
		var fuss := Vector3(rng.randf_range(-streuung, streuung), 0.0, rng.randf_range(-streuung, streuung))
		var w := rng.randf() * TAU
		var vor := Vector3(cos(w), 0.0, sin(w))
		var quer := vor.cross(Vector3.UP).normalized()
		var lang := hoehe * rng.randf_range(0.55, 1.25)
		var neig := rng.randf_range(0.10, 0.75)  # wie weit sich die Spitze nach vorn legt
		var welcher := rng.randf()
		var reihen: Array = []
		for i in abschnitte + 1:
			var t := float(i) / abschnitte
			var p := fuss + vor * (lang * neig * t * t) + Vector3.UP * (lang * (t - neig * 0.35 * t * t))
			var steig := (vor * (2.0 * neig * t) + Vector3.UP * (1.0 - neig * 0.7 * t)).normalized()
			var nrm := quer.cross(steig).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			var halb := breite * 0.5 * (1.0 - pow(t, 1.8)) * rng.randf_range(0.9, 1.1)
			reihen.append([p - quer * halb, p + quer * halb, nrm, t])
		for i in abschnitte:
			var u: Array = reihen[i]
			var o: Array = reihen[i + 1]
			var ecken := [[u[0], u[2], Vector2(0, u[3])], [o[0], o[2], Vector2(0, o[3])], [o[1], o[2], Vector2(1, o[3])],
				[u[0], u[2], Vector2(0, u[3])], [o[1], o[2], Vector2(1, o[3])], [u[1], u[2], Vector2(1, u[3])]]
			if i == abschnitte - 1:  # Spitze: ein Dreieck
				ecken = [[u[0], u[2], Vector2(0, u[3])], [(o[0] + o[1]) * 0.5, o[2], Vector2(0.5, 1)], [u[1], u[2], Vector2(1, u[3])]]
			for e in ecken:
				st.set_normal(e[1])
				st.set_uv(e[2])
				st.set_uv2(Vector2(welcher, 0.0))
				st.add_vertex(e[0])
	return st.commit()


## Zwei gekreuzte Flaechen fuer ein Gras mit Rispe (AP157), Fuss im Ursprung; UV.y 1 = unten.
static func rispe(breite: float = 0.34, hoehe: float = 0.70) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w in [0.0, PI * 0.5]:
		var x := Vector3(cos(w), 0.0, sin(w)) * breite * 0.5
		var y := Vector3(0.0, hoehe, 0.0)
		for e in [[-x, Vector2(0, 1)], [-x + y, Vector2(0, 0)], [x + y, Vector2(1, 0)], [-x, Vector2(0, 1)],
				[x + y, Vector2(1, 0)], [x, Vector2(1, 1)]]:
			st.set_normal(Vector3.UP)
			st.set_uv(e[1])
			st.add_vertex(e[0])
	return st.commit()


# ------------------------------------------------------------------ Runde 10 (AP97; Vorschlag Claude 2026-12-03)
## Schneehaufen (AP97): geraeumter Schnee am Bordstein, drei flache Ballen, unten etwas grau; etwa 2,2 m lang (X).
static func schneehaufen() -> ArrayMesh:
	var st := _neu()
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 4
	for b in [[Vector3(0, 0.12, 0), Vector3(1.4, 0.45, 0.8)], [Vector3(0.6, 0.1, 0.05), Vector3(1.0, 0.38, 0.7)], [Vector3(-0.65, 0.09, -0.04), Vector3(0.9, 0.32, 0.65)]]:
		teil(st, ball, Transform3D(Basis().scaled(b[1]), b[0]), Color(0.92, 0.93, 0.95), b[0], 0.6)
	kiste(st, Vector3(2.2, 0.05, 0.75), Vector3(0, 0.025, 0), Color(0.62, 0.62, 0.64))
	return _fertig(st)


# ------------------------------------------------------------------ Runde 13 (AP107-AP109; Vorschlag Claude 2026-12-03)
## Hauseingang im Vorgarten (AP107): Stufe vor der Tuer, Plattenweg nach -Z bis zum Wohnweg (`laenge`), zwei Torpfosten
## an der Grundstuecksgrenze (`zaun` Meter vor der Fassade), dahinter vier Muelltonnen (Rest, Papier, Bio, Wertstoff) und
## auf Wunsch ein Briefkasten am rechten Pfosten. Ursprung: Fassade in der Tuerachse, Boden.
static func vorgarten_eingang(laenge: float, zaun: float, mit_briefkasten: bool) -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.7, 0.16, 0.7), Vector3(0, 0.08, -0.35), Color(0.66, 0.64, 0.60))  # Stufe
	var z := -0.75
	var k := 0
	while z > -laenge + 0.1:
		var l := minf(0.5, z + laenge)
		var ton := 0.60 + 0.05 * float(k % 3)
		kiste(st, Vector3(1.2, 0.05, l), Vector3(0, 0.025, z - l * 0.5), Color(ton, ton - 0.01, ton - 0.04))
		z -= l + 0.07
		k += 1
	var pfosten := Color(0.20, 0.21, 0.22)
	for x in [-0.78, 0.78]:
		kiste(st, Vector3(0.12, 1.15, 0.12), Vector3(x, 0.575, -zaun), pfosten)
		kiste(st, Vector3(0.16, 0.04, 0.16), Vector3(x, 1.17, -zaun), pfosten)
	if mit_briefkasten:
		kiste(st, Vector3(0.36, 0.30, 0.20), Vector3(1.08, 0.95, -zaun), Color(0.22, 0.32, 0.26))
		kiste(st, Vector3(0.38, 0.04, 0.22), Vector3(1.08, 1.12, -zaun), Color(0.15, 0.15, 0.16))
		kiste(st, Vector3(0.22, 0.02, 0.01), Vector3(1.08, 1.0, -zaun - 0.105), Color(0.08, 0.08, 0.08))
	var tonnen := [Color(0.17, 0.18, 0.19), Color(0.12, 0.28, 0.58), Color(0.36, 0.24, 0.14), Color(0.86, 0.70, 0.12)]
	for i in tonnen.size():
		var x := 1.25 + i * 0.66
		var tz := -zaun + 0.75
		kiste(st, Vector3(0.58, 0.95, 0.70), Vector3(x, 0.5, tz), tonnen[i])
		kiste(st, Vector3(0.62, 0.06, 0.76), Vector3(x, 1.0, tz - 0.01), (tonnen[i] as Color).darkened(0.25))
		kiste(st, Vector3(0.50, 0.05, 0.05), Vector3(x, 0.92, tz + 0.37), Color(0.12, 0.12, 0.12))  # Griff
		for rx in [-0.22, 0.22]:
			kiste(st, Vector3(0.06, 0.2, 0.2), Vector3(x + rx, 0.1, tz + 0.28), Color(0.08, 0.08, 0.08))  # Raeder
	return _fertig(st)


## Lattenzaun (AP107), ein Feld von 2 m entlang X (Mitte im Ursprung): 14 Latten, zwei Riegel, Pfosten bei x = -1.
## Weisse Vertexfarbe, den Ton (weiss, Holz, Gruen) gibt die Instanzfarbe.
static func zaun_holz() -> ArrayMesh:
	var st := _neu()
	for i in 14:
		kiste(st, Vector3(0.08, 0.9, 0.025), Vector3(-0.93 + i * 0.143, 0.47, 0.0), Color.WHITE)
	for y in [0.25, 0.72]:
		kiste(st, Vector3(2.0, 0.07, 0.03), Vector3(0, y, 0.03), Color(0.92, 0.92, 0.92))
	kiste(st, Vector3(0.09, 1.0, 0.09), Vector3(-1.0, 0.5, 0.02), Color(0.92, 0.92, 0.92))
	return _fertig(st)


## Stabzaun aus Metall (AP107), ein Feld von 2 m entlang X: Ober- und Unterholm, 16 Staebe, Pfosten bei x = -1.
static func zaun_metall() -> ArrayMesh:
	var st := _neu()
	for y in [0.1, 1.0]:
		kiste(st, Vector3(2.0, 0.04, 0.04), Vector3(0, y, 0), Color.WHITE)
	for i in 16:
		kiste(st, Vector3(0.02, 0.92, 0.02), Vector3(-0.94 + i * 0.125, 0.55, 0), Color.WHITE)
	kiste(st, Vector3(0.06, 1.1, 0.06), Vector3(-1.0, 0.55, 0), Color.WHITE)
	return _fertig(st)


## Waeschespinne (AP107): Stange, vier Arme, drei Leinenringe in 1,75 m Hoehe, bunte Waesche darunter.
static func waeschespinne() -> ArrayMesh:
	var st := _neu()
	var metall := Color(0.70, 0.71, 0.72)
	walze(st, 0.025, 1.85, Transform3D(Basis(), Vector3(0, 0.925, 0)), metall, 6)
	for i in 4:
		var w := PI * 0.25 + i * PI * 0.5
		balken(st, Vector3(0.025, 0.025, 1.45), Transform3D(Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, -0.12), Vector3(sin(w), 0, cos(w)) * 0.7 + Vector3(0, 1.82, 0)), metall)
	for r in [0.5, 0.9, 1.3]:
		for i in 4:
			var w := i * PI * 0.5
			balken(st, Vector3(r * 2.0, 0.01, 0.01), Transform3D(Basis(Vector3.UP, w), Vector3(sin(w), 0, cos(w)) * r + Vector3(0, 1.76, 0)), Color(0.9, 0.9, 0.9))
	var waesche := [[Vector3(-0.4, 0, 1.3), Color(0.95, 0.95, 0.93), 0.6], [Vector3(0.45, 0, 1.3), Color(0.55, 0.70, 0.88), 0.45],
		[Vector3(1.3, 0, 0.2), Color(0.85, 0.25, 0.22), 0.5], [Vector3(1.3, 0, -0.6), Color(0.95, 0.85, 0.35), 0.35],
		[Vector3(-0.2, 0, -0.9), Color(0.40, 0.62, 0.40), 0.55], [Vector3(-0.9, 0, 0.3), Color(0.92, 0.70, 0.78), 0.4],
		[Vector3(0.3, 0, -1.3), Color(0.95, 0.95, 0.93), 0.65]]
	for wsch in waesche:
		var p: Vector3 = wsch[0]
		var lang: float = wsch[2]
		var quer := absf(p.x) > absf(p.z)  # Teil haengt entlang der Leine
		var g := Vector3(0.012, lang, 0.5) if quer else Vector3(0.5, lang, 0.012)
		kiste(st, g, p + Vector3(0, 1.75 - lang * 0.5, 0), wsch[1])
	return _fertig(st)


## Trampolin (AP107): Sprungtuch 2,9 m in 0,85 m Hoehe, Randpolster (Instanzfarbe), sechs Beine, acht Netzstangen
## mit Ring oben.
static func trampolin() -> ArrayMesh:
	var st := _neu()
	walze(st, 1.6, 0.1, Transform3D(Basis(), Vector3(0, 0.80, 0)), Color.WHITE, 16)
	walze(st, 1.45, 0.04, Transform3D(Basis(), Vector3(0, 0.86, 0)), Color(0.06, 0.06, 0.07), 16)
	var metall := Color(0.30, 0.31, 0.33)
	for i in 6:
		var w := TAU * i / 6.0
		kiste(st, Vector3(0.05, 0.78, 0.05), Vector3(sin(w) * 1.5, 0.39, cos(w) * 1.5), metall)
	for i in 8:
		var w := TAU * i / 8.0
		var p := Vector3(sin(w), 0, cos(w)) * 1.58
		walze(st, 0.02, 1.7, Transform3D(Basis(), p + Vector3(0, 1.7, 0)), metall, 5)
		var w2 := TAU * (i + 1) / 8.0
		var p2 := Vector3(sin(w2), 0, cos(w2)) * 1.58
		var mitte := (p + p2) * 0.5 + Vector3(0, 2.55, 0)
		balken(st, Vector3(0.03, 0.03, p.distance_to(p2)), Transform3D(Basis.looking_at(p2 - p, Vector3.UP), mitte), Color(0.12, 0.12, 0.13))
	return _fertig(st)


## Geraetehaus (AP107): 2,2 x 1,8 m Holzhaeuschen (Instanzfarbe), Tuer nach -Z, Satteldach mit Dachpappe, First entlang X.
static func geraetehaus() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.2, 1.9, 1.8), Vector3(0, 0.95, 0), Color.WHITE)
	kiste(st, Vector3(0.8, 1.6, 0.04), Vector3(-0.4, 0.8, -0.91), Color(0.55, 0.55, 0.55))  # Tuer
	kiste(st, Vector3(0.5, 0.4, 0.04), Vector3(0.6, 1.3, -0.91), Color(0.25, 0.30, 0.34))  # Fenster
	var a := Vector3(-1.25, 1.9, -1.05)
	var b := Vector3(1.25, 1.9, -1.05)
	var c := Vector3(1.25, 1.9, 1.05)
	var d := Vector3(-1.25, 1.9, 1.05)
	var f1 := Vector3(-1.25, 2.45, 0)
	var f2 := Vector3(1.25, 2.45, 0)
	var pappe := Color(0.26, 0.26, 0.28)
	_flaeche(st, [a, f1, f2, b], pappe)
	_flaeche(st, [c, f2, f1, d], pappe)
	_flaeche(st, [Vector3(-1.1, 1.9, -0.9), Vector3(-1.1, 1.9, 0.9), Vector3(-1.1, 2.4, 0)], Color.WHITE)  # Giebel
	_flaeche(st, [Vector3(1.1, 1.9, -0.9), Vector3(1.1, 2.4, 0), Vector3(1.1, 1.9, 0.9)], Color.WHITE)
	return _fertig(st)


## Spielplatz am Wendehammer (AP107), 12 x 10 m, Mitte im Ursprung, -Z zum Wohnweg: Sandflaeche mit Holzrand, Schaukel
## mit zwei Sitzen (0,32 m, fuer Kinder), Rutsche mit Leiter, Wippe, Sandkasten, Bank am hinteren Rand (z = 4,2,
## Sitz nach -Z wie bank()). Lagen der Sitze und Spielgeraete fuer die Kinder: SPIELPLATZ_*.
const SPIELPLATZ_SCHAUKEL := [Vector3(-3.6, 0, 1.6), Vector3(-2.4, 0, 1.6)]
const SPIELPLATZ_SANDKASTEN := Vector3(-3.0, 0, -2.6)
const SPIELPLATZ_BANK := Vector3(0, 0, 4.2)


static func spielplatz() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(11.0, 0.05, 9.0), Vector3(0, 0.025, 0), Color(0.78, 0.70, 0.54))
	for r in [[Vector3(11.2, 0.12, 0.12), Vector3(0, 0.06, -4.55)], [Vector3(11.2, 0.12, 0.12), Vector3(0, 0.06, 4.55)],
			[Vector3(0.12, 0.12, 9.0), Vector3(-5.55, 0.06, 0)], [Vector3(0.12, 0.12, 9.0), Vector3(5.55, 0.06, 0)]]:
		kiste(st, r[0], r[1], HOLZ)
	# Schaukel: zwei A-Boecke, Querbalken in 2,2 m, Seile und Sitze
	var gruen := Color(0.24, 0.42, 0.26)
	for x in [-4.6, -1.4]:
		for s in [-1.0, 1.0]:
			balken(st, Vector3(0.1, 2.35, 0.1), Transform3D(Basis(Vector3.RIGHT, s * 0.28), Vector3(x, 1.1, 1.6 + s * 0.32)), gruen)
	kiste(st, Vector3(3.4, 0.12, 0.12), Vector3(-3.0, 2.2, 1.6), gruen)
	for sitz in SPIELPLATZ_SCHAUKEL:
		for dx in [-0.2, 0.2]:
			kiste(st, Vector3(0.02, 1.85, 0.02), sitz + Vector3(dx, 1.27, 0), Color(0.55, 0.50, 0.40))
		kiste(st, Vector3(0.48, 0.05, 0.22), sitz + Vector3(0, 0.32, 0), Color(0.80, 0.18, 0.14))
	# Rutsche: Podest auf vier Pfosten, Leiter hinten (+Z), Rutschflaeche nach -Z
	var rot := Color(0.85, 0.22, 0.16)
	var blau := Color(0.18, 0.38, 0.72)
	for p in [Vector3(2.5, 0, 1.5), Vector3(3.5, 0, 1.5), Vector3(2.5, 0, 2.5), Vector3(3.5, 0, 2.5)]:
		kiste(st, Vector3(0.1, 1.5, 0.1), p + Vector3(0, 0.75, 0), HOLZ)
	kiste(st, Vector3(1.1, 0.08, 1.1), Vector3(3.0, 1.45, 2.0), HOLZ)
	for x in [2.6, 3.4]:
		balken(st, Vector3(0.06, 1.7, 0.06), Transform3D(Basis(Vector3.RIGHT, -0.3), Vector3(x, 0.8, 2.85)), blau)
	for k in 4:
		kiste(st, Vector3(0.8, 0.04, 0.05), Vector3(3.0, 0.3 + k * 0.35, 2.7 + k * 0.1), blau)
	var neigung := atan2(1.4, 2.4)
	var rutsch_lage := Transform3D(Basis(Vector3.RIGHT, -neigung), Vector3(3.0, 0.75, 0.25))
	balken(st, Vector3(0.55, 0.04, 2.8), rutsch_lage, rot)
	for s in [-0.3, 0.3]:
		balken(st, Vector3(0.04, 0.18, 2.8), rutsch_lage * Transform3D(Basis(), Vector3(s, 0.08, 0)), rot)
	# Wippe: Bock und schraeger Balken mit Griffen
	kiste(st, Vector3(0.3, 0.42, 0.3), Vector3(3.0, 0.21, -2.4), HOLZ)
	var wippe := Transform3D(Basis(Vector3.BACK, 0.18), Vector3(3.0, 0.48, -2.4))
	balken(st, Vector3(3.2, 0.08, 0.24), wippe, blau)
	for x in [-1.2, 1.2]:
		balken(st, Vector3(0.04, 0.3, 0.3), wippe * Transform3D(Basis(), Vector3(x, 0.18, 0)), rot)
	# Sandkasten
	var sk := SPIELPLATZ_SANDKASTEN
	for r in [[Vector3(2.8, 0.25, 0.14), Vector3(0, 0.125, -1.33)], [Vector3(2.8, 0.25, 0.14), Vector3(0, 0.125, 1.33)],
			[Vector3(0.14, 0.25, 2.8), Vector3(-1.33, 0.125, 0)], [Vector3(0.14, 0.25, 2.8), Vector3(1.33, 0.125, 0)]]:
		kiste(st, r[0], sk + (r[1] as Vector3), HOLZ)
	kiste(st, Vector3(2.55, 0.08, 2.55), sk + Vector3(0, 0.1, 0), Color(0.86, 0.78, 0.58))
	st.append_from(bank(), 0, Transform3D(Basis(), SPIELPLATZ_BANK))
	return _fertig(st)


## Balkon (AP108) im Fensterraster der Fassade: Ursprung an der Wand auf Hoehe des Geschossbodens, -Z nach aussen.
## Platte 2,6 x 1,3 m, Bruestung 0,95 m (Instanzfarbe: weiss, hellgrau, sand, taubenblau). Variante 1 mit zwei
## Pflanzkuebeln, Variante 2 mit Satellitenschuessel und einem Kuebel.
static func balkon(variante: int) -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(2.6, 0.18, 1.3), Vector3(0, -0.09, -0.65), Color(0.72, 0.72, 0.70))
	var stahl := Color(0.22, 0.23, 0.25)  # AP178: Fuellung mit Luft darunter und darueber, Pfosten und Handlauf
	kiste(st, Vector3(2.52, 0.56, 0.03), Vector3(0, 0.46, -1.27), Color.WHITE)
	for x in [-1.28, 1.28]:
		kiste(st, Vector3(0.03, 0.56, 1.2), Vector3(x, 0.46, -0.65), Color.WHITE)
		kiste(st, Vector3(0.05, 1.0, 0.05), Vector3(x, 0.5, -1.28), stahl)
		kiste(st, Vector3(0.05, 0.05, 1.28), Vector3(x, 1.0, -0.65), stahl)
	kiste(st, Vector3(0.05, 1.0, 0.05), Vector3(0, 0.5, -1.29), stahl)
	kiste(st, Vector3(2.66, 0.06, 0.08), Vector3(0, 1.0, -1.28), stahl)
	var kuebel := Color(0.55, 0.36, 0.26)
	var gruen := Color(0.24, 0.42, 0.20)
	var kugel := SphereMesh.new()
	kugel.radius = 0.3
	kugel.height = 0.5
	kugel.radial_segments = 8
	kugel.rings = 4
	var orte: Array = []
	if variante == 1:
		orte = [Vector3(-0.85, 0, -0.95), Vector3(0.9, 0, -0.9)]
	elif variante == 2:
		orte = [Vector3(-0.85, 0, -0.95)]
		var schuessel := Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, 1.1), Vector3(0.8, 1.15, -1.22))
		walze(st, 0.32, 0.06, schuessel, Color(0.86, 0.86, 0.84), 12)
		kiste(st, Vector3(0.04, 0.4, 0.04), Vector3(0.8, 1.0, -1.25), Color(0.30, 0.31, 0.33))
	for o in orte:
		walze(st, 0.2, 0.36, Transform3D(Basis(), o + Vector3(0, 0.18, 0)), kuebel, 8)
		teil(st, kugel, Transform3D(Basis(), o + Vector3(0, 0.55, 0)), gruen, o + Vector3(0, 0.55, 0), 0.7)
	return _fertig(st)


## Blumenkasten (AP108) auf der Fensterbank: 1,3 m Kasten (Ursprung an der Wand, Unterkante), Blaetter und Blueten in
## Rot, Rosa, Weiss und Violett obenauf.
static func blumenkasten() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.3, 0.18, 0.2), Vector3(0, 0.09, -0.12), Color(0.62, 0.36, 0.24))
	kiste(st, Vector3(1.26, 0.1, 0.22), Vector3(0, 0.22, -0.12), Color(0.22, 0.40, 0.18))
	var blueten := [Color(0.85, 0.12, 0.14), Color(0.92, 0.45, 0.62), Color(0.95, 0.95, 0.92), Color(0.55, 0.30, 0.70)]
	for i in 11:
		var x := -0.55 + i * 0.11
		var z := -0.12 + (0.05 if i % 2 == 0 else -0.05)
		kiste(st, Vector3(0.09, 0.08, 0.09), Vector3(x, 0.3 + 0.03 * float(i % 3), z), blueten[(i * 7) % 4])
	return _fertig(st)


## Hund an der Leine (AP109) fuer den Figuren-Shader: Beine als Glieder 1/2 (diagonal gleich, Drehpunkt Schulter 0,36 m),
## Fell aus der Haarfarbe der Figur (Bereich 4), Bauch, Halsband und Leine als Vertexfarbe. Der Hund laeuft 0,75 m
## rechts und 0,5 m vor seinem Halter (HUND_VERSATZ); die Leine endet an dessen rechter Hand (HUND_HAND).
const HUND_VERSATZ := Vector3(0.75, 0, -0.5)
const HUND_HAND := Vector3(0.245, 0.8, 0.0)


static func hund() -> ArrayMesh:
	var st := _neu()
	var schulter := 0.36
	for b in [[Vector3(-0.07, 0.18, -0.2), 1.0], [Vector3(0.07, 0.18, -0.2), 2.0], [Vector3(-0.07, 0.18, 0.2), 2.0], [Vector3(0.07, 0.18, 0.2), 1.0]]:
		_figurteil(st, _box(Vector3(0.07, 0.36, 0.07)), b[0], Color.WHITE, b[1], schulter, 4.0)
	_figurteil(st, _box(Vector3(0.22, 0.22, 0.58)), Vector3(0, 0.44, 0), Color.WHITE, 0.0, 0.0, 4.0)
	_figurteil(st, _box(Vector3(0.18, 0.18, 0.2)), Vector3(0, 0.6, -0.33), Color.WHITE, 0.0, 0.0, 4.0)
	_figurteil(st, _box(Vector3(0.1, 0.09, 0.13)), Vector3(0, 0.56, -0.48), Color.WHITE, 0.0, 0.0, 4.0)
	_figurteil(st, _box(Vector3(0.04, 0.04, 0.03)), Vector3(0, 0.6, -0.55), Color(0.05, 0.05, 0.05), 0.0, 0.0, 0.0)  # Nase
	for x in [-0.07, 0.07]:
		_figurteil(st, _box(Vector3(0.05, 0.1, 0.04)), Vector3(x, 0.72, -0.3), Color.WHITE, 0.0, 0.0, 4.0)  # Ohren
	_figurteil(st, _box(Vector3(0.2, 0.04, 0.06)), Vector3(0, 0.52, -0.22), Color(0.75, 0.12, 0.10), 0.0, 0.0, 0.0)  # Halsband
	_figurteil_lage(st, _box(Vector3(0.04, 0.04, 0.3)), Transform3D(Basis(Vector3.RIGHT, 0.7), Vector3(0, 0.56, 0.36)), Color.WHITE, 0.0, 0.0, 4.0)  # Rute
	# Leine vom Halsband zur Hand des Halters (im Bezugssystem des Hundes)
	var von := Vector3(0, 0.52, -0.22)
	var bis := HUND_HAND - HUND_VERSATZ
	var lage := Transform3D(Basis.looking_at(bis - von, Vector3.UP), (von + bis) * 0.5)
	_figurteil_lage(st, _box(Vector3(0.015, 0.015, von.distance_to(bis))), lage, Color(0.15, 0.12, 0.10), 0.0, 0.0, 0.0)
	return _fertig(st)


static func _figurteil_lage(st: SurfaceTool, form: PrimitiveMesh, lage: Transform3D, farbe: Color, glied: float, drehpunkt: float, bereich: float) -> void:
	var a := form.get_mesh_arrays()
	var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var indizes: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in indizes:
		st.set_color(farbe)
		st.set_uv(Vector2(glied, drehpunkt))
		st.set_uv2(Vector2(bereich, 0.0))
		st.set_normal((lage.basis * normalen[i]).normalized())
		st.add_vertex(lage * ecken[i])


# ------------------------------------------------------------------ Runde 14 (AP110-AP112)
## Duenne Flaeche (Tuch, Plane) von beiden Seiten sichtbar, beliebig viele Ecken (Faecher um die erste Ecke).
static func _tuch(st: SurfaceTool, ecken: Array, farbe: Color) -> void:
	_flaeche(st, ecken, farbe)
	var rueck := ecken.duplicate()
	rueck.reverse()
	_flaeche(st, rueck, farbe)


## Kegel (Sandhaufen, Aushub, Karussellspitze) als PrimitiveMesh: unten Radius r, oben spitz zulaufend auf r_oben.
static func kegel(st: SurfaceTool, r: float, r_oben: float, hoehe: float, lage: Transform3D, farbe: Color, segmente: int = 10) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r_oben
	c.height = hoehe
	c.radial_segments = segmente
	c.rings = 1
	teil(st, c, lage, farbe)


## Stab zwischen zwei Punkten (Seile, Rohre, Streben), Querschnitt dicke x dicke.
static func stab(st: SurfaceTool, von: Vector3, bis: Vector3, dicke: float, farbe: Color) -> void:
	var d := bis - von
	if d.length() < 0.001:
		return
	var oben := Vector3.UP if absf(d.normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	balken(st, Vector3(dicke, dicke, d.length()), Transform3D(Basis.looking_at(d, oben), (von + bis) * 0.5), farbe)


const MARKT_MARKISEN := [[Color(0.86, 0.16, 0.13), Color(0.93, 0.91, 0.86)], [Color(0.16, 0.38, 0.28), Color(0.93, 0.91, 0.86)],
	[Color(0.18, 0.30, 0.55), Color(0.93, 0.91, 0.86)], [Color(0.86, 0.58, 0.12), Color(0.93, 0.91, 0.86)],
	[Color(0.45, 0.20, 0.40), Color(0.93, 0.91, 0.86)]]
## Waren je Standart: 0 Obst, 1 Gemuese, 2 Blumen, 3 Kaese und Brot, 4 Fisch (Gruentoene so, dass der Requisiten-Shader
## sie nicht fuer Laub haelt: kein Wiegen im Wind, kein Herbstlaub).
const MARKT_WAREN := [
	[Color(0.80, 0.12, 0.10), Color(0.95, 0.78, 0.15), Color(0.95, 0.50, 0.10), Color(0.66, 0.72, 0.25), Color(0.40, 0.10, 0.30), Color(0.90, 0.85, 0.30)],
	[Color(0.38, 0.58, 0.47), Color(0.92, 0.45, 0.10), Color(0.82, 0.14, 0.10), Color(0.45, 0.22, 0.45), Color(0.80, 0.72, 0.50), Color(0.30, 0.50, 0.42)],
	[Color(0.92, 0.45, 0.62), Color(0.95, 0.95, 0.92), Color(0.95, 0.80, 0.15), Color(0.55, 0.30, 0.70), Color(0.85, 0.15, 0.20), Color(0.95, 0.60, 0.20)],
	[Color(0.95, 0.80, 0.35), Color(0.62, 0.40, 0.20), Color(0.90, 0.70, 0.25), Color(0.55, 0.32, 0.16), Color(0.96, 0.92, 0.80), Color(0.80, 0.55, 0.25)],
	[Color(0.85, 0.88, 0.90), Color(0.60, 0.64, 0.68), Color(0.85, 0.45, 0.35), Color(0.95, 0.85, 0.20), Color(0.70, 0.74, 0.78), Color(0.90, 0.92, 0.94)]]
const MARKT_STAND_BREITE := 3.2  ## Abstand der Staende in einer Reihe: 3,6 m


## Marktstand (AP110, AP162), Ursprung Mitte am Boden, Kundschaft vor -Z: Tisch mit faltigem Tuch, Gestell, gestreifte
## Markise mit gebogtem Volant (vorn 2,25 m, hinten 2,55 m), Lattenkisten hinter dem Stand. Die Ware ist ein eigenes Netz
## (WeltMarktware), damit sie nur in der Naehe fein sein muss.
static func marktstand(v: int) -> ArrayMesh:
	var st := _neu()
	var mk: Array = MARKT_MARKISEN[v % MARKT_MARKISEN.size()]
	var tuch: Color = mk[0]
	kiste(st, Vector3(3.04, 0.05, 1.14), Vector3(0, 0.86, 0), WEISS)
	for i in 24:  # Falten: Streifen abwechselnd vor und zurueck, leicht unterschiedlich hell
		var x0 := -1.52 + 3.04 * i / 24
		var x1 := -1.52 + 3.04 * (i + 1) / 24
		var z0 := -0.57 - 0.022 * (i % 2)
		var z1 := -0.57 - 0.022 * ((i + 1) % 2)
		var f := tuch if i % 2 == 0 else tuch.darkened(0.12)
		# nur die Aussenseite: eine Rueckseite am selben Ort wuerfe Schattenflimmern auf die Vorderseite
		_flaeche(st, [Vector3(x1, 0.835, -0.57), Vector3(x1, 0.06, z1), Vector3(x0, 0.06, z0), Vector3(x0, 0.835, -0.57)], f)
	kiste(st, Vector3(0.02, 0.82, 1.14), Vector3(-1.52, 0.47, 0), tuch)
	kiste(st, Vector3(0.02, 0.82, 1.14), Vector3(1.52, 0.47, 0), tuch)
	for x in [-1.5, 1.5]:
		walze(st, 0.028, 2.25, Transform3D(Basis(), Vector3(x, 1.125, -0.85)), STAHL, 6)
		walze(st, 0.028, 2.55, Transform3D(Basis(), Vector3(x, 1.275, 0.75)), STAHL, 6)
		stab(st, Vector3(x, 2.24, -0.85), Vector3(x, 2.54, 0.75), 0.04, STAHL)
	kiste(st, Vector3(3.05, 0.05, 0.05), Vector3(0, 2.53, 0.75), STAHL)
	var n := 8
	for i in n:
		var x0 := -1.6 + 3.2 * i / n
		var x1 := -1.6 + 3.2 * (i + 1) / n
		var f: Color = mk[i % 2]
		_tuch(st, [Vector3(x0, 2.27, -0.95), Vector3(x1, 2.27, -0.95), Vector3(x1, 2.57, 0.8), Vector3(x0, 2.57, 0.8)], f)
		var bogen: Array = [Vector3(x0, 2.27, -0.95)]  # Volant mit rundem Zipfel
		for k in 5:
			var w := PI * k / 4.0
			bogen.append(Vector3(lerpf(x0, x1, 0.5 - 0.5 * cos(w)), 2.12 - 0.11 * sin(w), -0.95))
		bogen.append(Vector3(x1, 2.27, -0.95))
		_tuch(st, bogen, f)
	for k in 3:
		WeltMarktware.lattenkiste(st, Transform3D(Basis(Vector3.UP, 0.08 * (k - 1)), Vector3(-0.9 + (k % 2) * 0.62, 0.15 + (k / 2) * 0.3, 1.05)), 0.55, 0.29, 0.4)
	return _fertig(st)


## Festzelt (AP111), 18 x 10 m, offen nach -Z: weisse Planen an den Seiten und hinten, Satteldach (Traufe 2,6 m,
## First 4,2 m), Masten vorn, Biertische mit Baenken (FESTZELT_TISCHE), Theke hinten rechts, Lichter unter dem First.
const FESTZELT_TISCHE := [Vector3(-6, 0, -2.5), Vector3(-1, 0, -2.5), Vector3(4, 0, -2.5), Vector3(-6, 0, 0.5), Vector3(-1, 0, 0.5),
	Vector3(4, 0, 0.5), Vector3(-6, 0, 3.0), Vector3(-1, 0, 3.0)]


static func festzelt() -> ArrayMesh:
	var st := _neu()
	var plane := Color(0.95, 0.95, 0.93)
	var bx := 9.0
	var bz := 5.0
	_tuch(st, [Vector3(-bx, 0, bz), Vector3(bx, 0, bz), Vector3(bx, 2.6, bz), Vector3(-bx, 2.6, bz)], plane)
	for x in [-bx, bx]:
		_tuch(st, [Vector3(x, 0, -bz), Vector3(x, 0, bz), Vector3(x, 2.6, bz), Vector3(x, 2.6, -bz)], plane)
		_tuch(st, [Vector3(x, 2.6, -bz), Vector3(x, 2.6, bz), Vector3(x, 4.2, 0)], plane)
	_tuch(st, [Vector3(-bx - 0.2, 2.5, -bz - 0.2), Vector3(bx + 0.2, 2.5, -bz - 0.2), Vector3(bx + 0.2, 4.2, 0), Vector3(-bx - 0.2, 4.2, 0)], plane)
	_tuch(st, [Vector3(-bx - 0.2, 4.2, 0), Vector3(bx + 0.2, 4.2, 0), Vector3(bx + 0.2, 2.5, bz + 0.2), Vector3(-bx - 0.2, 2.5, bz + 0.2)], plane)
	var x := -bx
	while x <= bx + 0.01:
		kiste(st, Vector3(0.1, 2.6, 0.1), Vector3(x, 1.3, -bz), Color(0.60, 0.62, 0.64))
		x += 3.0
	kiste(st, Vector3(bx * 2.0, 0.12, 0.08), Vector3(0, 2.62, -bz), Color(0.60, 0.62, 0.64))
	for t in FESTZELT_TISCHE:
		kiste(st, Vector3(2.2, 0.04, 0.6), t + Vector3(0, 0.76, 0), HOLZ)
		for s in [-0.55, 0.55]:
			kiste(st, Vector3(2.2, 0.04, 0.25), t + Vector3(0, 0.45, s), HOLZ)
			for e in [-0.9, 0.9]:
				kiste(st, Vector3(0.04, 0.45, 0.2), t + Vector3(e, 0.22, s), STAHL)
		for e in [-0.85, 0.85]:
			kiste(st, Vector3(0.04, 0.74, 0.5), t + Vector3(e, 0.37, 0), STAHL)
	kiste(st, Vector3(3.5, 1.1, 0.7), Vector3(6.2, 0.55, 3.6), Color(0.40, 0.26, 0.16))
	kiste(st, Vector3(3.5, 0.06, 0.9), Vector3(6.2, 1.13, 3.6), HOLZ)
	for k in 6:
		kiste(st, Vector3(0.5, 0.5, 0.5), Vector3(5.0 + (k % 3) * 0.6, 0.25 + (k / 3) * 0.5, 4.5), Color(0.50, 0.32, 0.18))  # Faesser
	for k in 12:
		kiste(st, Vector3(0.12, 0.12, 0.12), Vector3(-8.25 + k * 1.5, 3.95, 0), LEUCHTE)
	return _fertig(st)


## Festbude (AP111), 3 x 2 m, Theke nach -Z: Holzwaende, Klappe als Vordach, farbiges Schildband, Dach nach hinten
## geneigt. v: 0 Imbiss (rot), 1 Getraenke (blau), 2 Suesses (rosa), 3 Losbude (gelb).
const BUDEN_FARBEN := [Color(0.78, 0.16, 0.12), Color(0.16, 0.34, 0.62), Color(0.90, 0.48, 0.66), Color(0.92, 0.74, 0.12)]


static func bude(v: int) -> ArrayMesh:
	var st := _neu()
	var f: Color = BUDEN_FARBEN[v % BUDEN_FARBEN.size()]
	var holz := Color(0.62, 0.46, 0.30)
	kiste(st, Vector3(3.0, 2.5, 0.08), Vector3(0, 1.25, 1.0), holz)
	for x in [-1.5, 1.5]:
		kiste(st, Vector3(0.08, 2.5, 2.0), Vector3(x, 1.25, 0), holz)
	kiste(st, Vector3(3.0, 1.0, 0.08), Vector3(0, 0.5, -1.0), holz)
	kiste(st, Vector3(3.1, 0.06, 0.45), Vector3(0, 1.03, -1.1), Color(0.86, 0.84, 0.80))
	kiste(st, Vector3(3.1, 0.4, 0.08), Vector3(0, 2.3, -1.0), f)
	kiste(st, Vector3(3.0, 0.04, 2.0), Vector3(0, 0.02, 0), Color(0.45, 0.40, 0.34))
	_tuch(st, [Vector3(-1.65, 2.5, -1.15), Vector3(1.65, 2.5, -1.15), Vector3(1.65, 2.75, 1.15), Vector3(-1.65, 2.75, 1.15)], f.darkened(0.2))
	_tuch(st, [Vector3(-1.6, 2.1, -1.04), Vector3(1.6, 2.1, -1.04), Vector3(1.6, 2.1, -1.8), Vector3(-1.6, 2.1, -1.8)], f)  # Klappe
	for k in 5:  # Gluehbirnen an der Klappe
		kiste(st, Vector3(0.08, 0.08, 0.08), Vector3(-1.4 + k * 0.7, 2.04, -1.75), LEUCHTE)
	for k in 4:  # Ware auf der Theke
		kiste(st, Vector3(0.3, 0.18, 0.25), Vector3(-1.1 + k * 0.72, 1.15, -1.1), f.lightened(0.35) if k % 2 == 0 else WEISS)
	return _fertig(st)


## Kinderkarussell (AP111), dreht sich als Ganzes um Y (Platzleben): Plattform 4,2 m, Mittelsaeule, gestreiftes
## Kegeldach, acht Stangen mit Pferdchen und Autos in zwei Hoehen, Gluehbirnen am Dachrand.
static func karussell() -> ArrayMesh:
	var st := _neu()
	walze(st, 4.2, 0.35, Transform3D(Basis(), Vector3(0, 0.175, 0)), Color(0.80, 0.70, 0.40), 20)
	walze(st, 4.25, 0.1, Transform3D(Basis(), Vector3(0, 0.36, 0)), Color(0.70, 0.15, 0.15), 20)
	walze(st, 0.9, 3.0, Transform3D(Basis(), Vector3(0, 1.85, 0)), Color(0.92, 0.85, 0.60), 12)
	var rand := 16
	for i in rand:
		var a0 := TAU * i / rand
		var a1 := TAU * (i + 1) / rand
		var p0 := Vector3(cos(a0) * 4.6, 3.3, sin(a0) * 4.6)
		var p1 := Vector3(cos(a1) * 4.6, 3.3, sin(a1) * 4.6)
		var f := Color(0.85, 0.15, 0.15) if i % 2 == 0 else Color(0.96, 0.94, 0.88)
		_tuch(st, [Vector3(0, 4.6, 0), p1, p0], f)
		_tuch(st, [p0, p1, p1 - Vector3(0, 0.35, 0), p0 - Vector3(0, 0.35, 0)], f)
		kiste(st, Vector3(0.09, 0.09, 0.09), p0 - Vector3(0, 0.4, 0), LEUCHTE)
	var farben := [Color(0.95, 0.95, 0.92), Color(0.30, 0.20, 0.12), Color(0.85, 0.20, 0.15), Color(0.20, 0.45, 0.80)]
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(cos(a) * 3.2, 0, sin(a) * 3.2)
		walze(st, 0.035, 2.9, Transform3D(Basis(), p + Vector3(0, 1.85, 0)), Color(0.85, 0.75, 0.30), 6)
		var y := 1.0 if i % 2 == 0 else 1.35
		var b := Basis(Vector3.UP, -a)
		var f: Color = farben[i % farben.size()]
		if i % 4 == 3:  # Auto
			balken(st, Vector3(0.5, 0.35, 0.9), Transform3D(b, p + Vector3(0, 0.55, 0)), f)
		else:  # Pferdchen: Rumpf, Hals, Kopf, Beine
			balken(st, Vector3(0.28, 0.32, 0.8), Transform3D(b, p + Vector3(0, y, 0)), f)
			balken(st, Vector3(0.18, 0.4, 0.18), Transform3D(b, p + Vector3(0, y + 0.3, 0) + b * Vector3(0, 0, -0.38)), f)
			balken(st, Vector3(0.16, 0.16, 0.3), Transform3D(b, p + Vector3(0, y + 0.5, 0) + b * Vector3(0, 0, -0.5)), f)
			for e in [Vector3(-0.1, -0.35, -0.3), Vector3(0.1, -0.35, -0.3), Vector3(-0.1, -0.35, 0.3), Vector3(0.1, -0.35, 0.3)]:
				balken(st, Vector3(0.06, 0.38, 0.06), Transform3D(b, p + Vector3(0, y, 0) + b * e), f)
	return _fertig(st)


## Lichter- und Wimpelketten (AP111) zwischen Masten: punkte = Mastspitzen (Weltlage relativ zum Ursprung des Meshes).
## Je Strecke ein Draht mit Durchhang, Gluehbirnen alle 0,9 m (leuchten am Abend) und darunter Wimpel in vier Farben.
static func lichterkette(punkte: Array, durchhang: float) -> ArrayMesh:
	var st := _neu()
	var wimpel := [Color(0.85, 0.15, 0.15), Color(0.95, 0.80, 0.15), Color(0.20, 0.45, 0.80), Color(0.20, 0.60, 0.30)]
	var zaehler := 0
	for i in punkte.size() - 1:
		var a: Vector3 = punkte[i]
		var b: Vector3 = punkte[i + 1]
		var n := maxi(2, int(a.distance_to(b) / 0.9))
		var vorher := a
		for k in range(1, n + 1):
			var t := float(k) / n
			var p := a.lerp(b, t) - Vector3(0, 4.0 * durchhang * t * (1.0 - t), 0)
			stab(st, vorher, p, 0.015, Color(0.12, 0.12, 0.12))
			if k < n:
				kiste(st, Vector3(0.08, 0.1, 0.08), p - Vector3(0, 0.07, 0), LEUCHTE)
				var w: Color = wimpel[zaehler % wimpel.size()]
				var quer := (b - a).normalized() * 0.16
				var u := p - Vector3(0, 0.55, 0)
				_tuch(st, [u - quer, u + quer, u - Vector3(0, 0.32, 0)], w)
				zaehler += 1
			vorher = p
	return _fertig(st)


## Mast fuer Lichterketten (AP111): 6 m, Fuss mit Betonklotz.
static func festmast() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(0.6, 0.3, 0.6), Vector3(0, 0.15, 0), Color(0.62, 0.62, 0.60))
	walze(st, 0.06, 6.0, Transform3D(Basis(), Vector3(0, 3.0, 0)), Color(0.85, 0.85, 0.85), 8)
	return _fertig(st)


## Innungsstand (AP111), Faltpavillon 4 x 4 m, offen nach -Z: vier Beine, Pyramidendach, blauer Volant (Schrift
## setzt WeltPlatzleben als Label3D), Rueckwand, Tisch mit Prospekten, Roll-up-Banner.
const INNUNG_BLAU := Color(0.10, 0.26, 0.55)


static func pavillon() -> ArrayMesh:
	var st := _neu()
	var weiss := Color(0.96, 0.96, 0.95)
	for x in [-2.0, 2.0]:
		for z in [-2.0, 2.0]:
			kiste(st, Vector3(0.06, 2.2, 0.06), Vector3(x, 1.1, z), Color(0.70, 0.72, 0.74))
	var ecken := [Vector3(-2.05, 2.2, -2.05), Vector3(2.05, 2.2, -2.05), Vector3(2.05, 2.2, 2.05), Vector3(-2.05, 2.2, 2.05)]
	for i in 4:
		_tuch(st, [Vector3(0, 3.1, 0), ecken[(i + 1) % 4], ecken[i]], weiss)
		_tuch(st, [ecken[i], ecken[(i + 1) % 4], ecken[(i + 1) % 4] - Vector3(0, 0.3, 0), ecken[i] - Vector3(0, 0.3, 0)], INNUNG_BLAU)
	_tuch(st, [Vector3(-2.0, 0, 2.0), Vector3(2.0, 0, 2.0), Vector3(2.0, 1.9, 2.0), Vector3(-2.0, 1.9, 2.0)], weiss)
	kiste(st, Vector3(1.8, 0.75, 0.7), Vector3(0, 0.375, -1.2), weiss)
	kiste(st, Vector3(1.8, 0.2, 0.02), Vector3(0, 0.6, -1.56), INNUNG_BLAU)
	for k in 4:
		kiste(st, Vector3(0.22, 0.03 + 0.02 * (k % 2), 0.3), Vector3(-0.6 + k * 0.4, 0.77, -1.2), [WEISS, INNUNG_BLAU][k % 2])
	kiste(st, Vector3(0.85, 2.0, 0.03), Vector3(-1.5, 1.05, 1.6), INNUNG_BLAU)
	kiste(st, Vector3(0.65, 0.5, 0.01), Vector3(-1.5, 1.5, 1.58), WEISS)
	kiste(st, Vector3(0.9, 0.08, 0.25), Vector3(-1.5, 0.04, 1.6), Color(0.70, 0.72, 0.74))
	return _fertig(st)


## Rohbau eines Einfamilienhauses (AP112), 10 x 9 m, Front nach -Z: Bodenplatte, Erdgeschoss aus Kalksandstein mit Tuer-
## und Fensteroeffnungen, Decke, angefangene Obergeschosswaende, Anschlusseisen; Geruest an Front und rechter Seite.
static func rohbau() -> ArrayMesh:
	var st := _neu()
	var stein := Color(0.86, 0.85, 0.81)
	var beton := Color(0.62, 0.62, 0.60)
	var bx := 5.0
	var bz := 4.5
	kiste(st, Vector3(10.6, 0.3, 9.6), Vector3(0, 0.15, 0), beton)
	# Erdgeschoss: Front mit Tuer (Mitte) und zwei Fenstern, Rueckwand mit Terrassentuer, Seiten mit je einem Fenster
	_wand_mit_oeffnungen(st, Vector3(0, 0.3, -bz), Vector3.RIGHT, bx * 2.0, 2.75, [[0.0, 1.1, 0.0, 2.1], [-3.0, 1.3, 0.9, 2.2], [3.0, 1.3, 0.9, 2.2]], stein)
	_wand_mit_oeffnungen(st, Vector3(0, 0.3, bz), Vector3.RIGHT, bx * 2.0, 2.75, [[1.5, 2.4, 0.0, 2.2]], stein)
	_wand_mit_oeffnungen(st, Vector3(-bx, 0.3, 0), Vector3.BACK, bz * 2.0, 2.75, [[0.0, 1.2, 0.9, 2.2]], stein)
	_wand_mit_oeffnungen(st, Vector3(bx, 0.3, 0), Vector3.BACK, bz * 2.0, 2.75, [[-1.0, 1.2, 0.9, 2.2]], stein)
	kiste(st, Vector3(10.3, 0.25, 9.3), Vector3(0, 3.175, 0), beton)
	# Obergeschoss: hintere und linke Wand halb hoch, Front erst eine Reihe
	kiste(st, Vector3(10.0, 1.25, 0.3), Vector3(0, 3.925, bz - 0.15), stein)
	kiste(st, Vector3(0.3, 1.25, 9.0), Vector3(-bx + 0.15, 3.925, 0), stein)
	kiste(st, Vector3(4.0, 0.5, 0.3), Vector3(-3.0, 3.55, -bz + 0.15), stein)
	for k in 9:
		kiste(st, Vector3(0.025, 0.7, 0.025), Vector3(1.0 + (k % 3) * 1.2, 3.65, -bz + 0.15 + (k / 3) * 0.04), Color(0.35, 0.22, 0.15))
	# Geruest: Staender 1,0 m vor der Wand, Lagen in 2,0 und 4,0 m mit Bohlen, je Feld eine Diagonale
	var verzinkt := Color(0.62, 0.64, 0.66)
	for seite in [[Vector3(-bx - 0.5, 0, -bz - 1.0), Vector3.RIGHT, bx * 2.0 + 1.0], [Vector3(bx + 1.0, 0, -bz - 0.5), Vector3.BACK, bz * 2.0 + 1.0]]:
		var anfang: Vector3 = seite[0]
		var r: Vector3 = seite[1]
		var lang: float = seite[2]
		var aussen := r.cross(Vector3.UP)  # zur Wand hin (innere Staenderreihe 0,3 m vor der Wand)
		var felder := int(ceil(lang / 2.5))
		for i in felder + 1:
			var p := anfang + r * minf(i * 2.5, lang)
			for tiefe in [0.0, 0.7]:
				kiste(st, Vector3(0.05, 5.0, 0.05), p + aussen * tiefe + Vector3(0, 2.5, 0), verzinkt)
			if i < felder:
				var q := anfang + r * minf((i + 1) * 2.5, lang)
				stab(st, p + aussen * 0.7 + Vector3(0, 0.1, 0), q + aussen * 0.7 + Vector3(0, 2.0, 0), 0.04, verzinkt)
		for y in [2.0, 4.0]:
			for tiefe in [0.0, 0.7]:
				stab(st, anfang + aussen * tiefe + Vector3(0, y + 1.0, 0), anfang + r * lang + aussen * tiefe + Vector3(0, y + 1.0, 0), 0.04, verzinkt)
			balken(st, Vector3(0.6, 0.05, lang), Transform3D(Basis.looking_at(r, Vector3.UP), anfang + r * lang * 0.5 + aussen * 0.35 + Vector3(0, y, 0)), HOLZ)
	return _fertig(st)


## Wand mit Oeffnungen: mitte unten (Boden der Wand), r = Richtung entlang der Wand, oeffnungen [u, breite, unten, oben].
static func _wand_mit_oeffnungen(st: SurfaceTool, mitte: Vector3, r: Vector3, laenge: float, hoehe: float, oeffnungen: Array, farbe: Color) -> void:
	var b := Basis.looking_at(Vector3.UP.cross(r), Vector3.UP)  # lokale X entlang r
	var teile := [[-laenge * 0.5, laenge * 0.5]]
	for o in oeffnungen:
		var u: float = o[0]
		var w: float = float(o[1]) * 0.5
		var neu: Array = []
		for t in teile:
			if u - w > t[0]:
				neu.append([t[0], minf(t[1], u - w)])
			if u + w < t[1]:
				neu.append([maxf(t[0], u + w), t[1]])
		teile = neu
		kiste_lokal(st, b, mitte, Vector3(u, float(o[3]) + (hoehe - float(o[3])) * 0.5, 0), Vector3(w * 2.0, hoehe - float(o[3]), 0.3), farbe)
		if float(o[2]) > 0.0:
			kiste_lokal(st, b, mitte, Vector3(u, float(o[2]) * 0.5, 0), Vector3(w * 2.0, float(o[2]), 0.3), farbe)
	for t in teile:
		kiste_lokal(st, b, mitte, Vector3((t[0] + t[1]) * 0.5, hoehe * 0.5, 0), Vector3(t[1] - t[0], hoehe, 0.3), farbe)


static func kiste_lokal(st: SurfaceTool, b: Basis, ursprung: Vector3, mitte: Vector3, groesse: Vector3, farbe: Color) -> void:
	if groesse.x <= 0.001 or groesse.y <= 0.001:
		return
	balken(st, groesse, Transform3D(b, ursprung + b * mitte), farbe)


## Bauzaun-Feld (AP112), 3,5 m (Mitte im Ursprung, entlang X): Rohrrahmen, Gitter, Betonfuesse.
static func bauzaun() -> ArrayMesh:
	var st := _neu()
	var rohr := Color(0.70, 0.72, 0.74)
	for x in [-1.72, 1.72]:
		kiste(st, Vector3(0.04, 2.0, 0.04), Vector3(x, 1.15, 0), rohr)
		kiste(st, Vector3(0.65, 0.14, 0.22), Vector3(x, 0.07, 0), Color(0.55, 0.55, 0.53))
	for y in [0.15, 2.15]:
		kiste(st, Vector3(3.44, 0.04, 0.04), Vector3(0, y, 0), rohr)
	for k in 17:
		kiste(st, Vector3(0.012, 2.0, 0.012), Vector3(-1.6 + k * 0.2, 1.15, 0), rohr)
	for y in [0.65, 1.15, 1.65]:
		kiste(st, Vector3(3.44, 0.012, 0.012), Vector3(0, y, 0), rohr)
	return _fertig(st)


## Bauwagen (AP112), 5 x 2,3 m, Tuer nach -Z; Wandfarbe aus der Instanzfarbe (Vertexfarbe weiss).
static func bauwagen() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(5.0, 2.1, 2.3), Vector3(0, 1.55, 0), Color.WHITE)
	kiste(st, Vector3(5.1, 0.08, 2.4), Vector3(0, 2.64, 0), Color(0.30, 0.30, 0.32))
	for x in [-1.5, 1.5]:
		for z in [-1.0, 1.0]:
			walze(st, 0.32, 0.2, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0.32, z * 1.05)), Color(0.12, 0.12, 0.12), 10)
	kiste(st, Vector3(0.9, 1.9, 0.03), Vector3(1.4, 1.45, -1.16), Color(0.30, 0.30, 0.32))
	for x in [-1.6, -0.2]:
		kiste(st, Vector3(1.0, 0.6, 0.03), Vector3(x, 1.85, -1.16), Color(0.25, 0.32, 0.38))
	kiste(st, Vector3(0.9, 0.2, 0.5), Vector3(1.4, 0.3, -1.45), Color(0.40, 0.40, 0.42))
	return _fertig(st)


## Baustellentoilette (AP112), 1,1 x 1,1 x 2,3 m, blau.
static func dixi() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(1.1, 2.2, 1.1), Vector3(0, 1.1, 0), Color(0.15, 0.35, 0.70))
	kiste(st, Vector3(1.2, 0.1, 1.2), Vector3(0, 2.25, 0), Color(0.90, 0.90, 0.88))
	kiste(st, Vector3(0.75, 1.9, 0.02), Vector3(0, 1.05, -0.56), Color(0.12, 0.30, 0.62))
	return _fertig(st)


## Baustoffe (AP112): Sandhaufen, Steinpaletten, Kuebel.
static func baustoffe() -> ArrayMesh:
	var st := _neu()
	kegel(st, 1.7, 0.25, 1.1, Transform3D(Basis(), Vector3(0, 0.55, 0)), Color(0.82, 0.70, 0.48), 12)
	for k in 3:
		var p := Vector3(2.6 + k * 1.4, 0, 0.2)
		kiste(st, Vector3(1.2, 0.14, 1.0), p + Vector3(0, 0.07, 0), HOLZ)
		kiste(st, Vector3(1.1, 0.9 - 0.25 * (k % 2), 0.95), p + Vector3(0, 0.14 + (0.9 - 0.25 * (k % 2)) * 0.5, 0), Color(0.88, 0.87, 0.83))
	walze(st, 0.3, 0.4, Transform3D(Basis(), Vector3(1.6, 0.2, -1.4)), Color(0.15, 0.15, 0.16), 10)
	return _fertig(st)


## Baukran (AP112), Obendreher: Turm (18 m, Gittermast) als eigenes Mesh, Ausleger (dreht sich, Platzleben) mit
## Gegenausleger, Ballast, Turmspitze, Abspannung, Laufkatze und Haken. Gelb, Ballast grau.
const KRAN_GELB := Color(0.95, 0.72, 0.08)
const KRAN_HOEHE := 18.0


static func kran_turm() -> ArrayMesh:
	var st := _neu()
	kiste(st, Vector3(4.0, 0.5, 4.0), Vector3(0, 0.25, 0), Color(0.55, 0.55, 0.53))
	var h := KRAN_HOEHE
	var e := 0.6
	for x in [-e, e]:
		for z in [-e, e]:
			kiste(st, Vector3(0.1, h, 0.1), Vector3(x, h * 0.5 + 0.5, z), KRAN_GELB)
	var y := 0.5
	var k := 0
	while y < h:
		for s in 4:
			var a := Vector3(-e, 0, -e).rotated(Vector3.UP, s * PI * 0.5)
			var b := Vector3(e, 0, -e).rotated(Vector3.UP, s * PI * 0.5)
			stab(st, a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.06, KRAN_GELB)
			if k % 2 == 0:
				stab(st, a + Vector3(0, y, 0), b + Vector3(0, y + 2.0, 0), 0.05, KRAN_GELB)
			else:
				stab(st, b + Vector3(0, y, 0), a + Vector3(0, y + 2.0, 0), 0.05, KRAN_GELB)
		y += 2.0
		k += 1
	kiste(st, Vector3(1.6, 0.6, 1.6), Vector3(0, h + 0.8, 0), KRAN_GELB)
	return _fertig(st)


static func kran_ausleger() -> ArrayMesh:
	var st := _neu()
	var h := KRAN_HOEHE + 1.1
	kiste(st, Vector3(1.2, 1.4, 1.4), Vector3(0.9, h + 0.7, 0.3), Color(0.92, 0.92, 0.90))  # Fuehrerhaus
	kiste(st, Vector3(1.1, 0.7, 0.03), Vector3(0.9, h + 0.95, -0.4), Color(0.25, 0.32, 0.38))
	# Ausleger nach -Z (22 m): zwei Untergurte, ein Obergurt, Diagonalen
	var lang := 22.0
	for x in [-0.45, 0.45]:
		stab(st, Vector3(x, h, 0), Vector3(x, h, -lang), 0.08, KRAN_GELB)
	stab(st, Vector3(0, h + 0.9, 0), Vector3(0, h + 0.9, -lang), 0.08, KRAN_GELB)
	var z := 0.0
	while z < lang:
		for x in [-0.45, 0.45]:
			stab(st, Vector3(x, h, -z), Vector3(0, h + 0.9, -z - 1.0), 0.04, KRAN_GELB)
			stab(st, Vector3(0, h + 0.9, -z - 1.0), Vector3(x, h, -z - 2.0), 0.04, KRAN_GELB)
		z += 2.0
	# Gegenausleger nach +Z (7 m) mit Ballast
	for x in [-0.5, 0.5]:
		stab(st, Vector3(x, h, 0), Vector3(x, h, 7.0), 0.1, KRAN_GELB)
	kiste(st, Vector3(1.8, 1.6, 1.4), Vector3(0, h - 0.4, 6.2), Color(0.55, 0.55, 0.53))
	# Turmspitze und Abspannung
	stab(st, Vector3(0, h, 0), Vector3(0, h + 4.5, 0), 0.14, KRAN_GELB)
	stab(st, Vector3(0, h + 4.5, 0), Vector3(0, h + 0.9, -lang * 0.7), 0.03, Color(0.2, 0.2, 0.2))
	stab(st, Vector3(0, h + 4.5, 0), Vector3(0, h, 6.8), 0.03, Color(0.2, 0.2, 0.2))
	# Laufkatze, Seil, Haken mit Palette
	var katze := -14.0
	kiste(st, Vector3(1.0, 0.3, 0.8), Vector3(0, h - 0.15, katze), Color(0.30, 0.30, 0.32))
	stab(st, Vector3(0, h - 0.3, katze), Vector3(0, 7.0, katze), 0.02, Color(0.15, 0.15, 0.15))
	kiste(st, Vector3(0.3, 0.4, 0.2), Vector3(0, 6.8, katze), Color(0.85, 0.15, 0.10))
	for x in [-0.5, 0.5]:
		stab(st, Vector3(0, 6.6, katze), Vector3(x, 5.2, katze), 0.015, Color(0.15, 0.15, 0.15))
	kiste(st, Vector3(1.2, 0.14, 1.0), Vector3(0, 5.1, katze), HOLZ)
	kiste(st, Vector3(1.1, 0.7, 0.9), Vector3(0, 4.68, katze), Color(0.88, 0.87, 0.83))
	return _fertig(st)


## Leitungsbau am Strassenrand (AP112), entlang X, -Z zur Fahrbahn: Graben (dunkel), Aushub, Leitbaken zur Fahrbahn,
## Absperrschranken mit Warnleuchten an den Enden, Rohre, Minibagger.
static func leitungsbau() -> ArrayMesh:
	var st := _neu()
	var erde := Color(0.36, 0.27, 0.18)
	kiste(st, Vector3(9.0, 0.03, 0.9), Vector3(0, 0.015, 0), Color(0.12, 0.09, 0.07))
	for k in 4:
		kegel(st, 1.1, 0.3, 0.75, Transform3D(Basis(Vector3.UP, k), Vector3(-3.3 + k * 2.2, 0.37, 1.5)), erde, 9)
	var rot := Color(0.85, 0.12, 0.10)
	for k in 6:  # Leitbaken: Fuss, rot-weisse Tafel
		var x := -4.5 + k * 1.8
		kiste(st, Vector3(0.4, 0.1, 0.4), Vector3(x, 0.05, -1.1), Color(0.12, 0.12, 0.12))
		for s in 4:
			kiste(st, Vector3(0.25, 0.25, 0.03), Vector3(x, 0.25 + s * 0.25, -1.1), rot if s % 2 == 0 else WEISS)
	for x in [-4.8, 4.8]:  # Absperrschranken quer an den Enden
		for z in [-0.6, 0.6]:
			kiste(st, Vector3(0.05, 1.0, 0.05), Vector3(x, 0.5, z), WEISS)
		for s in 5:
			kiste(st, Vector3(0.04, 0.25, 0.3), Vector3(x, 0.9, -0.6 + s * 0.3), rot if s % 2 == 0 else WEISS)
		kiste(st, Vector3(0.14, 0.18, 0.14), Vector3(x, 1.12, 0), Color(1.0, 0.75, 0.2, 0.0))  # Warnleuchte
	for k in 3:  # Rohre
		walze(st, 0.16, 4.0, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-1.0, 0.16 + (k / 2) * 0.28, 2.9 + (k % 2) * 0.33 + (k / 2) * 0.16)), Color(0.90, 0.45, 0.12), 8)
	# Minibagger: Ketten, Oberwagen mit Kabine, Ausleger mit Loeffel ueber dem Graben
	var gelb := Color(0.95, 0.68, 0.08)
	var b := Vector3(5.8, 0, 1.7)
	for z in [-0.55, 0.55]:
		kiste(st, Vector3(1.6, 0.4, 0.3), b + Vector3(0, 0.2, z), Color(0.12, 0.12, 0.12))
	kiste(st, Vector3(1.5, 0.6, 1.3), b + Vector3(0.1, 0.7, 0), gelb)
	kiste(st, Vector3(0.8, 0.9, 0.9), b + Vector3(0.35, 1.45, 0), Color(0.25, 0.30, 0.34))
	stab(st, b + Vector3(-0.6, 0.9, 0), b + Vector3(-1.6, 2.0, -0.6), 0.16, gelb)
	stab(st, b + Vector3(-1.6, 2.0, -0.6), b + Vector3(-2.1, 0.5, -1.4), 0.12, gelb)
	kiste(st, Vector3(0.5, 0.35, 0.45), b + Vector3(-2.15, 0.3, -1.55), Color(0.30, 0.30, 0.32))
	return _fertig(st)


## Verkehrszeichen "Arbeitsstelle" (AP112) am Fahrbahnrand: Pfosten, rot umrandetes Dreieck (beidseitig).
static func baustellenschild() -> ArrayMesh:
	var st := _neu()
	walze(st, 0.04, 2.2, Transform3D(Basis(), Vector3(0, 1.1, 0)), Color(0.62, 0.64, 0.66), 6)
	var oben := Vector3(0, 2.75, 0.06)
	_tuch(st, [Vector3(-0.45, 2.0, 0.06), Vector3(0.45, 2.0, 0.06), oben], Color(0.82, 0.10, 0.10))
	_tuch(st, [Vector3(-0.33, 2.07, 0.05), Vector3(0.33, 2.07, 0.05), Vector3(0, 2.6, 0.05)], WEISS)
	kiste(st, Vector3(0.18, 0.18, 0.02), Vector3(0, 2.25, 0.04), Color(0.08, 0.08, 0.08))
	return _fertig(st)
