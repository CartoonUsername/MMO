class_name WeltPark
extends RefCounted
## Stadtparks und Gruen in den Wohnbloecken (AP180, V98, Vorschlag Claude): Rasen mit Maehstreifen, Kieswege mit
## Steinkante, Teich mit Springbrunnen, Blumenbeete, Hecken, Baeume, Buesche, Baenke und Laternen; dazu Buesche und
## kleine Baeume auf den grauen Hofflaechen der Grossstadt. Lagen und Mengen in weltkarte.parks. Nur Darstellung und
## Kollision, keine Spielregel.

const RASEN_Y := 0.025
const WEG_Y := 0.035
const BEET_Y := 0.045
const RASEN_FARBE := Color(0.30, 0.47, 0.19)
const KIES_FARBE := Color(0.66, 0.59, 0.47)
const ERDE_FARBE := Color(0.24, 0.17, 0.12)
const STEIN_FARBE := Color(0.72, 0.70, 0.66)
const BLUETEN := [[Color(0.86, 0.12, 0.12), Color(0.98, 0.80, 0.16)], [Color(0.55, 0.30, 0.80), Color(0.95, 0.94, 0.90)],
	[Color(0.96, 0.48, 0.66), Color(0.95, 0.94, 0.90)], [Color(0.98, 0.55, 0.10), Color(0.98, 0.84, 0.20)],
	[Color(0.24, 0.36, 0.86), Color(0.95, 0.94, 0.90)]]

var w: WeltBauer
var c: Dictionary
var _rng := RandomNumberGenerator.new()
var _frei_kreise: Array = []  ## [Vector2, Radius] im aktuellen Park: Teich und Beete, dort nichts pflanzen
var _blumen: Array = []
var _blumen_farben: Array = []
var _baum_lagen := [[], [], []]
var _baum_farben := [[], [], []]
var _busch: Array = []
var _busch_farben: Array = []
var _hecke: Array = []
var _hecke_farben: Array = []
var _bank: Array = []
var _laternen: Array = []


func _init(p_w: WeltBauer) -> void:
	w = p_w
	c = w.karte.get("parks", {})


static func rechtecke(karte: Dictionary) -> Array:
	var aus: Array = []
	for p in karte.get("parks", {}).get("liste", []):
		var g := Vector2(p["groesse"][0], p["groesse"][1])
		aus.append(Rect2(Vector2(p["mitte"][0], p["mitte"][1]) - g * 0.5, g))
	return aus


## Vor der Fuellbebauung: die Parkbloecke freihalten. 4 x 4 Kacheln statt eines Kastens, weil die Platzpruefung mit
## Kreisen rechnet und ein grosser Kreis auch die Haeuser jenseits der Strasse verdraengte.
static func vorab(p_w: WeltBauer) -> void:
	for r: Rect2 in rechtecke(p_w.karte):
		var teil := r.size / 4.0
		for i in 4:
			for k in 4:
				var m := r.position + teil * Vector2(i + 0.5, k + 0.5)
				p_w.gebaeude_boxen.append([Vector3(m.x, 0, m.y), teil, 0.0])


func baue() -> void:
	if c.is_empty():
		return
	_rng.seed = 20270102
	var rs := rechtecke(w.karte)
	for r: Rect2 in rs:
		_park(r)
	_hofgruen()
	_saum()
	_setzen()
	w.statistik["parks"] = {"parks": rs.size(), "blumen": _blumen.size(), "baenke": _bank.size(),
		"baeume": _baum_lagen[0].size() + _baum_lagen[1].size() + _baum_lagen[2].size(), "buesche": _busch.size()}


func _boden(farbe: Color) -> ShaderMaterial:
	var m := w._shader_mat(WeltBauer.BODEN_SHADER, farbe)
	m.set_shader_parameter("trocken", 0.0)
	return m


func _flaeche(st: SurfaceTool, r: Rect2, y: float) -> void:
	var a := r.position
	var b := r.end
	w._viereck(st, Vector3(a.x, y, a.y), Vector3(b.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, b.y), Vector3.UP)


