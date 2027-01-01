class_name HudKarte
extends Control
## AP172 (V90, Vorschlag Claude): runde Minikarte unten links. Sie dreht sich mit der Blickrichtung (oben = voraus),
## zeigt Strassen, Wasser, Orte mit Handlung und das Fahrziel; beim schnellen Fahren zoomt sie heraus.

const MASS := 210.0
const ECKEN := 40
const PX_JE_M_STAND := 0.62   ## Massstab im Stand
const PX_JE_M_FAHRT := 0.34   ## Massstab ab 100 km/h
const WASSER := Color(0.22, 0.42, 0.62)
const STRASSE := Color(0.72, 0.74, 0.76)

var norden_wort := ""
var px_je_m := PX_JE_M_STAND
var mitte := Vector2.ZERO          ## Standort in Weltkoordinaten (x, z)
var vorn := Vector2(0, -1)         ## Blickrichtung (x, z)
var ziel := Vector2.INF
var _strassen: Array = []          ## {linie, kiste, breite}
var _wasserlinien: Array = []      ## ebenso
var _wasserflaechen: Array = []    ## {polygon, kiste}
var _orte: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	custom_minimum_size = Vector2(MASS, MASS)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Karte aus weltkarte.json; orte = Einfahrten der Orte mit Handlung.
func lade(karte: Dictionary, orte: PackedVector2Array) -> void:
	_strassen.clear()
	_wasserlinien.clear()
	_wasserflaechen.clear()
	for s in karte.get("strassen", []):
		_strassen.append(_eintrag(s.get("linie", []), float(s.get("breite", 6))))
	for w in karte.get("wasser", []):
		if w.has("polygon"):
			var e := _eintrag(w["polygon"], 0.0)
			_wasserflaechen.append({"polygon": e["linie"], "kiste": e["kiste"]})
		elif w.has("linie"):
			_wasserlinien.append(_eintrag(w["linie"], float(w.get("breite", 20))))
	_orte = orte
	queue_redraw()


static func _eintrag(punkte: Array, breite: float) -> Dictionary:
	var linie := PackedVector2Array()
	for p in punkte:
		linie.append(Vector2(float(p[0]), float(p[1])))
	var kiste := Rect2(linie[0], Vector2.ZERO) if not linie.is_empty() else Rect2()
	for p in linie:
		kiste = kiste.expand(p)
	return {"linie": linie, "kiste": kiste.grow(breite * 0.5 + 1.0), "breite": breite}


## Weltpunkt -> Bildpunkt: voraus ist oben, rechts ist rechts.
static func bild(welt: Vector2, standort: Vector2, blick: Vector2, massstab: float, zentrum: Vector2) -> Vector2:
	var v := blick.normalized()
	var rechts := Vector2(-v.y, v.x)
	var d := welt - standort
	return zentrum + Vector2(d.dot(rechts), -d.dot(v)) * massstab


func stand(standort: Vector2, blick: Vector2, ziel_punkt: Vector2, kmh: float, delta: float) -> void:
	mitte = standort
	if blick.length() > 0.01:
		vorn = blick.normalized()
	ziel = ziel_punkt
	var soll := lerpf(PX_JE_M_STAND, PX_JE_M_FAHRT, clampf(kmh / 100.0, 0.0, 1.0))
	px_je_m = lerpf(px_je_m, soll, clampf(delta * 2.0, 0.0, 1.0))
	queue_redraw()


func _punkte(linie: PackedVector2Array, zentrum: Vector2) -> PackedVector2Array:
	var aus := PackedVector2Array()
	aus.resize(linie.size())
	for i in linie.size():
		aus[i] = bild(linie[i], mitte, vorn, px_je_m, zentrum)
	return aus


## Flaeche als Dreiecke anhaengen; entartete Reste vom Beschneiden fallen weg.
static func _flaeche(netz: Dictionary, punkte: PackedVector2Array, farbe: Color) -> void:
	var folge := Geometry2D.triangulate_polygon(punkte)
	var ab: int = netz["ecken"].size()
	for i in folge:
		netz["folge"].append(ab + i)
	if not folge.is_empty():
		for p in punkte:
			netz["ecken"].append(p)
			netz["farben"].append(farbe)


