class_name WeltMarktware
extends RefCounted
## AP162 (Vorschlag Claude): Waren auf den Marktstaenden in ihren echten Formen statt als farbige Kloetze: Lattenkisten mit
## Obst, Gemuese, Kaese, Brot und Fisch auf Eis, Blumen in Eimern, Preisschilder und eine Waage. Alles aus Dreiecken mit
## Vertexfarbe (Requisiten-Shader), keine fremden Modelle. Gruentoene so gewaehlt, dass der Shader sie nicht fuer Laub
## haelt (kein Wiegen im Wind, kein Herbstlaub): Blau mindestens 0,8 mal Gruen oder Rot nahe Gruen.
## `ware(v)` ist die Nahform, `ware_fern(v)` die Form ab platzleben.markt.ware_nah_m.

const KISTE := Color(0.70, 0.55, 0.36)
const ZINK := Color(0.62, 0.65, 0.68)
const PAPIER := Color(0.95, 0.94, 0.90)
const SCHRIFT := Color(0.12, 0.12, 0.14)
const BLATT := Color(0.24, 0.46, 0.38)
const KISTE_B := 0.86
const KISTE_T := 0.44
const PLAETZE_X := [-1.02, -0.11, 0.80]
const TISCH_Y := 0.885  ## Oberkante der Tischplatte


## Lage der Kiste i (0..5): zwei Reihen, die hintere erhoeht, beide zur Kundschaft (-Z) geneigt.
static func platz(i: int) -> Transform3D:
	var reihe := i / 3
	return Transform3D(Basis(Vector3.RIGHT, -0.2), Vector3(PLAETZE_X[i % 3], TISCH_Y + 0.05 + 0.1 * reihe, -0.25 + 0.5 * reihe))


static func ware(v: int) -> ArrayMesh:
	var st := WeltRequisiten._neu()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1620 + v
	for i in 6:
		var p := platz(i)
		if v == 2:
			_eimer(st, rng, p.origin, i)
		else:
			lattenkiste(st, p, KISTE_B, 0.11, KISTE_T)
			match v:
				0: _obst(st, rng, p, i)
				1: _gemuese(st, rng, p, i)
				3: _kaese_brot(st, rng, p, i)
				_: _fisch(st, rng, p, i)
		_preisschild(st, p.origin + Vector3(0.22, 0.02, -0.27))
	_waage(st, Vector3(1.38, TISCH_Y, 0.22))
	return WeltRequisiten._fertig(st)


## Fernform: je Platz eine geschlossene Kiste mit einem Haeufchen in der mittleren Warenfarbe.
static func ware_fern(v: int) -> ArrayMesh:
	var st := WeltRequisiten._neu()
	var farben: Array = WeltRequisiten.MARKT_WAREN[v % WeltRequisiten.MARKT_WAREN.size()]
	for i in 6:
		var p := platz(i)
		WeltRequisiten.balken(st, Vector3(KISTE_B, 0.11, KISTE_T), p, KISTE)
		WeltRequisiten.balken(st, Vector3(KISTE_B - 0.1, 0.09, KISTE_T - 0.1), p * Transform3D(Basis(), Vector3(0, 0.1, 0)), farben[i])
	return WeltRequisiten._fertig(st)


## Lattenkiste: Boden, vier Eckpfosten, je Seite zwei Latten mit Fuge. Mitte der Kiste in halber Hoehe bei `lage`.
static func lattenkiste(st: SurfaceTool, lage: Transform3D, b: float, h: float, t: float) -> void:
	var teile := [[Vector3(b, 0.012, t), Vector3(0, -h * 0.5, 0)]]
	for x in [-b * 0.5 + 0.015, b * 0.5 - 0.015]:
		for z in [-t * 0.5 + 0.015, t * 0.5 - 0.015]:
			teile.append([Vector3(0.028, h, 0.028), Vector3(x, 0, z)])
	for y in [-h * 0.28, h * 0.3]:
		for z in [-t * 0.5, t * 0.5]:
			teile.append([Vector3(b, h * 0.36, 0.012), Vector3(0, y, z)])
		for x in [-b * 0.5, b * 0.5]:
			teile.append([Vector3(0.012, h * 0.36, t), Vector3(x, y, 0)])
	for teil in teile:
		WeltRequisiten.balken(st, teil[0], lage * Transform3D(Basis(), teil[1]), KISTE)