## Ringflaeche zwischen zwei Radien (innen 0 = Scheibe).
func _ring(st: SurfaceTool, mitte: Vector2, innen: float, aussen: float, y: float, ecken: int = 40) -> void:
	for i in ecken:
		var a := Vector2.from_angle(TAU * i / ecken)
		var b := Vector2.from_angle(TAU * (i + 1) / ecken)
		var p := [mitte + a * innen, mitte + a * aussen, mitte + b * aussen, mitte + b * innen]
		w._viereck(st, Vector3(p[0].x, y, p[0].y), Vector3(p[1].x, y, p[1].y), Vector3(p[2].x, y, p[2].y),
			Vector3(p[3].x, y, p[3].y), Vector3.UP)


func _netz(st: SurfaceTool, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(mi)


func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _park(r: Rect2) -> void:
	var m := r.get_center()
	var weg := float(c["weg_m"])
	var teich := float(c["teich_radius_m"])
	var ring_innen := teich + 2.5
	var ring_aussen := ring_innen + weg
	_frei_kreise = [[m, ring_aussen + 1.0]]

	var rasen := _boden(RASEN_FARBE)
	rasen.set_shader_parameter("trocken", 1.0)
	rasen.set_shader_parameter("maehen", 1.0)
	rasen.set_shader_parameter("blumen", 0.35)
	w._boden_textur(rasen, "wiese")
	w._boden_moos(rasen)
	var st := _st()
	_flaeche(st, r, RASEN_Y)
	_netz(st, rasen)

	var kies := _boden(KIES_FARBE)
	kies.set_shader_parameter("kies", 1.0)
	var kante := _boden(STEIN_FARBE)
	var wege := _st()
	var steine := _st()
	var halb := weg * 0.5
	# vier Zugaenge von den Seitenmitten zum Ring, mit Steinkanten
	for arm: Rect2 in [Rect2(m.x - halb, r.position.y, weg, m.y - ring_innen - r.position.y),
			Rect2(m.x - halb, m.y + ring_innen, weg, r.end.y - m.y - ring_innen),
			Rect2(r.position.x, m.y - halb, m.x - ring_innen - r.position.x, weg),
			Rect2(m.x + ring_innen, m.y - halb, r.end.x - m.x - ring_innen, weg)]:
		_flaeche(wege, arm, WEG_Y)
		if arm.size.y > arm.size.x:
			_flaeche(steine, Rect2(arm.position.x - 0.18, arm.position.y, 0.18, arm.size.y), WEG_Y + 0.008)
			_flaeche(steine, Rect2(arm.end.x, arm.position.y, 0.18, arm.size.y), WEG_Y + 0.008)
		else:
			_flaeche(steine, Rect2(arm.position.x, arm.position.y - 0.18, arm.size.x, 0.18), WEG_Y + 0.008)
			_flaeche(steine, Rect2(arm.position.x, arm.end.y, arm.size.x, 0.18), WEG_Y + 0.008)
	_ring(wege, m, ring_innen, ring_aussen, WEG_Y + 0.002)
	_ring(steine, m, ring_aussen, ring_aussen + 0.18, WEG_Y + 0.008)
	# Rundweg nahe am Rand
	var i1 := r.grow(-9.0)
	for bahn: Rect2 in [Rect2(i1.position.x, i1.position.y, i1.size.x, weg), Rect2(i1.position.x, i1.end.y - weg, i1.size.x, weg),
			Rect2(i1.position.x, i1.position.y + weg, weg, i1.size.y - weg * 2.0),
			Rect2(i1.end.x - weg, i1.position.y + weg, weg, i1.size.y - weg * 2.0)]:
		_flaeche(wege, bahn, WEG_Y + 0.004)
	_netz(wege, kies)
	_netz(steine, kante)

	_teich(m, teich)
	# vier runde Beete zwischen Teich und Ecken, vier Beete neben den Zugaengen
	var schraeg := minf(r.size.x, r.size.y) * 0.24
	var k := 0
	var erde := _st()
	for ecke: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_beet(erde, m + ecke * schraeg * 0.75, 3.8, BLUETEN[k % BLUETEN.size()])
		k += 1
	for seite: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
		var laenge := (r.size.y if seite.x == 0.0 else r.size.x) * 0.5
		var q := seite.orthogonal()
		for s: float in [-1.0, 1.0]:
			_beet(erde, m + seite * (laenge - 5.0) + q * s * (halb + 3.2), 2.2, BLUETEN[(k + int(s)) % BLUETEN.size()])
		k += 1
	_netz(erde, _boden(ERDE_FARBE))
	_raender(r, m, weg)
	_baenke_und_laternen(r, m, ring_aussen, weg)
	_pflanzen(r, m, weg)


func _teich(m: Vector2, radius: float) -> void:
	var wasser := ShaderMaterial.new()
	wasser.shader = WeltBauer.WASSER_SHADER
	var st := _st()
	_ring(st, m, 0.0, radius, 0.16)
	_netz(st, wasser)
	# Steinrand: Deckflaeche und Aussenwand
	var rand := _st()
	_ring(rand, m, radius, radius + 0.55, 0.36)
	var ecken := 40
	for i in ecken:
		var a := Vector2.from_angle(TAU * i / ecken)
		var b := Vector2.from_angle(TAU * (i + 1) / ecken)
		for wand in [[radius + 0.55, 1.0], [radius, -1.0]]:
			var p := m + a * float(wand[0])
			var q := m + b * float(wand[0])
			var n := Vector3(a.x + b.x, 0, a.y + b.y).normalized() * float(wand[1])
			w._viereck(rand, Vector3(p.x, 0, p.y), Vector3(q.x, 0, q.y), Vector3(q.x, 0.36, q.y), Vector3(p.x, 0.36, p.y), n)
	_netz(rand, _boden(STEIN_FARBE))
	w._box_kollision(Vector3(m.x, 0.5, m.y), Vector3(radius * 1.6, 1.0, radius * 1.6), 0.0)
	var mat := WeltRequisiten.material(0.8)
	var saeule := _st()
	WeltRequisiten.walze(saeule, 0.45, 1.5, Transform3D(Basis(), Vector3(m.x, 0.75, m.y)), STEIN_FARBE, 12)
	WeltRequisiten.walze(saeule, 1.5, 0.22, Transform3D(Basis(), Vector3(m.x, 1.5, m.y)), STEIN_FARBE, 20)
	var mi := MeshInstance3D.new()
	mi.mesh = saeule.commit()
	mi.material_override = mat
	w.add_child(mi)
	var spritzer := CPUParticles3D.new()  # Fontaene; im Winter abgestellt wie die anderen Brunnen (Gruppe "brunnen")
	spritzer.position = Vector3(m.x, 1.7, m.y)
	spritzer.amount = 120
	spritzer.lifetime = 1.3
	spritzer.direction = Vector3.UP
	spritzer.spread = 14.0
	spritzer.initial_velocity_min = 4.0
	spritzer.initial_velocity_max = 5.2
	spritzer.gravity = Vector3(0, -9.8, 0)
	var tropfen := SphereMesh.new()
	tropfen.radius = 0.035
	tropfen.height = 0.12
	tropfen.radial_segments = 4
	tropfen.rings = 2
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.82, 0.90, 0.96, 0.8)
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.roughness = 0.1
	tropfen.material = tm
	spritzer.mesh = tropfen
	spritzer.visibility_range_end = 160.0
	spritzer.add_to_group("brunnen")  # text-ok: Gruppenname
	w.add_child(spritzer)