## Linienzug als Band: je Abschnitt ein Rechteck, um die halbe Breite verlaengert, damit Knicke geschlossen sind.
static func _band(netz: Dictionary, punkte: PackedVector2Array, breit: float, farbe: Color) -> void:
	for i in punkte.size() - 1:
		var laengs := (punkte[i + 1] - punkte[i]).normalized() * breit * 0.5
		if laengs == Vector2.ZERO:
			continue
		var quer := Vector2(-laengs.y, laengs.x)
		var ab: int = netz["ecken"].size()
		var a := punkte[i] - laengs * 0.5
		var b := punkte[i + 1] + laengs * 0.5
		for p in [a + quer, b + quer, b - quer, a - quer]:
			netz["ecken"].append(p)
			netz["farben"].append(farbe)
		for k in [0, 1, 2, 0, 2, 3]:
			netz["folge"].append(ab + k)


func _draw() -> void:
	var z := Vector2(MASS, MASS) * 0.5
	var r := MASS * 0.5 - 4.0
	var reichweite := r / px_je_m
	var kreis := PackedVector2Array()
	for i in ECKEN:
		kreis.append(mitte + Vector2.from_angle(TAU * i / ECKEN) * reichweite)
	var sicht := Rect2(mitte - Vector2(reichweite, reichweite), Vector2(reichweite, reichweite) * 2.0)
	draw_circle(z, r, Color(0.09, 0.11, 0.13, 0.86))
	var netz := {"ecken": PackedVector2Array(), "farben": PackedColorArray(), "folge": PackedInt32Array()}
	for w in _wasserflaechen:
		if sicht.intersects(w["kiste"]):
			for teil in Geometry2D.intersect_polygons(w["polygon"], kreis):
				_flaeche(netz, _punkte(teil, z), WASSER)
	for gruppe in [[_wasserlinien, WASSER], [_strassen, STRASSE]]:
		for s in gruppe[0]:
			if not sicht.intersects(s["kiste"]):
				continue
			var breit := maxf(float(s["breite"]) * px_je_m, 2.0)
			for teil in Geometry2D.intersect_polyline_with_polygon(s["linie"], kreis):
				_band(netz, _punkte(teil, z), breit, gruppe[1])
	if not netz["folge"].is_empty():  # alle Strassen und Gewaesser in einem Zeichenaufruf
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), netz["folge"], netz["ecken"], netz["farben"])
	for o in _orte:
		if mitte.distance_to(o) < reichweite * 0.94:
			var p := bild(o, mitte, vorn, px_je_m, z)
			draw_circle(p, 5.0, Color(0.06, 0.08, 0.10))
			draw_circle(p, 3.5, Color(0.45, 0.80, 0.95))
	draw_arc(z, r + 1.0, 0.0, TAU, 64, Color(0.06, 0.08, 0.10, 0.9), 5.0, true)
	draw_arc(z, r - 1.5, 0.0, TAU, 64, Color(Farben.AKZENT, 0.8), 1.5, true)
	var nord := bild(mitte + Vector2(0, -1), mitte, vorn, 1.0, z) - z
	var np := z + nord.normalized() * (r - 12.0)
	draw_circle(np, 9.0, Color(0.06, 0.08, 0.10, 0.95))
	draw_string(ThemeDB.fallback_font, np + Vector2(-9.0, 4.5), norden_wort, HORIZONTAL_ALIGNMENT_CENTER, 18.0, 12,
		Farben.TEXT)
	if ziel != Vector2.INF:
		var zp := bild(ziel, mitte, vorn, px_je_m, z)
		if zp.distance_to(z) > r - 9.0:  # ausserhalb: am Rand in seiner Richtung
			zp = z + (zp - z).normalized() * (r - 9.0)
		_raute(zp, 9.0, Color(0.06, 0.08, 0.10))
		_raute(zp, 6.5, Farben.AKZENT)
	var pfeil := PackedVector2Array([z + Vector2(0, -11), z + Vector2(8, 9), z + Vector2(0, 4.5), z + Vector2(-8, 9)])
	draw_colored_polygon(pfeil, Color.WHITE)
	pfeil.append(pfeil[0])
	draw_polyline(pfeil, Color(0.06, 0.08, 0.10), 2.0, true)


func _raute(p: Vector2, halb: float, farbe: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -halb), p + Vector2(halb, 0), p + Vector2(0, halb),
		p + Vector2(-halb, 0)]), farbe)