# ------------------------------------------------------------------ Grundformen
## Dreieck mit Eckennormalen; die Reihenfolge wird so gedreht, dass es von aussen (Richtung der Normalen) sichtbar ist.
static func _dreieck(st: SurfaceTool, p: Array, n: Array, f: Array) -> void:
	var kreuz: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if kreuz.length() < 1e-9:
		return
	var aussen := kreuz.normalized()
	if aussen.dot((n[0] as Vector3) + n[1] + n[2]) < 0.0:
		aussen = -aussen
	var reihe := [0, 1, 2]
	if kreuz.dot(aussen) > 0.0:
		reihe = [0, 2, 1]
	for i in reihe:
		var normale: Vector3 = n[i]
		st.set_color(f[i])
		st.set_normal(normale if normale.dot(aussen) > 0.05 else aussen)  # keine Normale, die nach innen zeigt
		st.add_vertex(p[i])


## Rundkoerper entlang der Punkte `achse` mit ovalem Querschnitt je Punkt (`quer`: halbe Breite, halbe Hoehe; 0 = Spitze).
## `ruecken` faerbt die Oberseite.
static func rohr(st: SurfaceTool, achse: Array, quer: Array, farbe: Color, ruecken: Color, seiten: int = 7) -> void:
	var ringe: Array = []
	var n := achse.size()
	for i in n:
		var vor: Vector3 = achse[mini(i + 1, n - 1)]
		var zurueck: Vector3 = achse[maxi(i - 1, 0)]
		var t := (vor - zurueck).normalized()
		var hilf := Vector3.UP if absf(t.y) < 0.95 else Vector3.BACK
		var u := hilf.cross(t).normalized()
		var v := t.cross(u).normalized()
		var r: Vector2 = quer[i]
		var steigung := ((quer[mini(i + 1, n - 1)] as Vector2).x - (quer[maxi(i - 1, 0)] as Vector2).x) / maxf(vor.distance_to(zurueck), 0.001)
		var phi := atan(-steigung)
		if r.x < 0.0005:  # Spitze: Normale entlang der Achse
			phi = -PI * 0.5 if i == 0 else PI * 0.5
		var ring: Array = []
		for s in seiten:
			var a := TAU * s / seiten
			var aussen := (u * cos(a) / maxf(r.x, 0.0005) + v * sin(a) / maxf(r.y, 0.0005)).normalized()
			ring.append([achse[i] + u * cos(a) * r.x + v * sin(a) * r.y, (aussen * cos(phi) + t * sin(phi)).normalized(),
				farbe.lerp(ruecken, clampf(sin(a), 0.0, 1.0))])
		ringe.append(ring)
	for i in n - 1:
		for s in seiten:
			var a: Array = ringe[i][s]
			var b: Array = ringe[i][(s + 1) % seiten]
			var c: Array = ringe[i + 1][(s + 1) % seiten]
			var d: Array = ringe[i + 1][s]
			for ecken in [[a, b, c], [a, c, d]]:
				_dreieck(st, [ecken[0][0], ecken[1][0], ecken[2][0]], [ecken[0][1], ecken[1][1], ecken[2][1]], [ecken[0][2], ecken[1][2], ecken[2][2]])


## Ellipsoid mit Halbmessern `r`; `unten` ist die niedrigste Breite in Grad (0 = nur die sichtbare obere Haelfte).
static func knolle(st: SurfaceTool, mitte: Vector3, r: Vector3, farbe: Color, oben: Color, unten: float = -45.0, seiten: int = 7,
		lagen: int = 2) -> void:
	var achse: Array = []
	var quer: Array = []
	for i in lagen + 1:
		var w := deg_to_rad(lerpf(unten, 90.0, float(i) / lagen))
		achse.append(mitte + Vector3(0, r.y * sin(w), 0))
		quer.append(Vector2(r.x, r.z) * maxf(cos(w), 0.0))
	rohr(st, achse, quer, farbe, oben, seiten)