func _beet(erde: SurfaceTool, mitte: Vector2, radius: float, toene: Array) -> void:
	_frei_kreise.append([mitte, radius + 0.8])
	_ring(erde, mitte, 0.0, radius, BEET_Y, 20)
	var zahl := int(radius * radius * float(c["blumen_je_m2"]) * PI)
	for i in zahl:
		var p := mitte + Vector2.from_angle(_rng.randf() * TAU) * sqrt(_rng.randf()) * (radius - 0.15)
		var g := _rng.randf_range(0.8, 1.25)
		_blumen.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * g), Vector3(p.x, BEET_Y, p.y)))
		# innen die eine, aussen die andere Farbe
		_blumen_farben.append(toene[0] if p.distance_to(mitte) < radius * 0.62 else toene[1])


## Hecke rundum mit Luecken an den vier Zugaengen.
func _raender(r: Rect2, m: Vector2, weg: float) -> void:
	var hoch := float(c["hecke_hoehe_m"])
	var ecken := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = ecken[i]
		var b: Vector2 = ecken[(i + 1) % 4]
		var richtung := (b - a).normalized()
		var laenge := a.distance_to(b)
		var luecke := weg * 0.5 + 0.8
		for bereich in [[0.0, laenge * 0.5 - luecke], [laenge * 0.5 + luecke, laenge]]:
			var l: float = float(bereich[1]) - float(bereich[0])
			var n := maxi(1, int(ceil(l / 3.0)))
			for k in n:
				var q := a + richtung * (float(bereich[0]) + l * (k + 0.5) / n)
				var basis := Basis(Vector3.UP, atan2(-richtung.y, richtung.x))
				_hecke.append(Transform3D(basis.scaled_local(Vector3(l / n + 0.1, hoch, 0.8)), Vector3(q.x, hoch * 0.5, q.y)))
				_hecke_farben.append(_immergruen())
			var mitte := a + richtung * (float(bereich[0]) + l * 0.5)
			w._box_kollision(Vector3(mitte.x, hoch * 0.5, mitte.y), Vector3(l, hoch, 0.8), atan2(-richtung.y, richtung.x))