static func _ton(rng: RandomNumberGenerator, f: Color, weite: float = 0.08) -> Color:
	var w := rng.randf_range(-weite, weite)
	return f.lightened(w) if w > 0.0 else f.darkened(-w)


## Zwei Lagen Fruechte mit Halbmessern `r` in der Kiste; die untere Lage nur als Halbkugeln.
static func _haufen(st: SurfaceTool, rng: RandomNumberGenerator, p: Transform3D, r: Vector3, farbe: Color, backe: Color, stiel: bool = false) -> void:
	var nx := int((KISTE_B - 0.06) / (r.x * 2.0))
	var nz := int((KISTE_T - 0.04) / (r.z * 2.0))
	for lage in 2:
		var zx := nx - lage
		var zz := nz - lage
		for ix in zx:
			for iz in zz:
				if lage == 0 and ix > 0 and ix < zx - 1 and iz > 0 and iz < zz - 1:
					continue  # unten in der Mitte sieht man nichts
				var o := Vector3((ix - (zx - 1) * 0.5) * r.x * 2.02 + rng.randf_range(-0.006, 0.006),
					-0.02 + lage * r.y * 1.35 + rng.randf_range(-0.004, 0.008), (iz - (zz - 1) * 0.5) * r.z * 2.02 + rng.randf_range(-0.006, 0.006))
				var m: Vector3 = p * o
				var f := _ton(rng, farbe)
				var oben := f.lerp(backe, rng.randf_range(0.0, 0.8))
				knolle(st, m, r * rng.randf_range(0.9, 1.06), f, oben, 0.0 if lage == 0 else -40.0, 8)
				if stiel and lage == 1:
					WeltRequisiten.stab(st, m + Vector3(0, r.y * 0.85, 0), m + Vector3(0.008, r.y * 1.25, 0.004), 0.006, Color(0.30, 0.24, 0.18))


# ------------------------------------------------------------------ Obst
static func _obst(st: SurfaceTool, rng: RandomNumberGenerator, p: Transform3D, i: int) -> void:
	match i:
		0: _haufen(st, rng, p, Vector3(0.055, 0.052, 0.055), Color(0.82, 0.12, 0.08), Color(0.90, 0.62, 0.15), true)
		1: _haufen(st, rng, p, Vector3(0.055, 0.052, 0.055), Color(0.95, 0.52, 0.06), Color(0.98, 0.66, 0.10))
		2: _haufen(st, rng, p, Vector3(0.05, 0.062, 0.05), Color(0.82, 0.80, 0.22), Color(0.90, 0.60, 0.18), true)  # Birnen
		3: _haufen(st, rng, p, Vector3(0.04, 0.045, 0.04), Color(0.28, 0.12, 0.38), Color(0.40, 0.24, 0.52))  # Pflaumen
		4:  # Bananen in Buescheln: je Bueschel vier gebogene Fruechte an einem Strunk
			for k in 8:
				var fuss := Vector3(-0.3 + (k % 4) * 0.2 + rng.randf_range(-0.015, 0.015), -0.015 + (k % 3) * 0.012, -0.16 + (k / 4) * 0.19)
				for j in 4:
					var seit := (j - 1.5) * 0.032
					var f := _ton(rng, Color(0.96, 0.80, 0.14), 0.05)
					rohr(st, [p * (fuss + Vector3(seit * 0.15, 0.03, 0)), p * (fuss + Vector3(seit * 0.8, 0.02, 0.035)), p * (fuss + Vector3(seit * 1.3, 0.025, 0.09)),
						p * (fuss + Vector3(seit * 1.2, 0.055, 0.135))], [Vector2(0.006, 0.006), Vector2(0.018, 0.018), Vector2(0.018, 0.018), Vector2(0.005, 0.005)], f, f, 5)
				WeltRequisiten.kiste(st, Vector3(0.028, 0.022, 0.024), p * (fuss + Vector3(0, 0.032, -0.006)), Color(0.42, 0.40, 0.16))
		_: _haufen(st, rng, p, Vector3(0.055, 0.052, 0.055), Color(0.68, 0.74, 0.26), Color(0.86, 0.50, 0.20), true)


# ------------------------------------------------------------------ Gemuese
static func _gemuese(st: SurfaceTool, rng: RandomNumberGenerator, p: Transform3D, i: int) -> void:
	match i:
		0:  # Kohlkoepfe
			for ix in 4:
				for iz in 2:
					var o := Vector3(-0.3 + ix * 0.2, 0.035, -0.1 + iz * 0.2)
					var kohl := p * o
					var groesse := rng.randf_range(0.085, 0.098)
					knolle(st, kohl, Vector3.ONE * groesse, _ton(rng, Color(0.56, 0.70, 0.58)), Color(0.80, 0.86, 0.68), -30.0, 10, 3)
					for j in 3:  # lose Huellblaetter
						var w := TAU * j / 3.0 + rng.randf()
						var fuss := kohl + Vector3(cos(w), -0.3, sin(w)) * groesse * 0.8
						rohr(st, [fuss, fuss + Vector3(cos(w) * 0.035, 0.05, sin(w) * 0.035), fuss + Vector3(cos(w) * 0.03, 0.095, sin(w) * 0.03)],
							[Vector2(0.02, 0.006), Vector2(0.055, 0.007), Vector2(0.006, 0.003)], BLATT.lightened(0.1), _ton(rng, Color(0.42, 0.62, 0.50)), 6)
		1:  # Moehren mit Gruen
			for k in 16:
				var x := -0.35 + (k % 8) * 0.1 + rng.randf_range(-0.012, 0.012)
				var y := -0.01 + (k / 8) * 0.04
				var a: Vector3 = p * Vector3(x, y, -0.16)
				var b: Vector3 = p * Vector3(x + rng.randf_range(-0.03, 0.03), y + 0.012, 0.09)
				rohr(st, [a, a.lerp(b, 0.5), b], [Vector2(0.004, 0.004), Vector2(0.019, 0.019), Vector2(0.027, 0.027)],
					_ton(rng, Color(0.95, 0.46, 0.06)), Color(0.98, 0.55, 0.10), 6)
				for j in 3:
					WeltRequisiten.stab(st, b, b + p.basis * Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.02, 0.06), 0.09), 0.01, BLATT)
		2: _haufen(st, rng, p, Vector3(0.05, 0.044, 0.05), Color(0.84, 0.10, 0.07), Color(0.92, 0.30, 0.10))  # Tomaten
		3:  # Auberginen
			for k in 14:
				var x := -0.33 + (k % 7) * 0.11
				var y := 0.0 + (k / 7) * 0.05
				var a: Vector3 = p * Vector3(x, y, -0.13 + rng.randf_range(-0.02, 0.02))
				var b: Vector3 = p * Vector3(x + rng.randf_range(-0.02, 0.02), y + 0.01, 0.12)
				rohr(st, [a, a.lerp(b, 0.15), a.lerp(b, 0.45), a.lerp(b, 0.8), b], [Vector2.ZERO, Vector2(0.044, 0.044), Vector2(0.046, 0.046),
					Vector2(0.026, 0.026), Vector2(0.014, 0.014)], _ton(rng, Color(0.24, 0.07, 0.28)), Color(0.34, 0.12, 0.40))
				rohr(st, [a.lerp(b, 0.92), b, b + p.basis * Vector3(0, 0.005, 0.03)], [Vector2(0.024, 0.024), Vector2(0.018, 0.018),
					Vector2(0.004, 0.004)], BLATT, BLATT, 5)
		4: _haufen(st, rng, p, Vector3(0.056, 0.042, 0.046), Color(0.72, 0.64, 0.44), Color(0.80, 0.74, 0.54))  # Kartoffeln
		_:  # Lauch
			for k in 12:
				var x := -0.34 + (k % 6) * 0.13 + (k / 6) * 0.04
				var y := 0.0 + (k / 6) * 0.045
				var a: Vector3 = p * Vector3(x, y, -0.17)
				var b: Vector3 = p * Vector3(x + rng.randf_range(-0.02, 0.02), y, 0.02)
				rohr(st, [a, a.lerp(b, 0.1), b], [Vector2(0.008, 0.008), Vector2(0.027, 0.027), Vector2(0.024, 0.024)], Color(0.92, 0.93, 0.84), Color(0.92, 0.93, 0.84), 6)
				rohr(st, [b, b + p.basis * Vector3(0, 0.015, 0.1), b + p.basis * Vector3(0.02, 0.03, 0.2)],
					[Vector2(0.024, 0.024), Vector2(0.032, 0.014), Vector2(0.006, 0.004)], BLATT, _ton(rng, Color(0.30, 0.54, 0.44)), 6)