## Immergruene Hecke: Blauanteil ueber 0,58 vom Gruen gilt im Requisiten-Shader als Nadelgruen, der Herbst laesst es in Ruhe.
func _immergruen() -> Color:
	var g := _rng.randf_range(0.26, 0.33)
	return Color(g * 0.55, g, g * 0.60)


func _baenke_und_laternen(r: Rect2, m: Vector2, ring_aussen: float, weg: float) -> void:
	for i in 8:
		var a := Vector2.from_angle(TAU * i / 8.0 + TAU / 16.0)
		var p := m + a * (ring_aussen + 0.7)
		_bank.append(Transform3D(Basis.looking_at(Vector3(-a.x, 0, -a.y), Vector3.UP), Vector3(p.x, RASEN_Y, p.y)))
		_frei_kreise.append([p, 1.6])
	var i1 := r.grow(-9.0)
	for seite: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
		var halb := (i1.size.y if seite.x == 0.0 else i1.size.x) * 0.5
		var q := seite.orthogonal()
		for s: float in [-1.0, 1.0]:
			var p := m + seite * (halb - weg - 0.8) + q * s * 14.0
			_bank.append(Transform3D(Basis.looking_at(Vector3(seite.x, 0, seite.y), Vector3.UP), Vector3(p.x, RASEN_Y, p.y)))
			_frei_kreise.append([p, 1.6])
		var lp := m + seite * (ring_aussen + 7.0) + q * (weg * 0.5 + 0.7)
		_laternen.append(Transform3D(Basis.looking_at(Vector3(-q.x, 0, -q.y), Vector3.UP), Vector3(lp.x, RASEN_Y, lp.y)))
	for ecke: Vector2 in [i1.position, Vector2(i1.end.x, i1.position.y), i1.end, Vector2(i1.position.x, i1.end.y)]:
		var nach := (m - ecke).normalized()
		var p := ecke + nach * (weg * 1.6)
		_laternen.append(Transform3D(Basis.looking_at(Vector3(-nach.x, 0, -nach.y), Vector3.UP), Vector3(p.x, RASEN_Y, p.y)))