# ------------------------------------------------------------------ Blumen
## Zinkeimer mit Strauss: Stiele, Blaetter und viele Bluetenkoepfe.
static func _eimer(st: SurfaceTool, rng: RandomNumberGenerator, o: Vector3, i: int) -> void:
	var farben: Array = WeltRequisiten.MARKT_WAREN[2]
	for k in 3:
		var m := Vector3(o.x - 0.29 + k * 0.29, TISCH_Y + (0.1 if i >= 3 else 0.0), o.z)
		if i >= 3 and k == 0:  # hintere Reihe steht auf einer umgedrehten Kiste
			lattenkiste(st, Transform3D(Basis(), Vector3(o.x, TISCH_Y + 0.05, o.z)), KISTE_B, 0.1, 0.3)
		rohr(st, [m, m + Vector3(0, 0.01, 0), m + Vector3(0, 0.24, 0), m + Vector3(0, 0.25, 0)],
			[Vector2(0.06, 0.06), Vector2(0.085, 0.085), Vector2(0.115, 0.115), Vector2(0.122, 0.122)], ZINK, ZINK, 10)
		var farbe: Color = farben[(i * 3 + k) % farben.size()]
		var lang := rng.randf_range(0.22, 0.34)
		for j in 8:
			var a := j * 2.399963  # Goldener Winkel: Koepfe gleichmaessig verteilt
			var r := 0.038 * sqrt(float(j))
			var kopf := m + Vector3(cos(a) * r, 0.25 + lang - r * r * 3.0 + rng.randf_range(-0.02, 0.02), sin(a) * r)
			rohr(st, [m + Vector3(cos(a) * 0.02, 0.2, sin(a) * 0.02), kopf], [Vector2(0.005, 0.005), Vector2(0.005, 0.005)], BLATT, BLATT, 3)
			knolle(st, kopf, Vector3(0.042, 0.028, 0.042), _ton(rng, farbe), _ton(rng, farbe.lightened(0.25)), -20.0, 6)
			knolle(st, kopf + Vector3(0, 0.022, 0), Vector3(0.014, 0.012, 0.014), Color(0.95, 0.75, 0.10), Color(0.95, 0.75, 0.10), 0.0, 5, 1)
		for j in 4:
			var a := TAU * j / 4.0 + k
			var fuss := m + Vector3(cos(a) * 0.08, 0.24, sin(a) * 0.08)
			rohr(st, [fuss, fuss + Vector3(cos(a) * 0.05, 0.07, sin(a) * 0.05), fuss + Vector3(cos(a) * 0.11, 0.09, sin(a) * 0.11)],
				[Vector2(0.006, 0.003), Vector2(0.035, 0.006), Vector2(0.002, 0.002)], BLATT, _ton(rng, Color(0.28, 0.52, 0.42)), 5)


# ------------------------------------------------------------------ Kaese und Brot
static func _kaese_brot(st: SurfaceTool, rng: RandomNumberGenerator, p: Transform3D, i: int) -> void:
	if i % 2 == 0:  # Kaese: zwei Laibe mit Rinde, davor angeschnittene Keile
		var rinde: Color = [Color(0.88, 0.62, 0.14), Color(0.92, 0.86, 0.62), Color(0.78, 0.22, 0.12)][i / 2]
		var teig := Color(0.98, 0.86, 0.42)
		for x in [-0.22, 0.1]:
			var h := 0.09 if x < 0.0 else 0.13
			rohr(st, [p * Vector3(x, -0.02, 0.02), p * Vector3(x, -0.005, 0.02), p * Vector3(x, h - 0.02, 0.02), p * Vector3(x, h - 0.005, 0.02), p * Vector3(x, h - 0.004, 0.02)],
				[Vector2(0.13, 0.13), Vector2(0.145, 0.145), Vector2(0.145, 0.145), Vector2(0.13, 0.13), Vector2.ZERO], rinde, rinde, 14)
		for k in 3:
			var l := p * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)), Vector3(0.33, -0.02, -0.13 + k * 0.12))
			_keil(st, l, 0.13, 0.085, 0.07, teig, rinde)
	elif i != 5:  # runde Brote mit hellen Einschnitten
		for ix in 4:
			for iz in 2:
				var m: Vector3 = p * Vector3(-0.3 + ix * 0.2, -0.01, -0.1 + iz * 0.2)
				var kruste := _ton(rng, Color(0.80, 0.52, 0.22))
				knolle(st, m, Vector3(0.085, 0.07, 0.085), kruste, kruste.darkened(0.12), 0.0, 9)
				for k in 3:
					WeltRequisiten.stab(st, m + Vector3(-0.035 + k * 0.022, 0.068, -0.035), m + Vector3(0.0 + k * 0.022, 0.068, 0.035), 0.008, Color(0.94, 0.80, 0.52))
	else:  # Stangenbrote
		for k in 8:
			var x := -0.34 + k * 0.097
			var a: Vector3 = p * Vector3(x, 0.01, -0.2)
			var b: Vector3 = p * Vector3(x + rng.randf_range(-0.03, 0.03), 0.04, 0.2)
			var kruste := _ton(rng, Color(0.84, 0.58, 0.26))
			rohr(st, [a, a.lerp(b, 0.07), a.lerp(b, 0.5), a.lerp(b, 0.93), b], [Vector2.ZERO, Vector2(0.03, 0.026), Vector2(0.036, 0.032),
				Vector2(0.03, 0.026), Vector2.ZERO], kruste, kruste.darkened(0.1))
			for j in 3:
				WeltRequisiten.stab(st, a.lerp(b, 0.25 + j * 0.2) + p.basis * Vector3(-0.02, 0.033, 0), a.lerp(b, 0.33 + j * 0.2) + p.basis * Vector3(0.02, 0.033, 0),
					0.008, Color(0.95, 0.82, 0.55))


## Kaesekeil: Spitze nach vorn (-Z), Rinde hinten; `lage` am Boden in der Mitte.
static func _keil(st: SurfaceTool, lage: Transform3D, b: float, h: float, t: float, teig: Color, rinde: Color) -> void:
	var u := [lage * Vector3(0, 0, -t), lage * Vector3(b * 0.5, 0, t * 0.6), lage * Vector3(-b * 0.5, 0, t * 0.6)]
	var o := [u[0] + lage.basis * Vector3(0, h, 0), u[1] + lage.basis * Vector3(0, h, 0), u[2] + lage.basis * Vector3(0, h, 0)]
	var mitte: Vector3 = (u[0] + u[1] + u[2] + o[0] + o[1] + o[2]) / 6.0
	var flaechen := [[[o[0], o[1], o[2]], teig], [[u[0], u[1], o[1]], teig], [[u[0], o[1], o[0]], teig], [[u[2], u[0], o[0]], teig],
		[[u[2], o[0], o[2]], teig], [[u[1], u[2], o[2]], rinde], [[u[1], o[2], o[1]], rinde]]
	for f in flaechen:
		var e: Array = f[0]
		var nrm: Vector3 = (e[1] - e[0]).cross(e[2] - e[0]).normalized()
		if nrm.dot((e[0] + e[1] + e[2]) / 3.0 - mitte) < 0.0:
			nrm = -nrm
		_dreieck(st, e, [nrm, nrm, nrm], [f[1], f[1], f[1]])