## Liegt p auf einem Weg (mit Abstand rand)?
func _auf_weg(p: Vector2, r: Rect2, m: Vector2, weg: float, rand: float) -> bool:
	var halb := weg * 0.5 + rand
	if absf(p.x - m.x) < halb or absf(p.y - m.y) < halb:
		return true
	var aussen := r.grow(-9.0 + rand)
	var innen := r.grow(-9.0 - weg - rand)
	return aussen.has_point(p) and not innen.has_point(p)


func _belegt(p: Vector2, rand: float) -> bool:
	for k in _frei_kreise:
		if p.distance_to(k[0]) < float(k[1]) + rand:
			return true
	return false


func _pflanzen(r: Rect2, m: Vector2, weg: float) -> void:
	var gesetzt: Array = []
	var versuche := 0
	var ziel := int(c["baeume"])
	while gesetzt.size() < ziel and versuche < ziel * 30:
		versuche += 1
		var p := Vector2(_rng.randf_range(r.position.x + 3.0, r.end.x - 3.0), _rng.randf_range(r.position.y + 3.0, r.end.y - 3.0))
		if _auf_weg(p, r, m, weg, 1.8) or _belegt(p, 2.5):
			continue
		if gesetzt.any(func(q: Vector2): return q.distance_to(p) < 7.5):
			continue
		gesetzt.append(p)
		_baum(p, _rng.randf_range(6.5, 11.0))
	# Buesche: innen an der Hecke entlang und in kleinen Gruppen
	var n := 0
	versuche = 0
	var soll := int(c["buesche"])
	while n < soll and versuche < soll * 30:
		versuche += 1
		var p: Vector2
		if n < soll * 2 / 3:
			var innen := r.grow(-_rng.randf_range(1.2, 2.6))
			var t := _rng.randf() * 4.0
			var u := t - floorf(t)
			p = [Vector2(innen.position.x + innen.size.x * u, innen.position.y), Vector2(innen.end.x, innen.position.y + innen.size.y * u),
				Vector2(innen.position.x + innen.size.x * u, innen.end.y), Vector2(innen.position.x, innen.position.y + innen.size.y * u)][int(t)]
		else:
			p = Vector2(_rng.randf_range(r.position.x + 3.0, r.end.x - 3.0), _rng.randf_range(r.position.y + 3.0, r.end.y - 3.0))
		if _auf_weg(p, r, m, weg, 0.7) or _belegt(p, 0.8):
			continue
		n += 1
		_strauch(p, _rng.randf_range(0.8, 1.6))


func _baum(p: Vector2, h: float) -> void:
	var z := _rng.randf()
	var art := 2 if z < 0.2 else (1 if z > 0.68 else 0)
	var masse := Vector3(h * 0.95, h, h * 0.95) if art != 2 else Vector3(h * 0.8, h * 1.1, h * 0.8)
	_baum_lagen[art].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(masse), Vector3(p.x, 0.0, p.y)))
	_baum_farben[art].append(Color.from_hsv(_rng.randf_range(0.20, 0.29), _rng.randf_range(0.12, 0.20), _rng.randf_range(0.82, 0.96)))
	var f := CollisionShape3D.new()
	var zyl := CylinderShape3D.new()
	zyl.radius = 0.3
	zyl.height = 3.0
	f.shape = zyl
	f.position = Vector3(p.x, 1.5, p.y)
	w._kollision.add_child(f)


func _strauch(p: Vector2, g: float) -> void:
	_busch.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(g, g * _rng.randf_range(0.8, 1.15), g)), Vector3(p.x, 0.0, p.y)))
	_busch_farben.append(Color.from_hsv(_rng.randf_range(0.20, 0.33), _rng.randf_range(0.10, 0.28), _rng.randf_range(0.85, 1.0)))


## Buesche und junge Baeume auf den Hofflaechen zwischen den Haeusern (weltkarte.parks.hofgruen).
func _hofgruen() -> void:
	for h in c.get("hofgruen", []):
		var poly := PackedVector2Array()
		var mn := Vector2(INF, INF)
		var mx := -mn
		for f in w.karte["flaechen"]:
			if f["id"] == h["region"]:
				for q in f["polygon"]:
					var v := Vector2(q[0], q[1])
					poly.append(v)
					mn = mn.min(v)
					mx = mx.max(v)
		if poly.is_empty():
			continue
		for art in ["baeume", "gruppen"]:
			var n := 0
			var versuche := 0
			var soll := int(h[art])
			while n < soll and versuche < soll * 25:
				versuche += 1
				var p := Vector2(_rng.randf_range(mn.x, mx.x), _rng.randf_range(mn.y, mx.y))
				if not Geometry2D.is_point_in_polygon(p, poly) or w._im_wasser(p, 2.0) or w._neben_strasse(p, WeltBauer.GEHWEG_BREITE + 1.2):
					continue
				if not w._frei(p, 1.5) or w.parkbuchten.any(func(b): return (b[0] as Vector2).distance_to(p) < 3.5):
					continue
				n += 1
				if art == "baeume":
					_baum(p, _rng.randf_range(4.5, 7.0))
				else:
					for i in _rng.randi_range(2, 4):
						var q := p + Vector2(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-1.2, 1.2))
						if w._frei(q, 0.8):
							_strauch(q, _rng.randf_range(0.6, 1.2))


## Pflanzsaum am Hofrand hinter dem Gehweg der Grossstadtstrassen: kurze Hecken und Straeucher, damit man das Gruen
## von der Strasse aus sieht (weltkarte.parks.saum; nur in den Regionen aus hofgruen).
func _saum() -> void:
	var s: Dictionary = c.get("saum", {})
	if s.is_empty():
		return
	var regionen: Array = c.get("hofgruen", []).map(func(h): return h["region"])
	for strasse in w.karte["strassen"]:
		if strasse.get("netz", false) or strasse.get("platz", false) or strasse.get("bruecke", false) or strasse.get("belag", "") == "feldweg":
			continue
		var halb := float(strasse["breite"]) * 0.5 + WeltBauer.GEHWEG_BREITE + 1.3
		for schritt in w._schritte(strasse["linie"], float(s["abstand_m"])):
			var r: Vector2 = schritt[1]
			for seite: float in [-1.0, 1.0]:
				var p: Vector2 = schritt[0] + r.orthogonal() * seite * halb
				var block := Vector2((p / 36.0).floor())  # je 36-m-Abschnitt einheitlich: durchgehende Hecken statt Wuerfel
				if WeltBauer._hash(block, 211.0) > float(s["anteil"]) or not w.region_bei(p) in regionen:
					continue
				if w._im_wasser(p, 2.0) or w._neben_strasse(p, WeltBauer.GEHWEG_BREITE + 0.6) or not w._frei(p, 1.0):
					continue
				if w.parkbuchten.any(func(b): return (b[0] as Vector2).distance_to(p) < 4.0):
					continue
				if WeltBauer._hash(block, 212.0) < float(s["heckenanteil"]):
					var ende := r * (float(s["abstand_m"]) - 0.3) * 0.5
					# auch die Heckenenden pruefen, sonst ragt sie an Kreuzungen in die Querstrasse
					if [p - ende, p + ende].any(func(e): return w._neben_strasse(e, WeltBauer.GEHWEG_BREITE + 0.2) or not w._frei(e, 0.5)):
						continue
					var basis := Basis(Vector3.UP, atan2(-r.y, r.x))
					_hecke.append(Transform3D(basis.scaled_local(Vector3(float(s["abstand_m"]) - 0.3, 0.8, 0.7)), Vector3(p.x, 0.4, p.y)))
					_hecke_farben.append(_immergruen())
				else:
					for i in 2:
						_strauch(p + r * (i * 1.3 - 0.6), _rng.randf_range(0.7, 1.15))