# ------------------------------------------------------------------ Fisch
static func _fisch(st: SurfaceTool, rng: RandomNumberGenerator, p: Transform3D, i: int) -> void:
	WeltRequisiten.balken(st, Vector3(KISTE_B - 0.05, 0.05, KISTE_T - 0.05), p * Transform3D(Basis(), Vector3(0, -0.005, 0)), Color(0.86, 0.91, 0.95))
	for k in 26:  # Eisbrocken
		var o := Vector3(rng.randf_range(-0.38, 0.38), 0.022, rng.randf_range(-0.17, 0.17))
		var b := Basis.from_euler(Vector3(rng.randf() * PI, rng.randf() * PI, rng.randf() * PI))
		var s := rng.randf_range(0.022, 0.042)
		WeltRequisiten.balken(st, Vector3(s, s * 0.8, s), p * Transform3D(b, o), _ton(rng, Color(0.90, 0.95, 0.98), 0.04))
	if i == 4:  # Zitronen
		for k in 14:
			var m: Vector3 = p * Vector3(-0.3 + (k % 7) * 0.1, 0.04, -0.07 + (k / 7) * 0.14)
			knolle(st, m, Vector3(0.048, 0.036, 0.036), _ton(rng, Color(0.97, 0.88, 0.16), 0.05), Color(0.98, 0.92, 0.35), -40.0, 8, 3)
		return
	var arten := [[Color(0.82, 0.84, 0.86), Color(0.24, 0.34, 0.42)], [Color(0.88, 0.62, 0.52), Color(0.62, 0.34, 0.30)],
		[Color(0.80, 0.82, 0.78), Color(0.34, 0.38, 0.30)]]
	var art: Array = arten[i % 3]
	var zahl := 5 if i < 3 else 6
	for k in zahl:
		var x := -0.34 + k * (0.68 / (zahl - 1))
		var kopf: Vector3 = p * Vector3(x + rng.randf_range(-0.012, 0.012), 0.05, -0.17)
		var ende: Vector3 = p * Vector3(x + rng.randf_range(-0.02, 0.02), 0.045, 0.11)
		var bauch := _ton(rng, art[0], 0.05)
		rohr(st, [kopf, kopf.lerp(ende, 0.12), kopf.lerp(ende, 0.4), kopf.lerp(ende, 0.75), ende], [Vector2(0.004, 0.004), Vector2(0.032, 0.019),
			Vector2(0.046, 0.026), Vector2(0.026, 0.016), Vector2(0.008, 0.006)], bauch, art[1], 8)
		var spitze: Vector3 = ende + p.basis * Vector3(0, 0, 0.065)
		for seite in [-0.04, 0.04]:  # Schwanzflosse
			WeltRequisiten._doppelseitig(st, [ende, spitze + p.basis * Vector3(seite, 0.004, 0), spitze + p.basis * Vector3(0, 0.0, -0.025)], art[1])
		knolle(st, kopf.lerp(ende, 0.12) + p.basis * Vector3(0.012, 0.017, 0), Vector3.ONE * 0.007, SCHRIFT, SCHRIFT, 0.0, 5)


# ------------------------------------------------------------------ Schild und Waage
static func _preisschild(st: SurfaceTool, fuss: Vector3) -> void:
	WeltRequisiten.stab(st, fuss + Vector3(0, -0.04, 0), fuss + Vector3(0, 0.04, 0), 0.006, ZINK)
	WeltRequisiten.kiste(st, Vector3(0.1, 0.062, 0.006), fuss + Vector3(0, 0.07, 0), PAPIER)
	WeltRequisiten.kiste(st, Vector3(0.062, 0.006, 0.002), fuss + Vector3(-0.008, 0.086, -0.0045), SCHRIFT)
	WeltRequisiten.kiste(st, Vector3(0.034, 0.014, 0.002), fuss + Vector3(0.014, 0.061, -0.0045), SCHRIFT)


static func _waage(st: SurfaceTool, o: Vector3) -> void:
	WeltRequisiten.kiste(st, Vector3(0.18, 0.07, 0.2), o + Vector3(0, 0.035, 0), ZINK.darkened(0.3))
	WeltRequisiten.kiste(st, Vector3(0.11, 0.035, 0.004), o + Vector3(0, 0.04, -0.103), Color(0.60, 0.88, 0.66, 0.99))
	rohr(st, [o + Vector3(0, 0.07, 0), o + Vector3(0, 0.1, 0), o + Vector3(0, 0.11, 0)],
		[Vector2(0.02, 0.02), Vector2(0.09, 0.09), Vector2(0.11, 0.11)], ZINK, ZINK, 12)
	rohr(st, [o + Vector3(0, 0.111, 0), o + Vector3(0, 0.112, 0)], [Vector2(0.11, 0.11), Vector2.ZERO], ZINK.lightened(0.15), ZINK.lightened(0.15), 12)