## Blume: Stiel mit zwei Blaettern und Blueten als zwei kleine Kelche; Gruen und Bluete getrennt, damit die Instanzfarbe
## nur die Bluete faerbt.
static func blume_gruen() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gruen := Color(0.24, 0.42, 0.16)
	for i in 5:
		var a := Vector2.from_angle(TAU * i / 5.0)
		var q := Vector3(-a.y, 0, a.x) * 0.045
		var spitze := Vector3(a.x * 0.13, 0.13 + 0.03 * (i % 2), a.y * 0.13)
		for v in [q, -q, spitze]:
			st.set_normal(Vector3(a.x * 0.4, 0.9, a.y * 0.4).normalized())
			st.set_color(gruen)
			st.add_vertex(v)
		for v in [-q, q, spitze]:
			st.set_normal(Vector3(a.x * 0.4, 0.9, a.y * 0.4).normalized())
			st.set_color(gruen)
			st.add_vertex(v)
	return st.commit()


static func blume_kopf() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in [[Vector3(0.0, 0.27, 0.0), 0.075], [Vector3(0.09, 0.19, 0.05), 0.055], [Vector3(-0.06, 0.21, -0.08), 0.06]]:
		var m: Vector3 = k[0]
		var r: float = k[1]
		for i in 6:
			var a := Vector2.from_angle(TAU * i / 6.0)
			var b := Vector2.from_angle(TAU * (i + 1) / 6.0)
			var pa := m + Vector3(a.x * r, 0.02, a.y * r)
			var pb := m + Vector3(b.x * r, 0.02, b.y * r)
			for v in [m, pa, pb]:
				st.set_normal(Vector3.UP)
				st.set_color(Color.WHITE)
				st.add_vertex(v)
	return st.commit()


func _setzen() -> void:
	var mat := WeltRequisiten.material(0.9)
	if not _blumen.is_empty():
		var weiss: Array = []
		weiss.resize(_blumen.size())
		weiss.fill(Color.WHITE)
		var doppel := WeltRequisiten.material(0.8)
		w._kacheln("Park_Blumen_Gruen", blume_gruen(), _blumen, weiss, mat, 55.0, 40.0)  # text-ok: Knotenname
		w._kacheln("Park_Blumen", blume_kopf(), _blumen, _blumen_farben, doppel, 75.0, 40.0)  # text-ok: Knotenname
	for art in 3:
		w._kacheln_m("Park_Baum_%d" % art, WeltBauer.MESHY_LAUBBAUM[art], WeltRequisiten.laubbaum(art), _baum_lagen[art],  # text-ok: Knotenname
			_baum_farben[art], mat, 460.0, float(c["baum_nah_m"]), "hoehe", 0.0, false, WeltBauer.LAUB_TON)
	for i in _busch.size():
		w.nahlaub.busch(_busch[i], _busch_farben[i])
	var teile := w._reihum(_busch, _busch_farben, 2)
	for j in 2:
		w._kacheln_m("Park_Busch_%d" % j, ["busch_rund", "busch_bluete"][j], WeltRequisiten.busch_klein(), teile[j][0], teile[j][1],  # text-ok: Knotenname
			mat, 200.0, 22.0)
	var heckenstoff := WeltRequisiten.material(0.95)
	heckenstoff.set_shader_parameter("koernung", 1.0)  # Blattkoernung statt glatter Kiste
	w._kacheln("Park_Hecke", WeltRequisiten.einheitswuerfel(), _hecke, _hecke_farben, heckenstoff, 400.0)  # text-ok: Knotenname
	var bank_farben: Array = []
	bank_farben.resize(_bank.size())
	bank_farben.fill(Color.WHITE)
	w._kacheln_m("Park_Bank", "bank", WeltRequisiten.bank(), _bank, bank_farben, mat, 220.0, 0.0, "breite")  # text-ok: Knotenname
	var weiss_l: Array = []
	weiss_l.resize(_laternen.size())
	weiss_l.fill(Color.WHITE)
	w._kacheln("Park_Laternen", WeltRequisiten.laterne(), _laternen, weiss_l, WeltRequisiten.metallstoff(), 260.0)  # text-ok: Knotenname
	w.laternen_lagen.append_array(_laternen)  # Lichtflecken am Abend
