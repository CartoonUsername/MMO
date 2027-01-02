class_name WeltBauer
extends Node3D
## Baut die Region Grauthal aus daten/weltkarte.json und daten/welt.json (Inhaberentscheidung F2/F3, 2026-11-29).
## Gelaende je Region, Dorne, See und Hafenbecken (mit Ufersperren, Bruecken bleiben frei), Strassen mit Mittelstreifen,
## die 32 Orte als beschriftete Gebaeude, der echte Hof Dornegg (HofBauer) an der Walbeker Strasse, Fuellbebauung und
## Baeume ueber MultiMesh. Nur Darstellung und Kollision; keine Spielregel.
## Zufall nur fuer die Fuellbebauung, mit festem Startwert: dieselbe Welt bei jedem Start.

const STRASSE_Y := 0.05
const BODEN := Color(0.36, 0.44, 0.29)

var karte: Dictionary
var welt: Dictionary
var ort_positionen: Dictionary = {}     ## Ort -> Vector3 (Mitte)
var ort_drehung: Dictionary = {}        ## Ort -> Winkel um Y
var gebaeude_boxen: Array = []          ## [Vector3 mitte, Vector2 groesse, winkel] - Kollision und Freihaltung
var statistik := {"gebaeude": 0, "baeume": 0, "strassen": 0, "orte": 0}
var nahlaub := Nahlaub.new()  ## AP157: Blaetter an Hecken und Bueschen in Kameranaehe
var _kollision: StaticBody3D
var _rng := RandomNumberGenerator.new()
var _ortsbild: WeltOrtsbild
var schlagloecher: Array = []            ## [Vector2 Mitte, Radius, Tiefe 0..1] (AP96: Stoss beim Ueberfahren)
var _loch_raster: Dictionary = {}        ## Vector2i(8-m-Zelle) -> Indizes in schlagloecher
var laternen_lagen: Array = []           ## Lagen der Strassenlaternen (AP92: Lichtflecken am Abend)
var haltestellen: Array = []             ## Lagen der Wartehaeuschen (AP90: Wartende)
var parkbuchten: Array = []              ## [Vector2 Mitte, Winkel] der Autos am Strassenrand (AP89: gepflasterte Buchten)
var baenke_lagen: Array = []             ## Lagen aller Baenke, Sitz nach -Z (AP105: Leute sitzen darauf)
var menschen: Menschen                   ## Begegnungen: umdrehen und gruessen (AP106)
var spielplaetze: Array = []             ## [Lage (-Z zum Wendehammer), Anfang des Wohnwegs] (AP107, WeltGaerten)
var gaerten_beispiele := {}             ## Bildlauf (AP107/AP108): je Art eine Lage (vorgarten, garten, balkon, blumenkasten)
var saison_knoten: Array = []            ## nur im Sommerhalbjahr sichtbar (Blumenkaesten, AP108)
var platz_menschen: Array = []           ## [Lage, Haltung, Groesse, Sonder] fuer Menschen (AP110-AP112: Markt, Fest, Baustellen)
var ortsleben: Ortsleben                 ## Markt, Hafenfest, Innungsstand nach der Uhr; Karussell und Kraene (AP110-AP112)


func baue(p_karte: Dictionary, p_welt: Dictionary, sprache: String = "de") -> void:
	karte = p_karte
	welt = p_welt
	_rng.seed = 20261129
	_sicht_faktor = float(Einstellungen.grafik()["sicht"])
	add_child(nahlaub)  # gehoert der Welt, auch wenn die Grafikstufe sie leer laesst
	_kollision = StaticBody3D.new()
	_kollision.name = "Kollision"
	add_child(_kollision)
	_boden()
	_wasser()
	for s in karte["strassen"]:
		_strasse(s)
	for feld in _netz_baender:
		var mi := MeshInstance3D.new()
		mi.mesh = (_netz_baender[feld][0] as SurfaceTool).commit()
		mi.material_override = _netz_baender[feld][1]
		add_child(mi)
	for feld in _netz_striche:
		_mittelstreifen(_netz_striche[feld][0], _netz_striche[feld])
	_orte(sprache)
	_ortsbild = WeltOrtsbild.new(self)  # Runde 5 (AP86-AP89)
	_ortsbild.vorab()
	WeltPlatzleben.vorab(self)  # Runde 14: Inneres des Kippenfelds frei von Fuellhaeusern
	WeltPark.vorab(self)  # AP180: Parkbloecke frei
	_grundstuecke()
	_fuellbebauung()
	ortsleben = Ortsleben.new()
	ortsleben.name = "Ortsleben"  # text-ok: Knotenname
	add_child(ortsleben)
	WeltBaustellen.new(self).baue(ortsleben)  # Runde 14 (AP112): vor Baeumen und Strassenraum, die weichen den Baustellen aus
	_strassenraum()
	WeltPark.new(self).baue()  # AP180: Parks und Hofgruen, vor dem Nahlaub
	_requisiten()
	_hafen()
	_parkende_autos()
	_felder()
	_baeume()
	_natur()
	_hintergrund()
	statistik["berge"] = WeltBerge.baue(self, karte)  # AP144: ferne Bergkette
	_gewerbe()
	_strassendetails()
	_leben()
	WeltPlatzleben.new(self).baue(ortsleben)  # Runde 14 (AP110/AP111)
	_see_und_rand()
	_ortsbild.baue(sprache)
	_nahgras()
	if float(Einstellungen.grafik()["sicht"]) >= 0.7:
		statistik["nahlaub"] = nahlaub.baue()
	_verdecker_bauen()
	for n in _statisch:
		Statisch.backe(n)
	_flache_ohne_schatten()
	_regionsnamen(sprache)


## Nahgras (AP91; AP157 neu, V76, Vorschlag Claude): einzelne Halme um die Kamera, dicht im nahen Ring, lockerer
## im fernen, dazu Graeser mit Rispen. Die Maske (1 m je Pixel) wird einmal beim Bau gezeichnet: Strassen mit Gehweg,
## alle Gebaeude- und Feldflaechen (als umschliessendes Rechteck), Wasser, grauer Ortsboden. Die Gitter springen in Zellschritten mit der
## Kamera (siehe gras_platz.gdshaderinc), in 3 x 3 Kacheln, damit die Kacheln hinter der Kamera wegfallen. Zahlen in
## weltkarte.nahgras. Aus bei Grafikstufe "niedrig".
const GRAS_PIXEL := 1.0  # AP157: vorher 2 m, das Gras hoerte metertief vor jedem Strassenrand auf
const GRAS_SHADER := preload("res://shader/gras.gdshader")
const RISPEN_SHADER := preload("res://shader/gras_rispen.gdshader")
const GRAS_BILDER := "res://assets/gras/"
var _gras: Array = []  ## [Wurzelknoten, Zellschritt] je Ring


func _nahgras() -> void:
	var sicht := float(Einstellungen.grafik()["sicht"])
	if sicht < 0.7:
		return
	var mn := Vector2(karte["massstab"]["welt_min"][0], karte["massstab"]["welt_min"][1])
	var mx := Vector2(karte["massstab"]["welt_max"][0], karte["massstab"]["welt_max"][1])
	var bild := Image.create(int((mx.x - mn.x) / GRAS_PIXEL), int((mx.y - mn.y) / GRAS_PIXEL), false, Image.FORMAT_L8)
	bild.fill(Color.WHITE)
	for s in karte["strassen"]:
		var halb := float(s["breite"]) * 0.5
		var ohne: bool = s.get("belag", "") in ["feldweg", "landstrasse"] or s.get("land", false) or s.get("platz", false)
		for sch in _schritte(s["linie"], GRAS_PIXEL * 2.0):
			# AP157: nur wo wirklich ein Gehweg liegt (in den Orten), bleibt dessen Breite frei
			var rand := halb + (0.4 if ohne or not region_bei(sch[0]) in ORTSREGIONEN else GEHWEG_BREITE + 0.3)
			_maske_kreis(bild, mn, sch[0], rand)  # rund: an schraegen Strassen bleibt kein breiter Rand ohne Gras
	for g in gebaeude_boxen:
		var m: Vector3 = g[0]
		var gr: Vector2 = g[1]
		var wk := float(g[2])
		var halb := Vector2(absf(cos(wk)) * gr.x + absf(sin(wk)) * gr.y, absf(sin(wk)) * gr.x + absf(cos(wk)) * gr.y) * 0.5 + Vector2.ONE * 0.3
		_maske_rechteck(bild, mn, Vector2(m.x, m.z), halb)
	for wa in karte["wasser"]:
		if wa.has("polygon"):
			var a := Vector2(INF, INF)
			var b := -a
			for q in wa["polygon"]:
				a = a.min(Vector2(q[0], q[1]))
				b = b.max(Vector2(q[0], q[1]))
			_maske_rechteck(bild, mn, (a + b) * 0.5, (b - a) * 0.5 + Vector2.ONE * 2.0)
		if wa.has("linie"):
			for sch in _schritte(wa["linie"], GRAS_PIXEL):
				_maske_rechteck(bild, mn, sch[0], Vector2.ONE * (float(wa["breite"]) * 0.5 + 3.0))
	for f in karte["flaechen"]:
		var farbe: Array = f["farbe"]
		if not (farbe[1] > farbe[0] and farbe[1] > farbe[2]):  # AP157: auf grauem Ortsboden waechst nichts
			_maske_polygon(bild, mn, f["polygon"])
	for park: Rect2 in WeltPark.rechtecke(karte):  # AP180: im Park waechst Gras, auf Wegen, Teich und Beeten nicht
		_maske_park(bild, mn, park, karte["parks"])
	var maske := ImageTexture.create_from_image(bild)
	var cfg: Dictionary = karte["nahgras"]
	var bueschel := 0
	for ring in ["nah", "fern", "rispen"]:
		var r: Dictionary = cfg[ring]
		var sm := ShaderMaterial.new()
		var form: ArrayMesh
		if ring == "rispen":
			sm.shader = RISPEN_SHADER
			sm.set_shader_parameter("rispen", Texturen.textur(GRAS_BILDER + "rispen.png"))
			form = WeltRequisiten.rispe(float(r["breite_m"]), float(r["hoehe_m"]))
		else:
			sm.shader = GRAS_SHADER
			sm.set_shader_parameter("halme", Texturen.textur(GRAS_BILDER + "halme.png"))
			form = WeltRequisiten.grasbueschel(int(r["halme"]), int(r["abschnitte"]), float(r["hoehe_m"]),
				float(r["breite_m"]), float(r["streuung_m"]), 7 if ring == "nah" else 19)
		var zelle := float(r["zelle_m"])
		var radius := float(r["radius_m"]) * minf(sicht, 1.3)
		sm.set_shader_parameter("maske", maske)
		sm.set_shader_parameter("welt_min", mn)
		sm.set_shader_parameter("welt_groesse", mx - mn)
		sm.set_shader_parameter("radius", radius)
		sm.set_shader_parameter("zelle", zelle)
		sm.set_shader_parameter("innen", float(r.get("innen_m", 0.0)))
		sm.set_shader_parameter("belegung", float(r["belegung"]))
		bueschel += _gras_ring("Nahgras_" + ring, form, sm, zelle, radius)  # text-ok: Knotenname
	statistik["nahgras"] = {"bueschel": bueschel, "maske_px": [bild.get_width(), bild.get_height()]}


func _gras_ring(name_: String, form: Mesh, mat: Material, zelle: float, radius: float) -> int:
	var n := int(ceil(radius * 2.0 / zelle))
	var je := int(ceil(n / 3.0))
	var wurzel := Node3D.new()
	wurzel.name = name_
	add_child(wurzel)
	_gras.append([wurzel, zelle])
	var zahl := 0
	for kx in 3:
		for kz in 3:
			var orte: Array = []
			for i in range(kx * je, mini((kx + 1) * je, n)):
				for k in range(kz * je, mini((kz + 1) * je, n)):
					var p := Vector3((i - n / 2) * zelle, 0.0, (k - n / 2) * zelle)
					if Vector2(p.x, p.z).length() < radius + zelle:  # Ecken ausserhalb des Kreises sparen
						orte.append(p)
			if orte.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = form
			mm.instance_count = orte.size()
			for j in orte.size():
				mm.set_instance_transform(j, Transform3D(Basis(), orte[j]))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = mat
			mi.extra_cull_margin = zelle + 0.3
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wurzel.add_child(mi)
			zahl += orte.size()
	return zahl


## Schlagloch eintragen und Schlagloecher an einem Punkt finden (AP96).
func schlagloch_eintragen(p: Vector2, radius: float, tiefe: float) -> void:
	var z := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	if not _loch_raster.has(z):
		_loch_raster[z] = []
	_loch_raster[z].append(schlagloecher.size())
	schlagloecher.append([p, radius, tiefe])


func schlagloecher_bei(p: Vector2) -> Array:
	var aus: Array = []
	var z := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for i in _loch_raster.get(z + Vector2i(dx, dz), []):
				if (schlagloecher[i][0] as Vector2).distance_to(p) < float(schlagloecher[i][1]):
					aus.append(i)
	return aus


func _maske_rechteck(bild: Image, mn: Vector2, mitte: Vector2, halb: Vector2) -> void:
	var a := ((mitte - halb - mn) / GRAS_PIXEL).floor()
	var b := ((mitte + halb - mn) / GRAS_PIXEL).ceil()
	var r := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(0, 0, bild.get_width(), bild.get_height()))
	if r.size.x > 0 and r.size.y > 0:
		bild.fill_rect(r, Color.BLACK)


func _maske_kreis(bild: Image, mn: Vector2, mitte: Vector2, radius: float) -> void:
	var z := -radius + GRAS_PIXEL * 0.5
	while z < radius:
		var x := sqrt(radius * radius - z * z)
		_maske_rechteck(bild, mn, mitte + Vector2(0.0, z), Vector2(x, GRAS_PIXEL * 0.5))
		z += GRAS_PIXEL


func _maske_park(bild: Image, mn: Vector2, r: Rect2, c: Dictionary) -> void:
	var innen := r.grow(-1.5)
	var a := ((innen.position - mn) / GRAS_PIXEL).ceil()
	var b := ((innen.end - mn) / GRAS_PIXEL).floor()
	bild.fill_rect(Rect2i(Vector2i(a), Vector2i(b - a)), Color.WHITE)
	var m := r.get_center()
	var weg := float(c["weg_m"])
	var halb := weg * 0.5 + 0.4
	_maske_rechteck(bild, mn, m, Vector2(halb, r.size.y * 0.5))
	_maske_rechteck(bild, mn, m, Vector2(r.size.x * 0.5, halb))
	var i1 := r.grow(-9.0 - weg * 0.5)
	for seite in [-1.0, 1.0]:
		_maske_rechteck(bild, mn, m + Vector2(0, seite * i1.size.y * 0.5), Vector2(i1.size.x * 0.5 + halb, halb))
		_maske_rechteck(bild, mn, m + Vector2(seite * i1.size.x * 0.5, 0), Vector2(halb, i1.size.y * 0.5))
	_maske_kreis(bild, mn, m, float(c["teich_radius_m"]) + 2.5 + weg + 0.4)
	var schraeg := minf(r.size.x, r.size.y) * 0.24 * 0.75
	for ecke: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_maske_kreis(bild, mn, m + ecke * schraeg, 4.2)


## Vieleck in der Maske schwaerzen, Zeile fuer Zeile zwischen den Schnittpunkten mit den Kanten.
func _maske_polygon(bild: Image, mn: Vector2, ecken: Array) -> void:
	var z0 := INF
	var z1 := -INF
	for q in ecken:
		z0 = minf(z0, q[1])
		z1 = maxf(z1, q[1])
	var z := z0 + GRAS_PIXEL * 0.5
	while z < z1:
		var x: Array = []
		for i in ecken.size():
			var a: Array = ecken[i]
			var b: Array = ecken[(i + 1) % ecken.size()]
			if (a[1] <= z) != (b[1] <= z):
				x.append(lerpf(a[0], b[0], (z - a[1]) / (b[1] - a[1])))
		x.sort()
		for i in range(0, x.size() - 1, 2):
			_maske_rechteck(bild, mn, Vector2((x[i] + x[i + 1]) * 0.5, z), Vector2((x[i + 1] - x[i]) * 0.5, GRAS_PIXEL * 0.5))
		z += GRAS_PIXEL


func _process(_delta: float) -> void:
	var kam := get_viewport().get_camera_3d()
	if kam == null:
		return
	var p := kam.global_position
	for g in _gras:
		(g[0] as Node3D).global_position = Vector3(snappedf(p.x, g[1]), 0.0, snappedf(p.z, g[1]))


# ------------------------------------------------------------------ Geometrie
static func punkt_auf_linie(linie: Array, t: float) -> Array:
	var laengen: Array = []
	var summe := 0.0
	for i in linie.size() - 1:
		var l := Vector2(linie[i][0], linie[i][1]).distance_to(Vector2(linie[i + 1][0], linie[i + 1][1]))
		laengen.append(l)
		summe += l
	var ziel := t * summe
	for i in laengen.size():
		var l: float = laengen[i]
		if ziel <= l or i == laengen.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var u := 0.0 if l == 0 else minf(1.0, ziel / l)
			var r := (b - a) / (l if l > 0 else 1.0)
			return [a.lerp(b, u), r]
		ziel -= l
	return [Vector2(linie[-1][0], linie[-1][1]), Vector2(1, 0)]


static func abstand_zur_linie(p: Vector2, linie: Array) -> float:
	var best := INF
	for i in linie.size() - 1:
		var a := Vector2(linie[i][0], linie[i][1])
		var b := Vector2(linie[i + 1][0], linie[i + 1][1])
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return best


static func im_polygon(p: Vector2, poly: Array) -> bool:
	var pv := PackedVector2Array()
	for q in poly:
		pv.append(Vector2(q[0], q[1]))
	return Geometry2D.is_point_in_polygon(p, pv)


func region_bei(p: Vector2) -> String:
	for f in karte["flaechen"]:
		if f["art"] == "region" and im_polygon(p, f["polygon"]):
			return f["id"]
	return ""


func strasse_bei(p: Vector2, max_abstand: float = 25.0) -> String:
	var best := ""
	var best_d := max_abstand
	for s in karte["strassen"]:
		var d := abstand_zur_linie(p, s["linie"]) - float(s["breite"]) * 0.5
		if d < best_d:
			best_d = d
			best = s["id"]
	return best


func ort_bei(p: Vector2, max_abstand: float = 70.0) -> String:
	var best := ""
	var best_d := max_abstand
	for o in ort_positionen:
		if karte["orte"].any(func(x): return x["id"] == o and x.has("im")):
			continue
		var q: Vector3 = ort_positionen[o]
		var d := p.distance_to(Vector2(q.x, q.z))
		if d < best_d:
			best_d = d
			best = o
	return best


func _im_wasser(p: Vector2, rand: float) -> bool:
	for w in karte["wasser"]:
		if w.has("polygon") and im_polygon(p, w["polygon"]):
			return true
		if w.has("linie") and abstand_zur_linie(p, w["linie"]) < float(w["breite"]) * 0.5 + rand:
			return true
	return false


func _neben_strasse(p: Vector2, rand: float) -> bool:
	for e in _abschnitte(p, rand + 8.0):
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, e[0], e[1])) < float(e[2]) + rand:
			return true
	return false


func _frei(p: Vector2, radius: float) -> bool:
	return _frei_bis(p, radius, gebaeude_boxen.size())


## AP154: Rastersuche, damit tausende Haeuser und hunderte Strassen den Aufbau nicht quadratisch bremsen.
const RASTER := 64.0
var _str_raster: Dictionary = {}  ## Zelle -> [a, b, halbe Breite, Strasse]
var _box_raster: Dictionary = {}  ## Zelle -> Nummern in gebaeude_boxen
var _box_n := 0


static func _zellen(von: Vector2, bis: Vector2) -> Array:
	var a := Vector2i((von / RASTER).floor())
	var b := Vector2i((bis / RASTER).floor())
	var aus: Array = []
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			aus.append(Vector2i(x, y))
	return aus


## Strassenabschnitte, deren Rechteck die Umgebung von p (Halbweite rand) schneidet; ein Abschnitt kann mehrfach kommen.
func _abschnitte(p: Vector2, rand: float) -> Array:
	if _str_raster.is_empty():
		for s in karte["strassen"]:
			var linie: Array = s["linie"]
			for i in linie.size() - 1:
				var a := Vector2(linie[i][0], linie[i][1])
				var b := Vector2(linie[i + 1][0], linie[i + 1][1])
				for z in _zellen(a.min(b), a.max(b)):
					if not _str_raster.has(z):
						_str_raster[z] = []
					_str_raster[z].append([a, b, float(s["breite"]) * 0.5, s])
	var aus: Array = []
	for z in _zellen(p - Vector2(rand, rand), p + Vector2(rand, rand)):
		aus.append_array(_str_raster.get(z, []))
	return aus


## Die von Hand gesetzten Strassen; mit land auch die erzeugten Landstrassen (AP154).
func handstrassen(land: bool = false) -> Array:
	return karte["strassen"].filter(func(s): return not s.get("netz", false) or (land and s.get("belag", "") == "landstrasse"))


# ------------------------------------------------------------------ Bausteine
func _mat(farbe: Color, rauheit: float = 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	m.cull_mode = BaseMaterial3D.CULL_DISABLED  # flache Flaechen von oben und unten sichtbar
	return m


const FASSADE := preload("res://shader/fassade.gdshader")
const BODEN_SHADER := preload("res://shader/boden.gdshader")
const HOF_BELAG := preload("res://shader/hof_belag.gdshader")


## Material aus einem Shader mit Grundfarbe (Fassade, Boden); Vorschlag Claude 2026-12-01.
func _shader_mat(shader: Shader, farbe: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("farbe", farbe)
	if shader == FASSADE:
		_foto_fassade(m)
	return m


## AP178: Fototexturen (Backstein aus beiden Saetzen, Putz) fuer den Fassaden-Shader; fehlen sie, bleibt das Rechenmuster.
func _foto_fassade(m: ShaderMaterial) -> void:
	var teile := {"ziegel": Texturen.welt("ziegel", 0), "ziegel_b": Texturen.welt("ziegel", 1), "putz": Texturen.welt("putz", 0)}
	for name_ in teile:
		var s: Dictionary = teile[name_]
		if s.is_empty():
			return
		m.set_shader_parameter("tex_%s" % name_, s["farbe"])  # text-ok: Uniform-Name
		m.set_shader_parameter("tex_%s_n" % name_, s["normal"])  # text-ok: Uniform-Name
	m.set_shader_parameter("mit_foto", 1.0)


func _polygon_mesh(poly: Array, y: float, farbe: Color, rauheit: float = 0.95) -> MeshInstance3D:
	var pv := PackedVector2Array()
	for q in poly:
		pv.append(Vector2(q[0], q[1]))
	var idx := Geometry2D.triangulate_polygon(pv)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in range(0, idx.size(), 3):
		for k in [i, i + 1, i + 2]:
			var v := pv[idx[k]]
			st.add_vertex(Vector3(v.x, y, v.y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat(farbe, rauheit)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # AP134: flache Flaechen werfen keinen Schatten, jede Schattenstufe zeichnet sie sonst erneut
	return mi


## AP145: Fototextur auf ein Bodenmaterial legen; fehlt sie, bleibt das Rechenmuster wie vorher.
func _boden_textur(m: ShaderMaterial, name: String) -> void:
	var s := Texturen.satz(name)
	if s.is_empty():
		return
	m.set_shader_parameter("mit_textur", 1.0)
	m.set_shader_parameter("tex_farbe", s["farbe"])
	m.set_shader_parameter("tex_normal", s["normal"])
	m.set_shader_parameter("textur_mass", float(s["mass_m"]))
	m.set_shader_parameter("textur_staerke", float(s["boden_staerke"]))


## AP157: Belag aus dem gewaehlten Texturen-Satz in seinen eigenen Farben (farbig 0 = nur Zeichnung).
func _boden_welt(m: ShaderMaterial, art: String, farbig: float, hell: float = 1.0, staerke: float = 0.8, wahl: int = 0) -> bool:
	var s := Texturen.welt(art, wahl)
	if s.is_empty():
		return false
	m.set_shader_parameter("mit_textur", 1.0)
	m.set_shader_parameter("tex_farbe", s["farbe"])
	m.set_shader_parameter("tex_normal", s["normal"])
	m.set_shader_parameter("textur_mass", float(s["mass_m"]))
	m.set_shader_parameter("textur_staerke", staerke)
	m.set_shader_parameter("textur_farbig", farbig)
	m.set_shader_parameter("textur_hell", hell)
	return true


## AP157: Moos- und Erdflecken auf gruenen Flaechen.
func _boden_moos(m: ShaderMaterial) -> void:
	var s := Texturen.welt("moos")
	if s.is_empty():
		return
	m.set_shader_parameter("mit_moos", 1.0)
	m.set_shader_parameter("tex_moos", s["farbe"])
	m.set_shader_parameter("moos_mass", float(s["mass_m"]))
	var zweit := Texturen.welt("moos", 1)
	m.set_shader_parameter("tex_moos_b", zweit.get("farbe", s["farbe"]))
	m.set_shader_parameter("moos_mass_b", float(zweit.get("mass_m", s["mass_m"])))


func _band(linie: Array, breite: float, y: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in linie.size() - 1:
		var a := Vector2(linie[i][0], linie[i][1])
		var b := Vector2(linie[i + 1][0], linie[i + 1][1])
		var r := (b - a).normalized()
		var n := Vector2(-r.y, r.x) * breite * 0.5
		var ea := a - r * breite * 0.5 if i == 0 else a
		var eb := b + r * breite * 0.5
		var p := [ea + n, ea - n, eb - n, eb + n]
		# AP180: UV = (quer, laengs) in Metern fuer Fahrspuren im Boden-Shader
		var lang := a.distance_to(b)
		var uv := [Vector2(breite * 0.5, 0), Vector2(-breite * 0.5, 0), Vector2(-breite * 0.5, lang), Vector2(breite * 0.5, lang)]
		# AP145: im Uhrzeigersinn von oben = Vorderseite; verkehrt herum drehte der Shader die Normale nach unten,
		# die Fahrbahnen bekamen keine Sonne und waren fast schwarz
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[k])
			st.add_vertex(Vector3(p[k].x, y, p[k].y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # AP134
	return mi


func _box_kollision(mitte: Vector3, groesse: Vector3, winkel: float) -> CollisionShape3D:
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = groesse
	f.shape = b
	f.transform = Transform3D(Basis(Vector3.UP, winkel), mitte)
	_kollision.add_child(f)
	return f


# ------------------------------------------------------------------ Teile der Welt
func _boden() -> void:
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	for f in karte["flaechen"]:
		var farbe := Color(f["farbe"][0], f["farbe"][1], f["farbe"][2])
		var flaeche := _polygon_mesh(f["polygon"], 0.0 if f["art"] == "land" else 0.01, farbe)
		flaeche.material_override = _shader_mat(BODEN_SHADER, farbe)  # Wiesen und Flaechen mit Farbvariation
		if farbe.g > farbe.r and farbe.g > farbe.b:  # nur gruene Flaechen bekommen Gras, Ortsboden bleibt glatt
			_boden_textur(flaeche.material_override, "wiese")
			_boden_moos(flaeche.material_override)
		elif f["art"] == "region":  # AP180: grauer Ortsboden als Hoefe mit Platten, Asphalt, Kies und Gruenstreifen
			var hof: ShaderMaterial = flaeche.material_override
			if _boden_welt(hof, "gehweg", 0.45, 0.8, 0.6, 1):
				hof.set_shader_parameter("stadtboden", 1.0)
				var gruen := Texturen.welt("moos", 1)  # nur fuer die Gruenfelder, ohne Moosflecken auf den Platten
				if not gruen.is_empty():
					hof.set_shader_parameter("tex_moos", gruen["farbe"])
					hof.set_shader_parameter("moos_mass", float(gruen["mass_m"]))
		if f["art"] == "land" or f["id"] in ["oberdorne", "seegrund"]:
			(flaeche.material_override as ShaderMaterial).set_shader_parameter("blumen", 1.0)  # Wiesenblumen (AP75)
		add_child(flaeche)
	var groesse := Vector3(float(mx[0] - mn[0]), 2.0, float(mx[1] - mn[1]))
	_box_kollision(Vector3((mn[0] + mx[0]) * 0.5, -1.0, (mn[1] + mx[1]) * 0.5), groesse, 0.0)
	# Rand der Welt: Waende, damit niemand ins Leere faehrt
	for seite in [[groesse.x, (mn[1] + mx[1]) * 0.5 - groesse.z * 0.5, 0.0], [groesse.x, (mn[1] + mx[1]) * 0.5 + groesse.z * 0.5, 0.0]]:
		_box_kollision(Vector3((mn[0] + mx[0]) * 0.5, 2.0, seite[1]), Vector3(groesse.x, 6.0, 2.0), 0.0)
	for x in [float(mn[0]), float(mx[0])]:
		_box_kollision(Vector3(x, 2.0, (mn[1] + mx[1]) * 0.5), Vector3(2.0, 6.0, groesse.z), 0.0)


const WASSER_SHADER := preload("res://shader/wasser.gdshader")


func _wasser() -> void:
	var mat := ShaderMaterial.new()  # bewegtes Wasser (AP73)
	mat.shader = WASSER_SHADER
	var bruecken: Array = karte["strassen"].filter(func(s): return s.get("bruecke", false))
	for w in karte["wasser"]:
		if w.has("polygon"):
			var flaeche := _polygon_mesh(w["polygon"], 0.03, Color(0.20, 0.36, 0.48), 0.15)
			flaeche.material_override = mat
			add_child(flaeche)
			var poly: Array = w["polygon"]
			for i in poly.size():
				_ufer(Vector2(poly[i][0], poly[i][1]), Vector2(poly[(i + 1) % poly.size()][0], poly[(i + 1) % poly.size()][1]), bruecken)
		else:
			add_child(_band(w["linie"], float(w["breite"]), 0.03, mat))
			var linie: Array = w["linie"]
			for seite in [-1, 1]:
				for i in linie.size() - 1:
					var a := Vector2(linie[i][0], linie[i][1])
					var b := Vector2(linie[i + 1][0], linie[i + 1][1])
					var n: Vector2 = (b - a).normalized().orthogonal() * float(w["breite"]) * 0.5 * seite
					_ufer(a + n, b + n, bruecken)


## Ufersperre in Stuecken von 20 Metern; wo eine Bruecke kreuzt, bleibt sie offen.
func _ufer(a: Vector2, b: Vector2, bruecken: Array) -> void:
	var l := a.distance_to(b)
	var stuecke := maxi(1, int(ceil(l / 20.0)))
	for i in stuecke:
		var p := a.lerp(b, (i + 0.5) / stuecke)
		var offen := false
		for br in bruecken:
			if abstand_zur_linie(p, br["linie"]) < float(br["breite"]) * 0.5 + 6.0:
				offen = true
		if offen:
			continue
		var r := (b - a).normalized()
		_box_kollision(Vector3(p.x, 0.6, p.y), Vector3(1.0, 1.6, l / stuecke + 0.5), atan2(r.x, r.y))


func _strasse(s: Dictionary) -> void:
	var feldweg: bool = s.get("belag", "") == "feldweg"
	var farbe := Color(0.47, 0.40, 0.30) if feldweg else Color(0.27, 0.28, 0.30)
	var belag := _shader_mat(BODEN_SHADER, farbe)  # Flicken und Spuren, ohne Sandton
	belag.set_shader_parameter("trocken", 1.0 if feldweg else 0.0)
	if s.get("platz", false):  # Kopfsteinpflaster auf den Plaetzen (Kap. 05b Nr. 32, AP86)
		belag = _shader_mat(BODEN_SHADER, Color(0.47, 0.45, 0.41))
		belag.set_shader_parameter("trocken", 0.0)
		_plaetze += 1
		if not _boden_welt(belag, "kopf", 1.0, 0.9, 0.8, _plaetze):  # AP158: abwechselnd beide Pflaster
			belag = _shader_mat(HOF_BELAG, Color(0.47, 0.45, 0.41))
			belag.set_shader_parameter("pflaster", 1.0)
			belag.set_shader_parameter("kopfstein", 1.0)
			belag.set_shader_parameter("stein", Vector2(0.15, 0.12))
	elif not feldweg and not _boden_welt(belag, "asphalt", 0.25, 0.85, 0.55, 0 if s.get("netz", false) else 1):  # AP158: Hauptstrassen neuer
		_boden_textur(belag, "asphalt")
	if not feldweg and not s.get("platz", false):
		belag.set_shader_parameter("spuren", 1.0)  # AP180: Fahrspuren, Flickstellen, Risse
	var band := _band(s["linie"], float(s["breite"]), STRASSE_Y, belag)
	if not s.get("platz", false):  # AP154/AP161: Strassen gleichen Belags je Feld (FELD_M) zu einem Netz (ein Zeichenaufruf)
		var feld := [Vector2i((Vector2(s["linie"][0][0], s["linie"][0][1]) / FELD_M).floor()), bool(s.get("netz", false)), feldweg]
		if not _netz_baender.has(feld):
			_netz_baender[feld] = [SurfaceTool.new(), belag]
		(_netz_baender[feld][0] as SurfaceTool).append_from(band.mesh, 0, Transform3D.IDENTITY)
		band.free()
	else:
		add_child(band)
	if s.get("bruecke", false):
		var gelaender := _mat(Color(0.55, 0.56, 0.58), 0.7)
		var linie: Array = s["linie"]
		for seite in [-1, 1]:
			var a := Vector2(linie[0][0], linie[0][1])
			var b := Vector2(linie[-1][0], linie[-1][1])
			var n: Vector2 = (b - a).normalized().orthogonal() * (float(s["breite"]) * 0.5 + 0.3) * seite
			var g := _band([[a.x + n.x, a.y + n.y], [b.x + n.x, b.y + n.y]], 0.4, 0.9, gelaender)
			add_child(g)
	if float(s["breite"]) >= 8.0 and not feldweg and not s.get("platz", false):
		if s.get("netz", false):
			var feld := Vector2i((Vector2(s["linie"][0][0], s["linie"][0][1]) / FELD_M).floor())
			if not _netz_striche.has(feld):
				_netz_striche[feld] = []
			_netz_striche[feld].append(s["linie"])
		else:
			_mittelstreifen(s["linie"])
	statistik["strassen"] += 1


func _mittelstreifen(linie: Array, buendel: Array = []) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var strich := PlaneMesh.new()  # AP156: flach (2 statt 12 Dreiecke), von der Seite ist ein 2-cm-Strich nicht zu sehen
	strich.size = Vector2(0.15, 3.0)
	mm.mesh = strich
	var lagen: Array = []
	for zug: Array in (buendel if not buendel.is_empty() else [linie]):
		for i in zug.size() - 1:
			var a := Vector2(zug[i][0], zug[i][1])
			var b := Vector2(zug[i + 1][0], zug[i + 1][1])
			var l := a.distance_to(b)
			var r := (b - a).normalized()
			var d := 4.0
			while d < l - 2.0:
				var p := a + r * d
				lagen.append(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x, STRASSE_Y + 0.03, p.y)))
				d += 9.0
	mm.instance_count = lagen.size()
	for i in lagen.size():
		mm.set_instance_transform(i, lagen[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _mat(Color(0.92, 0.92, 0.86), 0.6)
	add_child(mi)


func _name_von(ort_id: String, sprache: String) -> String:
	for o in welt.get("orte", []):
		if o["id"] == ort_id:
			return str(o.get("name_" + sprache, o.get("name_de", ort_id)))
	return ort_id


func _orte(sprache: String) -> void:
	var arten: Dictionary = karte["gebaeudearten"]
	# erst die Orte an Strassen, dann die Unterorte im Hof
	for o in karte["orte"]:
		if o.has("im"):
			continue
		var s: Dictionary = karte["strassen"].filter(func(x): return x["id"] == o["strasse"])[0]
		var lage := punkt_auf_linie(s["linie"], float(o["t"]))
		var p: Vector2 = lage[0]
		var r: Vector2 = lage[1]
		var art: Dictionary = arten[o["gebaeude"]]
		var rechts := Vector2(-r.y, r.x)
		var abstand := float(s["breite"]) * 0.5 + 4.0 + float(art["tiefe"]) * 0.5
		var mitte := p + rechts * float(o["seite"]) * abstand
		# Gebaeude so drehen, dass die Front (lokal -Z) zur Strasse zeigt
		var zur_strasse := (p - mitte).normalized()
		var winkel := atan2(-zur_strasse.x, -zur_strasse.y)
		ort_positionen[o["id"]] = Vector3(mitte.x, 0, mitte.y)
		ort_drehung[o["id"]] = winkel
		if o["gebaeude"] == "hof":
			_hof(mitte, winkel)
			_hof_lage = [p, r, float(o["seite"]), float(s["breite"]) * 0.5]
		else:
			ort_gebaeude[o["id"]] = _gebaeude(mitte, Vector3(art["breite"], art["hoehe"], art["tiefe"]), winkel,
				Color(art["farbe"][0], art["farbe"][1], art["farbe"][2]), "" if o["id"] in MESHY_ORT_OHNE else str(o["gebaeude"]))
		gebaeude_boxen.append([Vector3(mitte.x, 0, mitte.y), Vector2(art["breite"], art["tiefe"]), winkel])
		if float(art.get("hoehe", 0)) > 3.0:
			_verdecker.append([Vector3(mitte.x, 0, mitte.y), Vector3(art["breite"], art["hoehe"], art["tiefe"]), winkel])
		if o["id"] in ["nordkranz_filiale_walbek", "auktionshalle_lindhafen", "schrottplatz_immen"]:
			_ort_schmuck(o["id"], mitte, winkel, art)
		_schild(Vector3(mitte.x, maxf(float(art["hoehe"]), 6.0) + 2.5, mitte.y), _name_von(o["id"], sprache), 0.7)
		statistik["orte"] += 1
	for o in karte["orte"]:
		if not o.has("im"):
			continue
		var haupt: Vector3 = ort_positionen[o["im"]]
		var w: float = ort_drehung[o["im"]]
		var v := Vector3(o["versatz"][0], o["versatz"][1], o["versatz"][2]).rotated(Vector3.UP, w)
		ort_positionen[o["id"]] = haupt + v
		statistik["orte"] += 1
	if not _hof_lage.is_empty():
		_tankstelle()
	_wahrzeichen()


## Tankstelle gegenueber dem Hof (Kap. 05 §7.4, Kap. 05b Nr. 16, AP68; Vorschlag Claude 2026-12-01): Dach ueber zwei
## Zapfinseln, Kassenhaus mit Glasfront, Preismast ohne Ziffern; eigene Farben, keine echte Marke. Ein Mesh mit
## Vertexfarben (ein Zeichenaufruf), dazu eine leuchtende Dachunterseite. Kollision fuer Saeulen, Inseln, Haus, Mast.
var _hof_lage: Array = []
const TANKSTELLE_GROESSE := Vector2(28.0, 22.0)
const TANKE_GRUEN := Color(0.12, 0.50, 0.36)
const TANKE_GELB := Color(0.95, 0.78, 0.22)


func _tankstelle() -> void:
	var p: Vector2 = _hof_lage[0]
	var r: Vector2 = _hof_lage[1]
	var seite: float = -float(_hof_lage[2])  # gegenueber
	var halb: float = _hof_lage[3]
	var rechts := Vector2(-r.y, r.x)
	var mitte: Vector2 = p + r * 14.0 + rechts * seite * (halb + 3.0 + TANKSTELLE_GROESSE.y * 0.5)
	if not _frei(mitte, 12.0):
		return
	var zur_strasse := (p + r * 14.0 - mitte).normalized()
	var winkel := atan2(-zur_strasse.x, -zur_strasse.y)
	var lage := Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, 0, mitte.y))
	gebaeude_boxen.append([lage.origin, TANKSTELLE_GROESSE, winkel])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var weiss := Color(0.92, 0.92, 0.90)
	var grau := Color(0.55, 0.56, 0.58)
	var glas := Color(0.16, 0.22, 0.28)
	var kisten: Array = [
		# [Groesse, Mitte, Farbe, Kollision]
		[Vector3(TANKSTELLE_GROESSE.x, 0.06, TANKSTELLE_GROESSE.y), Vector3(0, 0.03, 0), Color(0.62, 0.62, 0.60), false],
		[Vector3(16.0, 0.5, 9.0), Vector3(0, 5.15, -3.0), weiss, false],
		[Vector3(16.2, 0.45, 9.2), Vector3(0, 4.75, -3.0), TANKE_GRUEN, false],
		[Vector3(16.25, 0.1, 9.25), Vector3(0, 4.98, -3.0), TANKE_GELB, false],
		[Vector3(12.0, 3.6, 6.0), Vector3(0, 1.8, 6.5), weiss, true],
		[Vector3(12.3, 0.4, 6.3), Vector3(0, 3.8, 6.5), TANKE_GRUEN, false],
		[Vector3(8.5, 2.2, 0.06), Vector3(-1.0, 1.4, 3.47), glas, false],
		[Vector3(1.4, 2.3, 0.07), Vector3(4.2, 1.15, 3.47), Color(0.20, 0.24, 0.28), false],
		[Vector3(1.4, 6.0, 0.4), Vector3(12.0, 3.0, -9.5), grau, true],
		[Vector3(1.6, 1.4, 0.45), Vector3(12.0, 5.4, -9.5), TANKE_GRUEN, false],
		[Vector3(1.3, 2.4, 0.46), Vector3(12.0, 3.5, -9.5), weiss, false],
	]
	for x in [-6.0, 6.0]:
		for z in [-6.0, 0.0]:
			kisten.append([Vector3(0.4, 4.6, 0.4), Vector3(x, 2.3, z), grau, true])
	for x in [-3.2, 3.2]:
		kisten.append([Vector3(1.0, 0.25, 4.0), Vector3(x, 0.13, -3.0), grau, true])
		for z in [-4.2, -1.8]:
			kisten.append([Vector3(0.6, 1.7, 0.45), Vector3(x, 1.1, z), weiss, false])
			kisten.append([Vector3(0.62, 0.25, 0.47), Vector3(x, 1.65, z), TANKE_GRUEN, false])
			kisten.append([Vector3(0.3, 0.2, 0.47), Vector3(x, 1.3, z), Color(0.08, 0.10, 0.12), false])
	# Waschanlage (Nr. 17) hinten links: Portal mit zwei blauen Buersten
	kisten.append([Vector3(0.5, 4.2, 7.0), Vector3(-11.5, 2.1, 6.0), grau, true])
	kisten.append([Vector3(0.5, 4.2, 7.0), Vector3(-7.5, 2.1, 6.0), grau, true])
	kisten.append([Vector3(4.5, 0.6, 7.0), Vector3(-9.5, 4.4, 6.0), TANKE_GRUEN, false])
	kisten.append([Vector3(0.9, 3.0, 0.9), Vector3(-10.4, 2.4, 6.0), Color(0.20, 0.40, 0.80), false])
	kisten.append([Vector3(0.9, 3.0, 0.9), Vector3(-8.6, 2.4, 6.0), Color(0.20, 0.40, 0.80), false])
	for zeile in 3:  # Preiszeilen am Mast: dunkle Balken, keine Ziffern
		kisten.append([Vector3(1.0, 0.22, 0.47), Vector3(12.0, 2.7 + zeile * 0.55, -9.5), Color(0.10, 0.11, 0.12), false])
	for k in kisten:
		WeltRequisiten.kiste(st, k[0], k[1], k[2])
		if k[3]:
			_box_kollision(lage * (k[1] as Vector3), k[0], winkel)
	var mi := MeshInstance3D.new()
	mi.name = "Tankstelle"  # text-ok: Knotenname
	mi.mesh = st.commit()
	mi.material_override = WeltRequisiten.material(0.7)
	mi.transform = lage
	add_child(mi)
	var licht := MeshInstance3D.new()  # leuchtende Unterseite des Dachs
	var flaeche := PlaneMesh.new()
	flaeche.size = Vector2(15.6, 8.6)
	flaeche.flip_faces = true
	licht.mesh = flaeche
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(0.95, 0.95, 0.92)
	lm.emission_enabled = true
	lm.emission = Color(1.0, 0.98, 0.92)
	lm.emission_energy_multiplier = 0.6
	licht.material_override = lm
	licht.transform = lage * Transform3D(Basis(), Vector3(0, 4.88, -3.0))
	add_child(licht)
	statistik["tankstelle"] = 1


## Wahrzeichen (Kap. 05b Nr. 25, 39, 64; AP72; Vorschlag Claude 2026-12-02): Rathaus mit Uhrturm im Ratsbogen,
## Kirche mit Spitzturm in Oberdorne, Backsteinschornstein der alten Waggonfabrik in Walbek (Weltbibel 01 §2.2, §3).
## Lage: erste freie Stelle aus einer kurzen Kandidatenliste; Fassaden mit dem Fassadenshader. Nur Optik, mit Kollision.
const WAHRZEICHEN := {
	"feuerwehr": {"kandidaten": [[-22, -880], [22, -980], [-22, -1060]], "groesse": [16.0, 13.0]},
	"gasthaus": {"kandidaten": [[22, -760], [-22, -790], [24, -1060]], "groesse": [15.0, 16.0]},
	"bauernhof_1": {"kandidaten": [[-160, -1488], [-200, -1580], [-120, -1585]], "groesse": [34.0, 26.0]},
	"bauernhof_2": {"kandidaten": [[-470, -1585], [-430, -1660], [-560, -1700]], "groesse": [34.0, 26.0]},
	"bauernhof_3": {"kandidaten": [[50, -1650], [95, -1900], [-45, -1950]], "groesse": [34.0, 26.0]},
	"blitzer": {"kandidaten": [[9.2, -140], [-9.2, -140], [9.2, -260]], "groesse": [1.0, 1.0]},
	"rathaus": {"kandidaten": [[160, 0], [160, 25], [160, -25]], "groesse": [30.0, 18.0]},
	"kirche": {"kandidaten": [[34, -1180], [-34, -1180], [34, -1450], [-40, -1550]], "groesse": [14.0, 26.0]},
	"schornstein": {"kandidaten": [[-1140, -120], [-1060, -150], [-1140, -60], [-1250, -120]], "groesse": [8.0, 8.0]},
	# AP86/AP89 (Kap. 05b Nr. 26, 71, 72; Vorschlag Claude 2026-12-02)
	"krankenhaus": {"kandidaten": [[90, 330], [90, 420], [-95, 330], [90, 240]], "groesse": [44.0, 26.0]},
	"nordkranz_zentrale": {"kandidaten": [[-3800, -45], [-4000, -45], [-4200, -45]], "groesse": [26.0, 26.0]},
	"zollhof": {"kandidaten": [[-4250, -160], [-3650, -45], [-4300, -45]], "groesse": [40.0, 30.0]},
}
var wahrzeichen_lagen: Dictionary = {}  ## art -> [Vector2 Mitte, Winkel] (AP86: Platz vor dem Rathaus)


func _wahrzeichen() -> void:
	for art in WAHRZEICHEN:
		var d: Dictionary = WAHRZEICHEN[art]
		var g := Vector2(d["groesse"][0], d["groesse"][1])
		for k in d["kandidaten"]:
			var m := Vector2(k[0], k[1])
			if _frei(m, maxf(g.x, g.y) * 0.5) and not _neben_strasse(m, maxf(g.x, g.y) * 0.5 + 1.0) and not _im_wasser(m, 10.0):
				var s := strasse_bei(m, 80.0)
				var winkel := 0.0
				if s != "":
					var linie: Array = karte["strassen"].filter(func(x): return x["id"] == s)[0]["linie"]
					var best := Vector2.ZERO
					var bd := INF
					for i in linie.size() - 1:
						var q := Geometry2D.get_closest_point_to_segment(m, Vector2(linie[i][0], linie[i][1]), Vector2(linie[i + 1][0], linie[i + 1][1]))
						if q.distance_to(m) < bd:
							bd = q.distance_to(m)
							best = q
					var zs := (best - m).normalized()
					winkel = atan2(-zs.x, -zs.y)  # Front (-Z) zur Strasse
				gebaeude_boxen.append([Vector3(m.x, 0, m.y), g, winkel])
				wahrzeichen_lagen[art] = [m, winkel]
				if art == "rathaus":  # Rathausplatz mit Brunnen vor dem Portal freihalten (AP86, WeltOrtsbild)
					var vorn := Vector3(m.x, 0, m.y) + Basis(Vector3.UP, winkel) * Vector3(0, 0, -19.0)
					gebaeude_boxen.append([vorn, Vector2(36.0, 14.0), winkel])
				var knoten: Node3D = call("_baue_" + art.trim_suffix("_1").trim_suffix("_2").trim_suffix("_3"))
				knoten.name = "Wahrzeichen_" + art  # text-ok: Knotenname
				knoten.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(m.x, 0, m.y))
				add_child(knoten)
				FahrzeugModell.backe_teil(knoten)  # AP84: viele Einzelteile in wenige Flaechen
				_box_kollision(Vector3(m.x, 6.0, m.y), Vector3(g.x, 12.0, g.y), winkel)
				statistik["wahrzeichen_" + art] = 1
				break


func _kiste_mit(eltern: Node3D, groesse: Vector3, mitte: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	mi.mesh = b
	mi.position = mitte
	mi.material_override = mat
	eltern.add_child(mi)
	return mi


func _dach_mit(eltern: Node3D, groesse: Vector3, unten: Vector3, farbe: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = WeltRequisiten.satteldach()
	mi.transform = Transform3D(Basis().scaled(groesse), unten)
	eltern.add_child(mi)
	# Satteldach hat weisse Vertexfarbe (Giebel grau): Farbe ueber ein eigenes Material
	var sm := StandardMaterial3D.new()
	sm.albedo_color = farbe
	sm.vertex_color_use_as_albedo = true
	sm.roughness = 0.85
	mi.material_override = sm


func _uhr(eltern: Node3D, mitte: Vector3, drehung: float) -> void:
	var halter := Node3D.new()
	halter.transform = Transform3D(Basis(Vector3.UP, drehung), Vector3(0, mitte.y, 0))
	eltern.add_child(halter)
	var scheibe := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.1
	c.bottom_radius = 1.1
	c.height = 0.1
	c.radial_segments = 24
	scheibe.mesh = c
	scheibe.rotation = Vector3(PI * 0.5, 0, 0)
	scheibe.position = Vector3(0, 0, -mitte.z)
	scheibe.material_override = _mat(Color(0.93, 0.92, 0.86), 0.5)
	halter.add_child(scheibe)
	var gold := _mat(Color(0.75, 0.6, 0.25), 0.4)
	for zeiger in [[Vector3(0.08, 0.8, 0.05), Vector3(0, 0.35, 0), 0.0], [Vector3(0.1, 0.55, 0.05), Vector3(0.2, -0.12, 0), 2.1]]:
		var z := _kiste_mit(halter, zeiger[0], Vector3(0, 0, -mitte.z - 0.07) + (zeiger[1] as Vector3), gold)
		z.rotation.z = float(zeiger[2])


func _baue_rathaus() -> Node3D:
	var n := Node3D.new()
	var ziegel := _shader_mat(FASSADE, Color(0.55, 0.30, 0.22))
	ziegel.set_shader_parameter("geschoss", 3.8)
	ziegel.set_shader_parameter("achse", 3.0)
	var stein := _mat(Color(0.70, 0.68, 0.62), 0.85)
	_kiste_mit(n, Vector3(30.0, 1.2, 18.0), Vector3(0, 0.6, 0), stein)
	_kiste_mit(n, Vector3(28.0, 11.4, 16.0), Vector3(0, 6.9, 0), ziegel)
	_kiste_mit(n, Vector3(28.6, 0.5, 16.6), Vector3(0, 12.8, 0), stein)
	_dach_mit(n, Vector3(28.6, 5.5, 16.6), Vector3(0, 13.0, 0), Color(0.30, 0.31, 0.34))
	# Mittelrisalit mit Treppe und Portal
	_kiste_mit(n, Vector3(8.0, 13.5, 1.6), Vector3(0, 6.75, -8.6), ziegel)
	for i in 4:
		_kiste_mit(n, Vector3(9.0 - i * 0.6, 0.25, 1.2), Vector3(0, 0.12 + i * 0.25, -9.6 - (3 - i) * 0.35), stein)
	_kiste_mit(n, Vector3(3.0, 4.0, 0.2), Vector3(0, 3.2, -9.45), _mat(Color(0.28, 0.20, 0.14), 0.7))
	# Uhrturm hinten mittig
	_kiste_mit(n, Vector3(5.5, 26.0, 5.5), Vector3(0, 13.0, 3.0), ziegel)
	_kiste_mit(n, Vector3(6.2, 0.6, 6.2), Vector3(0, 26.2, 3.0), stein)
	var spitze := MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 0.05
	kegel.bottom_radius = 4.0
	kegel.height = 7.0
	kegel.radial_segments = 4
	spitze.mesh = kegel
	spitze.transform = Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0, 30.0, 3.0))
	spitze.material_override = _mat(Color(0.33, 0.45, 0.42), 0.6)  # Kupfer mit Patina
	n.add_child(spitze)
	for i in 4:
		var w := TAU * i / 4.0
		var p := Vector3(0, 22.5, 2.8)
		var h := Node3D.new()
		h.position = Vector3(0, 0, 3.0)
		n.add_child(h)
		_uhr(h, p, w)
	return n


func _baue_kirche() -> Node3D:
	var n := Node3D.new()
	var putz := _mat(Color(0.88, 0.86, 0.80), 0.9)
	var stein := _mat(Color(0.62, 0.60, 0.56), 0.9)
	_kiste_mit(n, Vector3(12.0, 9.0, 20.0), Vector3(0, 4.5, 3.0), putz)
	_dach_mit(n, Vector3(20.6, 6.5, 12.8), Vector3(0, 9.0, 3.0), Color(0.48, 0.22, 0.16))
	# Dach laeuft entlang der Laenge: Prisma um 90 Grad drehen
	var dach: Node3D = n.get_child(n.get_child_count() - 1)
	dach.transform = Transform3D(Basis(Vector3.UP, PI * 0.5).scaled_local(Vector3(20.6, 6.5, 12.8)), Vector3(0, 9.0, 3.0))
	var glas := _mat(Color(0.22, 0.30, 0.42), 0.15)
	for seite in [-1.0, 1.0]:
		for i in 4:
			_kiste_mit(n, Vector3(0.1, 4.2, 1.3), Vector3(seite * 6.02, 4.6, -3.5 + i * 4.3), glas)
	# Turm vorn mit Spitzhelm
	_kiste_mit(n, Vector3(5.5, 20.0, 5.5), Vector3(0, 10.0, -9.5), putz)
	_kiste_mit(n, Vector3(5.9, 0.8, 5.9), Vector3(0, 0.4, -9.5), stein)
	_kiste_mit(n, Vector3(2.0, 3.6, 0.2), Vector3(0, 1.8, -12.3), _mat(Color(0.30, 0.20, 0.12), 0.7))
	for seite in [-1.0, 1.0]:
		_kiste_mit(n, Vector3(0.1, 2.0, 1.0), Vector3(seite * 2.8, 16.5, -9.5), glas)
	var helm := MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 0.03
	kegel.bottom_radius = 3.9
	kegel.height = 12.0
	kegel.radial_segments = 8
	helm.mesh = kegel
	helm.position = Vector3(0, 26.0, -9.5)
	helm.material_override = _mat(Color(0.25, 0.30, 0.32), 0.6)
	n.add_child(helm)
	var h := Node3D.new()
	h.position = Vector3(0, 0, -9.5)
	n.add_child(h)
	_uhr(h, Vector3(0, 14.5, 2.8), 0.0)
	return n


## Feuerwehrhaus (Nr. 62): drei rote Tore, Schlauchturm, Flachdach.
func _baue_feuerwehr() -> Node3D:
	var n := Node3D.new()
	var putz := _shader_mat(FASSADE, Color(0.86, 0.84, 0.80))
	_kiste_mit(n, Vector3(16.0, 7.0, 12.0), Vector3(0, 3.5, 0), putz)
	_kiste_mit(n, Vector3(16.4, 0.5, 12.4), Vector3(0, 7.2, 0), _mat(Color(0.35, 0.36, 0.38), 0.8))
	for i in 3:
		_kiste_mit(n, Vector3(3.6, 4.2, 0.15), Vector3(-5.0 + i * 5.0, 2.1, -6.05), _mat(Color(0.72, 0.12, 0.10), 0.5))
		for k in 5:
			_kiste_mit(n, Vector3(3.6, 0.04, 0.02), Vector3(-5.0 + i * 5.0, 0.8 + k * 0.8, -6.14), _mat(Color(0.5, 0.08, 0.07), 0.5))
	_kiste_mit(n, Vector3(3.2, 15.0, 3.2), Vector3(9.4, 7.5, 3.0), putz)
	_kiste_mit(n, Vector3(3.6, 0.6, 3.6), Vector3(9.4, 15.2, 3.0), _mat(Color(0.72, 0.12, 0.10), 0.6))
	return n


## Gasthaus mit Fachwerk und Biergarten (Nr. 63).
func _baue_gasthaus() -> Node3D:
	var n := Node3D.new()
	var putz := _mat(Color(0.93, 0.91, 0.85), 0.9)
	var balken := _mat(Color(0.30, 0.20, 0.13), 0.8)
	_kiste_mit(n, Vector3(13.0, 7.0, 9.0), Vector3(0, 3.5, 2.0), putz)
	_dach_mit(n, Vector3(13.8, 4.5, 9.8), Vector3(0, 7.0, 2.0), Color(0.50, 0.22, 0.16))
	for x in [-6.4, -3.2, 0.0, 3.2, 6.4]:  # Fachwerk an der Front
		_kiste_mit(n, Vector3(0.25, 7.0, 0.1), Vector3(x, 3.5, -2.53), balken)
	for y in [0.3, 3.4, 6.9]:
		_kiste_mit(n, Vector3(13.0, 0.25, 0.1), Vector3(0, y, -2.53), balken)
	for x in [-4.8, -1.6, 1.6, 4.8]:
		var streb := _kiste_mit(n, Vector3(0.2, 3.6, 0.1), Vector3(x, 5.1, -2.55), balken)
		streb.rotation.z = 0.6 if x < 0 else -0.6
	var glas := _mat(Color(0.25, 0.30, 0.36), 0.2)
	for x in [-4.8, -1.6, 1.6, 4.8]:
		_kiste_mit(n, Vector3(1.2, 1.3, 0.06), Vector3(x, 1.8, -2.56), glas)
	_kiste_mit(n, Vector3(1.6, 2.4, 0.08), Vector3(0, 1.2, -2.57), balken)
	# Biergarten vorn links: Tische, Baenke, Schirme
	for i in 3:
		var p := Vector3(-4.0 + i * 3.5, 0, -5.8)
		_kiste_mit(n, Vector3(1.8, 0.06, 0.7), p + Vector3(0, 0.75, 0), _mat(Color(0.55, 0.40, 0.25), 0.8))
		for s in [-0.6, 0.6]:
			_kiste_mit(n, Vector3(1.8, 0.05, 0.3), p + Vector3(0, 0.45, s), _mat(Color(0.55, 0.40, 0.25), 0.8))
		var stange := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.03
		c.bottom_radius = 0.03
		c.height = 2.4
		stange.mesh = c
		stange.position = p + Vector3(0, 1.2, 0)
		stange.material_override = _mat(Color(0.8, 0.8, 0.8), 0.5)
		n.add_child(stange)
		var schirm := MeshInstance3D.new()
		var k := CylinderMesh.new()
		k.top_radius = 0.02
		k.bottom_radius = 1.5
		k.height = 0.5
		k.radial_segments = 8
		schirm.mesh = k
		schirm.position = p + Vector3(0, 2.45, 0)
		schirm.material_override = _mat(Color(0.85, 0.82, 0.70) if i % 2 == 0 else Color(0.70, 0.18, 0.14), 0.7)
		n.add_child(schirm)
	return n


## Bauernhof (Nr. 61): Wohnhaus, grosse Holzscheune mit Tor, Silo.
func _baue_bauernhof() -> Node3D:
	var n := Node3D.new()
	_kiste_mit(n, Vector3(10.0, 6.0, 8.0), Vector3(-10.0, 3.0, -4.0), _shader_mat(FASSADE, Color(0.85, 0.80, 0.70)))
	_dach_mit(n, Vector3(10.8, 4.0, 8.8), Vector3(-10.0, 6.0, -4.0), Color(0.48, 0.22, 0.16))
	var holz := _mat(Color(0.42, 0.28, 0.18), 0.9)
	_kiste_mit(n, Vector3(18.0, 7.0, 11.0), Vector3(5.0, 3.5, 2.0), holz)
	_dach_mit(n, Vector3(18.8, 5.5, 11.8), Vector3(5.0, 7.0, 2.0), Color(0.33, 0.33, 0.35))
	_kiste_mit(n, Vector3(4.5, 5.0, 0.15), Vector3(5.0, 2.5, -3.55), _mat(Color(0.30, 0.20, 0.13), 0.9))
	for k in [-1.0, 1.0]:  # Andreaskreuz im Tor
		var strebe := _kiste_mit(n, Vector3(0.2, 6.2, 0.05), Vector3(5.0, 2.5, -3.64), _mat(Color(0.85, 0.82, 0.75), 0.8))
		strebe.rotation.z = 0.7 * k
	var silo := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 2.4
	c.bottom_radius = 2.4
	c.height = 13.0
	c.radial_segments = 16
	silo.mesh = c
	silo.position = Vector3(15.0, 6.5, -7.0)
	silo.material_override = _mat(Color(0.75, 0.76, 0.78), 0.4)
	n.add_child(silo)
	var kuppel := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 2.45
	s.height = 2.4
	s.radial_segments = 16  # AP131
	s.rings = 8
	kuppel.mesh = s
	kuppel.position = Vector3(15.0, 13.0, -7.0)
	kuppel.material_override = _mat(Color(0.65, 0.66, 0.68), 0.4)
	n.add_child(kuppel)
	return n


## Umweltzonen-Schild und Blitzer am Muehlentor (Nr. 10; Weltbibel 01 §3.1 "am Muehlentor steht die Kamera").
func _baue_blitzer() -> Node3D:
	var n := Node3D.new()
	var grau := _mat(Color(0.55, 0.57, 0.6), 0.5)
	var mast := _kiste_mit(n, Vector3(0.14, 4.2, 0.14), Vector3(0, 2.1, 0), grau)
	mast.name = "Mast"  # text-ok: Knotenname
	_kiste_mit(n, Vector3(0.5, 0.5, 0.8), Vector3(0, 4.3, -0.2), _mat(Color(0.25, 0.26, 0.28), 0.4))
	_kiste_mit(n, Vector3(0.3, 0.3, 0.05), Vector3(0, 4.3, -0.62), _mat(Color(0.1, 0.1, 0.12), 0.1))
	_kiste_mit(n, Vector3(0.9, 1.2, 0.04), Vector3(0, 2.4, -0.1), _mat(Color(0.95, 0.95, 0.93), 0.6))
	var ring := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.3
	c.bottom_radius = 0.3
	c.height = 0.02
	ring.mesh = c
	ring.rotation.x = PI * 0.5
	ring.position = Vector3(0, 2.6, -0.13)
	ring.material_override = _mat(Color(0.80, 0.10, 0.10), 0.6)
	n.add_child(ring)
	_kiste_mit(n, Vector3(0.6, 0.25, 0.04), Vector3(0, 2.05, -0.13), _mat(Color(0.20, 0.55, 0.25), 0.6))
	return n


## Krankenhaus (Nr. 26, AP86): heller Bettenblock mit Fensterbaendern, Flachbau mit Haupteingang, Notaufnahme mit
## rotem Vordachband und Leuchtkasten (ohne Rotes Kreuz: geschuetztes Zeichen), Landeplatz auf dem Dach, Rettungswagen.
func _baue_krankenhaus() -> Node3D:
	var n := Node3D.new()
	var hell := _shader_mat(FASSADE, Color(0.90, 0.89, 0.86))
	hell.set_shader_parameter("achse", 2.6)
	hell.set_shader_parameter("geschoss", 3.4)
	var weiss := _mat(Color(0.93, 0.93, 0.92), 0.7)
	var grau := _mat(Color(0.42, 0.43, 0.45), 0.8)
	var rot := _mat(Color(0.78, 0.10, 0.10), 0.6)
	_kiste_mit(n, Vector3(44.0, 17.0, 14.0), Vector3(0, 8.5, 4.0), hell)
	_kiste_mit(n, Vector3(44.6, 0.6, 14.6), Vector3(0, 17.3, 4.0), grau)
	_kiste_mit(n, Vector3(20.0, 6.5, 10.0), Vector3(-10.0, 3.25, -8.0), hell)
	_kiste_mit(n, Vector3(20.4, 0.4, 10.4), Vector3(-10.0, 6.7, -8.0), grau)
	_kiste_mit(n, Vector3(7.0, 3.0, 0.12), Vector3(-10.0, 1.5, -13.07), _mat(Color(0.20, 0.28, 0.34), 0.1))
	_kiste_mit(n, Vector3(9.0, 0.3, 3.2), Vector3(-10.0, 3.3, -14.6), weiss)
	# Notaufnahme rechts: Vordach auf zwei Stuetzen, rotes Band, Leuchtkasten am Bettenhaus
	_kiste_mit(n, Vector3(10.0, 0.35, 7.5), Vector3(15.0, 4.4, -6.75), weiss)
	_kiste_mit(n, Vector3(10.05, 0.55, 7.55), Vector3(15.0, 4.85, -6.75), rot)
	for x in [10.6, 19.4]:
		_kiste_mit(n, Vector3(0.3, 4.3, 0.3), Vector3(x, 2.15, -10.2), grau)
	var leucht := _mat(Color(0.85, 0.10, 0.08), 0.5)
	leucht.emission_enabled = true
	leucht.emission = Color(0.9, 0.12, 0.08)
	leucht.emission_energy_multiplier = 1.4
	_kiste_mit(n, Vector3(5.0, 1.0, 0.3), Vector3(15.0, 6.2, -3.15), leucht)
	_kiste_mit(n, Vector3(4.0, 2.6, 0.1), Vector3(15.0, 1.3, -3.05), _mat(Color(0.20, 0.28, 0.34), 0.1))
	# Landeplatz: graue Scheibe, weisser Ring, H aus drei Balken
	var platte := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 6.0
	c.bottom_radius = 6.0
	c.height = 0.3
	c.radial_segments = 20
	platte.mesh = c
	platte.position = Vector3(10.0, 17.75, 4.0)
	platte.material_override = grau
	n.add_child(platte)
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 4.9
	t.outer_radius = 5.3
	t.rings = 20
	t.ring_segments = 4
	ring.mesh = t
	ring.scale = Vector3(1, 0.1, 1)
	ring.position = Vector3(10.0, 17.92, 4.0)
	ring.material_override = weiss
	n.add_child(ring)
	for teil in [[Vector3(0.6, 0.06, 4.0), Vector3(8.6, 17.93, 4.0)], [Vector3(0.6, 0.06, 4.0), Vector3(11.4, 17.93, 4.0)],
			[Vector3(2.4, 0.06, 0.6), Vector3(10.0, 17.93, 4.0)]]:
		_kiste_mit(n, teil[0], teil[1], weiss)
	# Rettungswagen unter dem Vordach: weisser Kasten mit rotem Band
	_kiste_mit(n, Vector3(2.2, 2.6, 5.6), Vector3(15.0, 1.6, -7.5), weiss)
	_kiste_mit(n, Vector3(2.22, 0.3, 5.62), Vector3(15.0, 1.5, -7.5), rot)
	_kiste_mit(n, Vector3(2.0, 0.9, 0.06), Vector3(15.0, 2.0, -10.32), _mat(Color(0.15, 0.20, 0.26), 0.1))
	return n


## Nordkranz-Zentrale (Nr. 72, AP89): Glasturm in Lindhafen, 66 m, Geschossbaender, Krone und Ring-Logo in Kettenfarbe.
func _baue_nordkranz_zentrale() -> Node3D:
	var n := Node3D.new()
	var glasfassade := _shader_mat(FASSADE, Color(0.30, 0.36, 0.42))
	glasfassade.set_shader_parameter("achse", 1.8)
	glasfassade.set_shader_parameter("geschoss", 4.0)
	glasfassade.set_shader_parameter("glas", Color(0.30, 0.42, 0.52))
	glasfassade.set_shader_parameter("ziegel_anteil", 0.0)
	var stahl := _mat(Color(0.78, 0.80, 0.82), 0.4)
	_kiste_mit(n, Vector3(26.0, 6.0, 26.0), Vector3(0, 3.0, 0), _mat(Color(0.14, 0.20, 0.26), 0.15))
	_kiste_mit(n, Vector3(20.0, 60.0, 20.0), Vector3(0, 36.0, 0), glasfassade)
	for y in range(10, 66, 8):
		_kiste_mit(n, Vector3(20.5, 0.35, 20.5), Vector3(0, float(y), 0), stahl)
	_kiste_mit(n, Vector3(21.0, 3.5, 21.0), Vector3(0, 67.5, 0), _mat(NORDKRANZ_BLAU, 0.5))
	_kiste_mit(n, Vector3(6.0, 3.0, 6.0), Vector3(0, 70.5, 0), stahl)
	_kiste_mit(n, Vector3(0.3, 12.0, 0.3), Vector3(0, 78.0, 0), stahl)
	for w in [0.0, PI * 0.5, PI, PI * 1.5]:  # Ring-Logo auf allen vier Seiten der Krone
		var halter := Node3D.new()
		halter.rotation.y = w
		n.add_child(halter)
		var logo := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 1.0
		t.outer_radius = 1.5
		t.rings = 16
		t.ring_segments = 6
		logo.mesh = t
		logo.rotation.x = PI * 0.5
		logo.position = Vector3(0, 67.5, -10.6)
		logo.material_override = _mat(Color(0.95, 0.95, 0.96), 0.4)
		halter.add_child(logo)
	_kiste_mit(n, Vector3(10.0, 0.4, 4.0), Vector3(0, 6.2, -15.0), stahl)  # Vordach am Eingang
	return n


## Zollhof (Nr. 71, AP89): umzaeunter Hof mit Zollamt, Kontrollhaeuschen und rot-weisser Schranke an der Einfahrt,
## Fahnenmast mit Fantasiefahne, zwei Container und ein Lkw in der Kontrolle. Front (-Z) zur Strasse.
func _baue_zollhof() -> Node3D:
	var n := Node3D.new()
	var beton := _mat(Color(0.55, 0.55, 0.53), 0.95)
	var zaun := _mat(Color(0.40, 0.43, 0.42), 0.6)
	var weiss := _mat(Color(0.92, 0.92, 0.90), 0.7)
	var rot := _mat(Color(0.80, 0.12, 0.10), 0.6)
	_kiste_mit(n, Vector3(40.0, 0.06, 30.0), Vector3(0, 0.04, 0), beton)
	for kante in [[Vector3(-12.0, 1.0, -15.0), Vector3(16.0, 2.0, 0.08)], [Vector3(12.0, 1.0, -15.0), Vector3(16.0, 2.0, 0.08)],
			[Vector3(0, 1.0, 15.0), Vector3(40.0, 2.0, 0.08)], [Vector3(-20.0, 1.0, 0), Vector3(0.08, 2.0, 30.0)],
			[Vector3(20.0, 1.0, 0), Vector3(0.08, 2.0, 30.0)]]:
		_kiste_mit(n, kante[1], kante[0], zaun)
	_kiste_mit(n, Vector3(18.0, 5.0, 9.0), Vector3(0, 2.5, 9.5), _shader_mat(FASSADE, Color(0.80, 0.80, 0.78)))
	_kiste_mit(n, Vector3(18.4, 0.4, 9.4), Vector3(0, 5.2, 9.5), _mat(Color(0.30, 0.31, 0.33), 0.8))
	# Kontrollhaeuschen mit Glasband und Flachdach, rechts der Einfahrt
	_kiste_mit(n, Vector3(3.0, 2.8, 3.0), Vector3(6.5, 1.4, -12.0), weiss)
	_kiste_mit(n, Vector3(3.06, 1.0, 3.06), Vector3(6.5, 1.8, -12.0), _mat(Color(0.18, 0.24, 0.30), 0.1))
	_kiste_mit(n, Vector3(3.8, 0.25, 3.8), Vector3(6.5, 2.95, -12.0), _mat(Color(0.30, 0.31, 0.33), 0.8))
	# Schranke: Pfosten links, Baum quer ueber die Einfahrt in rot-weissen Feldern
	_kiste_mit(n, Vector3(0.45, 1.1, 0.45), Vector3(-4.6, 0.55, -15.6), weiss)
	for i in 9:
		_kiste_mit(n, Vector3(0.95, 0.12, 0.12), Vector3(-4.0 + i * 0.95, 1.0, -15.6), rot if i % 2 == 0 else weiss)
	_kiste_mit(n, Vector3(0.12, 0.8, 0.12), Vector3(4.6, 0.4, -15.6), weiss)
	# Fahnenmast mit Fantasiefahne (gruen-weiss, keine echte Flagge)
	_kiste_mit(n, Vector3(0.14, 9.0, 0.14), Vector3(-12.0, 4.5, 4.0), weiss)
	_kiste_mit(n, Vector3(0.04, 0.8, 1.8), Vector3(-12.0, 8.2, 3.05), _mat(Color(0.20, 0.45, 0.30), 0.8))
	_kiste_mit(n, Vector3(0.04, 0.8, 1.8), Vector3(-12.0, 7.4, 3.05), weiss)
	for c in [[Vector3(-12.0, 1.3, -4.0), CONTAINER_FARBEN[0]], [Vector3(-12.0, 3.9, -4.0), CONTAINER_FARBEN[1]], [Vector3(-12.0, 1.3, 1.0), CONTAINER_FARBEN[2]]]:
		var kiste := _kiste_mit(n, Vector3(2.44, 2.6, 12.2), c[0], _mat(c[1], 0.8))  # Container in Farbe (Vertexfarbe des Requisits ist weiss)
		for k in 9:
			_kiste_mit(n, Vector3(2.5, 2.4, 0.08), (c[0] as Vector3) + Vector3(0, 0, -5.4 + k * 1.35), _mat((c[1] as Color).darkened(0.15), 0.8))
		kiste.name = "Container"  # text-ok: Knotenname
	var lkw := MeshInstance3D.new()
	lkw.mesh = WeltRequisiten.sattelzug()
	lkw.transform = Transform3D(Basis(), Vector3(2.0, 0, -2.0))
	lkw.material_override = WeltRequisiten.material(0.6)
	n.add_child(lkw)
	return n


## Nordkranz-Filiale und Auktionshalle (Nr. 37, 69; AP83): Glasfront, Blende in Kettenfarbe, Fahnen und Autos an der
## Filiale; Tonnendach, Tore und Autoreihen an der Auktionshalle. Stellflaechen als Gebaeudeflaeche eingetragen.
const NORDKRANZ_BLAU := Color(0.10, 0.30, 0.62)


func _ort_schmuck(id: String, mitte: Vector2, winkel: float, art: Dictionary) -> void:
	var b := float(art["breite"])
	var t := float(art["tiefe"])
	var h := float(art["hoehe"])
	var basis := Basis(Vector3.UP, winkel)
	var lage := Transform3D(basis, Vector3(mitte.x, 0, mitte.y))
	var n := Node3D.new()
	n.name = "Schmuck_" + id  # text-ok: Knotenname
	n.transform = lage
	add_child(n)
	_statisch.append(n)  # AP161: am Ende zusammenfassen
	var vorn := -t * 0.5 - 0.08
	if id == "nordkranz_filiale_walbek":
		_kiste_mit(n, Vector3(b - 2.0, h * 0.72, 0.1), Vector3(0, h * 0.38, vorn), _mat(Color(0.14, 0.22, 0.30), 0.05))
		for i in 9:
			_kiste_mit(n, Vector3(0.14, h * 0.72, 0.16), Vector3(-(b - 2.0) * 0.5 + i * (b - 2.0) / 8.0, h * 0.38, vorn - 0.04), _mat(Color(0.85, 0.86, 0.88), 0.3))
		_kiste_mit(n, Vector3(b + 0.4, 1.4, 0.3), Vector3(0, h - 0.5, vorn - 0.1), _mat(Color(0.95, 0.95, 0.96), 0.4))
		_kiste_mit(n, Vector3(b + 0.42, 0.35, 0.32), Vector3(0, h - 0.95, vorn - 0.11), _mat(NORDKRANZ_BLAU, 0.4))
		for i in 4:
			var x := -b * 0.5 + 2.0 + i * 3.0
			_kiste_mit(n, Vector3(0.12, 8.0, 0.12), Vector3(x, 4.0, vorn - 3.0), _mat(Color(0.85, 0.86, 0.88), 0.3))
			_kiste_mit(n, Vector3(0.05, 2.6, 1.1), Vector3(x, 6.6, vorn - 2.4), _mat(NORDKRANZ_BLAU if i % 2 == 0 else Color(0.95, 0.95, 0.96), 0.7))
		for seite in [-1.0, 1.0]:  # Stellflaechen links und rechts, Autos quer, Nase nach aussen
			var lot := Vector3(seite * (b * 0.5 + 4.0), 0, 0)
			gebaeude_boxen.append([lage * lot, Vector2(7.0, t), winkel])
			for k in int(t / 2.7):
				var q3: Vector3 = lage * Vector3(seite * (b * 0.5 + 4.0), 0, -t * 0.5 + 1.4 + k * 2.7)
				var zs: Vector3 = basis * Vector3(seite, 0, 0)
				_parkplaetze.append([Vector2(q3.x, q3.z), atan2(zs.x, zs.z), "seegrund"])  # gepflegte, neuere Wagen
	elif id == "schrottplatz_immen":
		# Der Ortskoerper ist ein 3-m-Block ueber dem ganzen Gelaende: Optik durch Wellblechzaun, Schotter, Stapel und Kran
		for k in ort_gebaeude.get(id, []):
			if k is Node3D and not k is CollisionShape3D:
				(k as Node3D).visible = false
		_kiste_mit(n, Vector3(b, 0.05, t), Vector3(0, 0.03, 0), _mat(Color(0.42, 0.38, 0.33), 1.0))
		var blech := _mat(Color(0.48, 0.50, 0.50), 0.6)
		for kante in [[Vector3(0, 1.25, -t * 0.5), Vector3(b, 2.5, 0.1)], [Vector3(0, 1.25, t * 0.5), Vector3(b, 2.5, 0.1)],
				[Vector3(-b * 0.5, 1.25, 0), Vector3(0.1, 2.5, t)], [Vector3(b * 0.5, 1.25, 0), Vector3(0.1, 2.5, t)]]:
			_kiste_mit(n, kante[1], kante[0], blech)
		_kiste_mit(n, Vector3(6.0, 2.6, 0.12), Vector3(0, 1.3, -t * 0.5 - 0.05), _mat(Color(0.30, 0.32, 0.34), 0.6))  # Tor
		var stapel: Array = []
		var farben: Array = []
		var dumpf := [Color(0.45, 0.20, 0.16), Color(0.28, 0.34, 0.45), Color(0.40, 0.42, 0.38), Color(0.52, 0.46, 0.30), Color(0.25, 0.27, 0.28)]
		for x in range(int(-b * 0.5) + 5, int(b * 0.5) - 4, 5):
			for z in range(int(-t * 0.5) + 6, int(t * 0.5) - 4, 7):
				var p2 := Vector2(x, z)
				if absf(x) < 6.0 and z < 0:
					continue  # Gasse am Tor
				for k in 1 + int(_hash(p2, 60.0) * 4.0):
					stapel.append(lage * Transform3D(Basis(Vector3.UP, (_hash(p2, 61.0 + k) - 0.5) * 0.3), Vector3(x, k * 0.56, z)))
					farben.append(dumpf[int(_hash(p2, 62.0 + k) * dumpf.size()) % dumpf.size()])
		_kacheln("Schrott_Stapel", WeltRequisiten.schrottauto(), stapel, farben, WeltRequisiten.material(0.8), 600.0)  # text-ok: Knotenname
		var kran := Node3D.new()
		kran.position = Vector3(b * 0.3, 0, t * 0.2)
		n.add_child(kran)
		var gelb := _mat(Color(0.85, 0.62, 0.15), 0.5)
		_kiste_mit(kran, Vector3(3.0, 2.0, 4.0), Vector3(0, 1.0, 0), gelb)
		var arm := _kiste_mit(kran, Vector3(0.5, 0.5, 14.0), Vector3(0, 6.0, -5.0), gelb)
		arm.rotation.x = 0.55
		_kiste_mit(kran, Vector3(0.06, 4.0, 0.06), Vector3(0, 7.0, -10.8), _mat(Color(0.1, 0.1, 0.1), 0.8))
		var magnet := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.9
		c.bottom_radius = 0.9
		c.height = 0.4
		magnet.mesh = c
		magnet.position = Vector3(0, 4.9, -10.8)
		magnet.material_override = _mat(Color(0.15, 0.15, 0.16), 0.6)
		kran.add_child(magnet)
	elif id == "auktionshalle_lindhafen":
		var tonne := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = t * 0.5
		c.bottom_radius = t * 0.5
		c.height = b
		c.radial_segments = 24
		tonne.mesh = c
		tonne.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5).scaled_local(Vector3(0.3, 1, 1)), Vector3(0, h, 0))  # flaches Tonnendach
		tonne.material_override = _mat(Color(0.58, 0.60, 0.63), 0.5)
		n.add_child(tonne)
		for i in 4:
			_kiste_mit(n, Vector3(7.0, 6.0, 0.2), Vector3(-b * 0.5 + 8.0 + i * (b - 16.0) / 3.0, 3.0, vorn), _mat(Color(0.30, 0.32, 0.36), 0.5))
		_kiste_mit(n, Vector3(b * 0.6, 1.8, 0.3), Vector3(0, h - 1.4, vorn - 0.1), _mat(Color(0.18, 0.20, 0.24), 0.5))
		for seite in [-1.0, 1.0]:
			var lot := Vector3(seite * (b * 0.5 + 4.0), 0, 0)
			gebaeude_boxen.append([lage * lot, Vector2(7.0, t), winkel])
			for k in int(t / 2.7):
				var q3: Vector3 = lage * Vector3(seite * (b * 0.5 + 4.0), 0, -t * 0.5 + 1.4 + k * 2.7)
				var zs: Vector3 = basis * Vector3(seite, 0, 0)
				_parkplaetze.append([Vector2(q3.x, q3.z), atan2(zs.x, zs.z), "walbek"])


func _baue_schornstein() -> Node3D:
	var n := Node3D.new()
	var ziegel := _mat(Color(0.52, 0.27, 0.20), 0.9)
	_kiste_mit(n, Vector3(7.0, 4.0, 7.0), Vector3(0, 2.0, 0), ziegel)
	var schaft := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.2
	c.bottom_radius = 2.2
	c.height = 44.0
	c.radial_segments = 16
	schaft.mesh = c
	schaft.position = Vector3(0, 26.0, 0)
	schaft.material_override = ziegel
	n.add_child(schaft)
	for y in [20.0, 34.0, 47.0]:
		var ring := MeshInstance3D.new()
		var r := CylinderMesh.new()
		var rad := lerpf(2.2, 1.2, (y - 4.0) / 44.0) + 0.12
		r.top_radius = rad
		r.bottom_radius = rad
		r.height = 0.6
		r.radial_segments = 16
		ring.mesh = r
		ring.position = Vector3(0, y, 0)
		ring.material_override = _mat(Color(0.22, 0.20, 0.19), 0.8)
		n.add_child(ring)
	return n


func _hof(mitte: Vector2, winkel: float) -> void:
	var hof := HofBauer.new()
	hof.name = "HofDornegg"
	hof.mit_fahrzeugen = false
	hof.ohne_umland = true
	hof.mit_kollision = true  # Gebaeude bekommen ihre Kollision vom HofBauer, nur wenn sie stehen (AP27)
	add_child(hof)
	hof.baue()
	var g: Dictionary = Daten.hof["grundstueck"]
	var lokal_mitte := Vector3(float(g["breite"]) * 0.5, 0, float(g["tiefe"]) * 0.5)
	var basis := Basis(Vector3.UP, winkel)
	hof.transform = Transform3D(basis, Vector3(mitte.x, 0.02, mitte.y) - basis * lokal_mitte)


## AP129e (V38, Vorschlag Claude): Meshy-Gebaeude fuer die Orte, je Gebaeudeart [Datei, Drehung in Grad]. Die Huellbox bleibt
## Mass fuer Kollision und Bauplatz; ohne Datei bleibt die Kiste mit Fassaden-Shader.
const MESHY_ORT := {"wohnhaus": ["haus_satteldach", 180.0], "laden": ["haus_laden", 180.0], "werkstatt": ["haus_werkstatt", 180.0],
	"amt": ["haus_amt", 180.0], "halle": ["haus_halle", 180.0], "autohaus": ["haus_autohaus", 180.0]}
const MESHY_ORT_OHNE := ["klassikerhalle_oberdorne"]  ## Ortsbild ersetzt dort das Material der Kiste (Klinker-Shader)


func _gebaeude(mitte: Vector2, groesse: Vector3, winkel: float, farbe: Color, meshy_art: String = "") -> Array:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = groesse
	mi.mesh = m
	mi.material_override = _shader_mat(FASSADE, farbe)  # Fenster je Stockwerk aus dem Shader
	var neu: Mesh = null
	if MESHY_ORT.has(meshy_art):
		neu = MeshyForm.passend(MESHY_ORT[meshy_art][0], m, "kiste", float(MESHY_ORT[meshy_art][1]))
		if neu != null:
			mi.mesh = neu
			mi.material_override = null
	mi.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, groesse.y * 0.5, mitte.y))
	add_child(mi)
	# Dachkante und Fensterband machen aus der Kiste ein Haus
	var dach := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(groesse.x + 0.6, 0.4, groesse.z + 0.6)
	dach.mesh = dm if neu == null else null  # Meshy-Haus bringt sein Dach mit
	dach.material_override = _mat(farbe.darkened(0.35), 0.8)
	dach.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, groesse.y + 0.2, mitte.y))
	add_child(dach)
	# Eingang mit Vordach statt des frueheren Fensterbands (die Fenster zeichnet jetzt der Fassaden-Shader)
	var fenster := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(minf(2.4, groesse.x * 0.4), minf(2.4, groesse.y * 0.6), 0.12)
	fenster.mesh = fm if neu == null else null
	fenster.material_override = _mat(Color(0.20, 0.17, 0.14), 0.5)
	fenster.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, fm.size.y * 0.5, mitte.y)) \
		* Transform3D(Basis(), Vector3(0, 0, -groesse.z * 0.5 - 0.06))
	add_child(fenster)
	var kollision := _box_kollision(Vector3(mitte.x, groesse.y * 0.5, mitte.y), groesse, winkel)
	statistik["gebaeude"] += 1
	return [mi, dach, fenster, kollision]


func _schild(pos: Vector3, text: String, groesse: float) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.02 * groesse
	l.font_size = 48
	l.outline_size = 10
	l.modulate = Color(1, 1, 0.92)
	l.visibility_range_end = 120.0  # AP125: Ortsnamen nur aus der Naehe, nicht quer ueber den Himmel
	l.visibility_range_end_margin = 30.0
	l.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(l)


## Fuellbebauung entlang der Strassen: Dichte, Hoehe und Groesse aus der Region (weltkarte.flaechen.bebauung).
## Grundstuecke der Immobilien-Engine (AP28): eingezaeunte Flaeche an der Strasse, Tor zur Strasse, bei der Halle
## in Lindhafen eine alte Halle, dazu ein Schild (Text setzt die Welt je nach Stand). Vor der Fuellbebauung, damit
## dort nichts anderes steht.
var _statisch: Array = []                ## AP161: Knoten, deren Kleinteile am Ende zu je einem Netz werden
var ort_gebaeude: Dictionary = {}       ## Ort -> [Haus, Dach, Fenster, Kollision], damit Standorte es zeigen oder verbergen (AP49)
var grundstueck_lagen: Dictionary = {}   ## id -> {mitte: Vector3, winkel, groesse: Vector2, schild: Label3D}


func _grundstuecke() -> void:
	for g in karte.get("grundstuecke", {}).get("orte", []):
		var s: Dictionary = karte["strassen"].filter(func(x): return x["id"] == g["strasse"])[0]
		var lage := punkt_auf_linie(s["linie"], float(g["t"]))
		var p: Vector2 = lage[0]
		var r: Vector2 = lage[1]
		var rechts := Vector2(-r.y, r.x)
		var tiefe := float(g["tiefe"])
		var breite := float(g["breite"])
		var mitte := p + rechts * float(g["seite"]) * (float(s["breite"]) * 0.5 + 3.0 + tiefe * 0.5)
		var zur_strasse := (p - mitte).normalized()
		var winkel := atan2(-zur_strasse.x, -zur_strasse.y)
		var basis := Basis(Vector3.UP, winkel)
		var m3 := Vector3(mitte.x, 0, mitte.y)
		gebaeude_boxen.append([m3, Vector2(breite, tiefe), winkel])
		var boden := MeshInstance3D.new()
		var platte := PlaneMesh.new()
		platte.size = Vector2(breite, tiefe)
		boden.mesh = platte
		boden.material_override = _mat(Color(0.47, 0.44, 0.38), 0.98)
		boden.transform = Transform3D(basis, m3 + Vector3(0, 0.03, 0))
		add_child(boden)
		# Zaun rundum, vorn (zur Strasse, lokal -Z) ein Tor von 8 m
		var pfosten := BoxMesh.new()
		pfosten.size = Vector3(0.1, 1.8, 0.1)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pfosten
		var punkte: Array = []
		for seite in [[Vector2(-1, -1), Vector2(1, -1)], [Vector2(1, -1), Vector2(1, 1)], [Vector2(1, 1), Vector2(-1, 1)], [Vector2(-1, 1), Vector2(-1, -1)]]:
			var a: Vector2 = seite[0] * Vector2(breite, tiefe) * 0.5
			var b: Vector2 = seite[1] * Vector2(breite, tiefe) * 0.5
			var n := int(a.distance_to(b) / 2.5)
			for i in n:
				var q := a.lerp(b, float(i) / n)
				if absf(q.y + tiefe * 0.5) < 0.01 and absf(q.x) < 4.0:
					continue  # Tor
				punkte.append(q)
		mm.instance_count = punkte.size()
		for i in punkte.size():
			var q: Vector2 = punkte[i]
			mm.set_instance_transform(i, Transform3D(basis, m3 + basis * Vector3(q.x, 0.9, q.y)))
		var zaun := MultiMeshInstance3D.new()
		zaun.multimesh = mm
		zaun.material_override = _mat(Color(0.55, 0.57, 0.58), 0.6)
		add_child(zaun)
		if str(g["nutzung"]) == "halle":
			var halle := MeshInstance3D.new()
			var hm := BoxMesh.new()
			hm.size = Vector3(breite * 0.62, 7.0, tiefe * 0.6)
			halle.mesh = hm
			halle.material_override = _mat(Color(0.52, 0.50, 0.46), 0.9)
			halle.transform = Transform3D(basis, m3 + basis * Vector3(0, 3.5, tiefe * 0.12))
			add_child(halle)
			_box_kollision(m3 + basis * Vector3(0, 3.5, tiefe * 0.12), hm.size, winkel)
		var schild := Label3D.new()
		schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		schild.font_size = 52
		schild.outline_size = 10
		schild.modulate = Color(0.95, 0.9, 0.75)
		schild.position = m3 + basis * Vector3(breite * 0.3, 3.0, -tiefe * 0.5)
		schild.visibility_range_end = 300.0
		add_child(schild)
		grundstueck_lagen[g["id"]] = {"mitte": m3, "winkel": winkel, "groesse": Vector2(breite, tiefe), "schild": schild,
			"einfahrt": Vector3(p.x, 0.08, p.y) + Vector3(rechts.x, 0, rechts.y) * float(g["seite"]) * maxf(0.0, float(s["breite"]) * 0.5 - 2.0)}
		ort_positionen[g["id"]] = m3


func _fuellbebauung() -> void:
	var je_farbe := {}
	_siedlungen(je_farbe)  # AP104: zuerst, damit die Hausreihen an den Strassen die Wohnwege frei lassen
	_hochhaeuser()  # AP177: vor den Reihen, damit die Tuerme ihren Platz behalten
	for s in karte["strassen"]:
		if s.get("bruecke", false) or s.get("belag", "") == "feldweg":
			continue
		if s.get("netz", false):  # AP154: an diesen Strassen stehen die Haeuser aus werlte_haeuser.json
			continue
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			var r := (b - a).normalized()
			var rechts := Vector2(-r.y, r.x)
			var d := 10.0
			while d < l - 10.0:
				var p := a + r * d
				var region := region_bei(p)
				var f: Dictionary = {}
				for fl in karte["flaechen"]:
					if fl["id"] == region:
						f = fl
				var beb: Dictionary = f.get("bebauung", {"abstand": 120, "hoehe": [5, 8], "tiefe": [10, 14], "breite": [10, 14]})
				if f.has("reihe"):  # AP132: diese Regionen bekommen geschlossene Hausreihen (_reihen_strasse)
					d += float(beb["abstand"])
					continue
				for seite in [-1, 1]:
					var br := _rng.randf_range(beb["breite"][0], beb["breite"][1])
					var tf := _rng.randf_range(beb["tiefe"][0], beb["tiefe"][1])
					var h := _rng.randf_range(beb["hoehe"][0], beb["hoehe"][1])
					var m: Vector2 = p + rechts * seite * (float(s["breite"]) * 0.5 + 5.0 + tf * 0.5)
					if region == "" or _rng.randf() < 0.25:
						continue
					if _im_wasser(m, maxf(br, tf) * 0.6) or _neben_strasse(m, tf * 0.5 + 3.0) or not _frei(m, maxf(br, tf) * 0.6):
						continue
					var winkel := atan2(r.x, r.y)
					var farbe := Color.from_hsv(_rng.randf_range(0.02, 0.12), _rng.randf_range(0.15, 0.40), _rng.randf_range(0.38, 0.62))
					_haus_eintragen(je_farbe, m, br, tf, h, winkel, region, -rechts * seite, farbe)
				d += float(beb["abstand"])
		_reihen_strasse(s, je_farbe)
	_echte_haeuser(je_farbe, Daten.k("werlte_haeuser").get("haeuser", []))  # AP154: sonst ueberall nach Grundriss
	_hinterhaeuser(je_farbe)  # AP177: zweite Zeile, nur wo noch Platz ist
	var wuerfel := BoxMesh.new()
	wuerfel.size = Vector3.ONE
	for stufe in je_farbe:
		var lagen: Array = je_farbe[stufe]["lagen"]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = wuerfel
		mm.instance_count = lagen.size()
		for i in lagen.size():
			mm.set_instance_transform(i, lagen[i][0])
			mm.set_instance_color(i, lagen[i][4])
			_box_kollision(lagen[i][3], lagen[i][1], lagen[i][2])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _shader_mat(FASSADE, je_farbe[stufe]["farbe"])  # Fenster auch an den Bloecken
		if stufe in [2, 4]:  # AP178: Stadtbloecke mit Ladenzeile und Gesimsen
			(mi.material_override as ShaderMaterial).set_shader_parameter("stadt", 1.0)
		if je_farbe[stufe]["wohnen"]:
			(mi.material_override as ShaderMaterial).set_shader_parameter("laden_ab", 2.0)  # Siedlung: Haustuer statt Laden
		add_child(mi)
		statistik["gebaeude"] += lagen.size()
	for id in _meshy_haeuser:
		var lagen_m: Array = _meshy_haeuser[id][0]
		for l in lagen_m.size():
			var tl: Transform3D = lagen_m[l]
			_box_kollision(tl.origin, tl.basis.get_scale(), float(_meshy_haeuser[id][2][l]))
		_kacheln_m(id.replace("haus_", "Haus_M_"), id, wuerfel, lagen_m, _meshy_haeuser[id][1], _fern_putz(), MESHY_HAUS_SICHT, MESHY_HAUS_NAH, "kiste", 180.0, true)  # text-ok: Knotenname
		statistik["gebaeude"] += lagen_m.size()
		statistik["meshy_haeuser"] = int(statistik.get("meshy_haeuser", 0)) + lagen_m.size()
	_haus_fern_bauen(wuerfel)
	_hausdetails()


## Fernform der Meshy-Haeuser: Fassade in der Putzfarbe des Hauses, ohne die Backstein-Lotterie der Kisten (AP152).
## AP161: die ferne Kiste ist fuer jedes Hausmodell dasselbe Netz mit demselben Material. In der mittleren Ferne bleibt sie
## je Modell (damit sie genau dort beginnt, wo die Meshy-Form desselben Modells endet), weiter weg gibt es ein MultiMesh je
## Kachel fuer alle Modelle zusammen: weniger Zeichenaufrufe. Godot misst die Sichtweite zur Mitte jedes MultiMesh; die
## Mitte eines Modells liegt hoechstens HAUS_MITTEN_M von der Kachelmitte, darum ueberlappen sich die beiden Kisten-Schichten
## (gleiche Kisten, unsichtbar) und die gemeinsame beginnt weit genug hinter der Meshy-Form.
const HAUS_MITTEN_M := 75.0
const HAUS_BLENDE_M := 25.0  ## Ueberblendrand der Schichten in _kacheln
var _haus_fern := {"lagen": [], "farben": []}


## [Ende der Kiste je Modell, Beginn der gemeinsamen Kiste] als Werte fuer _kacheln bei Sichtfaktor f.
static func haus_fern_grenzen(f: float) -> Array:
	var ab := MESHY_HAUS_NAH + (HAUS_MITTEN_M + HAUS_BLENDE_M) / f
	return [ab + HAUS_MITTEN_M / f, ab]


func _haus_fern_bauen(kiste: Mesh) -> void:
	var lagen: Array = _haus_fern["lagen"]
	if not lagen.is_empty():
		var vorher := get_child_count()
		_kacheln("Haus_M_fern", kiste, lagen, _haus_fern["farben"], _fern_putz(), MESHY_HAUS_SICHT, NAH_KACHEL, haus_fern_grenzen(_sicht_faktor)[1])  # text-ok: Knotenname
		for i in range(vorher, get_child_count()):  # Sichtweite zur Kachelmitte messen
			(get_child(i) as MultiMeshInstance3D).custom_aabb = AABB(Vector3(-NAH_KACHEL * 0.65, -1.0, -NAH_KACHEL * 0.65),
				Vector3(NAH_KACHEL * 1.3, 30.0, NAH_KACHEL * 1.3))
	_haus_fern = {"lagen": [], "farben": []}


func _fern_putz() -> ShaderMaterial:
	var mat := _shader_mat(FASSADE, Color(0.82, 0.80, 0.76))
	mat.set_shader_parameter("ziegel_anteil", 0.0)
	return mat


## AP132 (V41, Vorschlag Claude 2026-12-15): Hausreihen nach dem Vorbild deutscher Mittel- und Kleinstaedte, aus eigenem Wissen
## (keine Kartendaten): Haeuser stehen mit der Fassade an der Strasse auf einer gemeinsamen Bauflucht, im Stadtkern Wand an
## Wand (Blockrand), in Walbek mit Luecken, in Oberdorne als lockere Hoefe, in Seegrund als Einfamilienhaus-Zeile. Ein "Block"
## von zwei bis sechs Haeusern teilt Traufhoehe und Abstand zum Gehweg. Masse je Region aus weltkarte.flaechen.reihe.
var _reihe_cfg: Dictionary = {}  ## Region -> reihe-Block


func _reihen_strasse(s: Dictionary, je_farbe: Dictionary) -> void:
	if _reihe_cfg.is_empty():
		for fl in karte["flaechen"]:
			if fl.has("reihe"):
				_reihe_cfg[fl["id"]] = fl["reihe"]
	if s.get("bruecke", false) or s.get("belag", "") == "feldweg":
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261215 + hash(str(s["id"]))  # text-ok: Zufallskeim je Strasse
	var linie: Array = s["linie"]
	var halb := float(s["breite"]) * 0.5
	for seite: int in [-1, 1]:
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			var r := (b - a).normalized()
			var rechts := Vector2(-r.y, r.x)
			var bis := gebaeude_boxen.size()  # nur Haeuser davor zaehlen als Hindernis, die eigene Reihe darf Wand an Wand stehen
			var d := 8.0
			var rest := 0
			var blk_h := 0.0
			var blk_vor := 0.0
			while d < l - 8.0:
				var region := region_bei(a + r * d + rechts * seite * (halb + 10.0))
				if not _reihe_cfg.has(region):
					d += 12.0
					rest = 0
					continue
				var cfg: Dictionary = _reihe_cfg[region]
				if rest <= 0:
					rest = rng.randi_range(int(cfg["block"][0]), int(cfg["block"][1]))
					blk_h = rng.randf_range(float(cfg["hoehe"][0]), float(cfg["hoehe"][1]))
					blk_vor = rng.randf_range(float(cfg["vorgarten"][0]), float(cfg["vorgarten"][1]))
				rest -= 1
				var front := rng.randf_range(float(cfg["front"][0]), float(cfg["front"][1]))
				var tiefe := rng.randf_range(float(cfg["tiefe"][0]), float(cfg["tiefe"][1]))
				var h := clampf(blk_h + rng.randf_range(-0.7, 0.7), float(cfg["hoehe"][0]) - 1.0, float(cfg["hoehe"][1]) + 1.0)
				var luecke := rng.randf_range(float(cfg["luecke"][0]), float(cfg["luecke"][1]))
				var ausfall := rng.randf() < float(cfg["ausfall"])
				var farbe := Color.from_hsv(rng.randf_range(0.02, 0.12), rng.randf_range(0.15, 0.40), rng.randf_range(0.38, 0.62))
				var m := a + r * (d + front * 0.5) + rechts * seite * (halb + GEHWEG_BREITE + blk_vor + tiefe * 0.5)
				var ende := d + front
				d = ende + luecke
				if ende > l - 8.0:
					break
				if ausfall:
					continue
				var radius := maxf(front, tiefe) * 0.3
				if _im_wasser(m, maxf(front, tiefe) * 0.6) or _neben_strasse(m, front * 0.5 + 1.0) or not _frei_bis(m, radius, bis):
					continue
				_haus_eintragen(je_farbe, m, tiefe, front, h, atan2(r.x, r.y), "neubau" if s.get("neubau", false) else region, -rechts * seite, farbe)  # AP177


## Wie _frei, aber nur gegen die ersten `bis` Gebaeude (die der eigenen Reihe zaehlen nicht).
func _frei_bis(p: Vector2, radius: float, bis: int) -> bool:
	if _box_n > gebaeude_boxen.size():
		_box_raster.clear()
		_box_n = 0
	while _box_n < gebaeude_boxen.size():  # neue Eintraege nachziehen
		var g: Array = gebaeude_boxen[_box_n]
		var c := Vector2(g[0].x, g[0].z)
		var r: float = maxf(g[1].x, g[1].y) * 0.6
		for z in _zellen(c - Vector2(r, r), c + Vector2(r, r)):
			if not _box_raster.has(z):
				_box_raster[z] = []
			_box_raster[z].append(_box_n)
		_box_n += 1
	for z in _zellen(p - Vector2(radius, radius), p + Vector2(radius, radius)):
		for k in _box_raster.get(z, []):
			if k >= bis:
				continue
			var g: Array = gebaeude_boxen[k]
			var m: Vector3 = g[0]
			var gr: Vector2 = g[1]
			if p.distance_to(Vector2(m.x, m.z)) < radius + maxf(gr.x, gr.y) * 0.6:
				return false
	return true


## AP129e (V38, Vorschlag Claude): Fuellhaeuser nahe an einem Ort (Radius MESHY_HAUS_RADIUS) kommen aus Meshy, weiter weg bleibt die
## alte Kiste mit Dach. Flachdach: Mehrfamilienhaus; sonst Satteldach, Reihenhaus oder Fachwerk nach einem Hash der Lage.
const MESHY_HAUS_RADIUS := 2000.0
const MESHY_HAUS_SICHT := 800.0
const MESHY_HAUS_NAH := 80.0  ## AP130/AP154: Meshy-Haus nur bis hierher, danach die Kiste (Dreiecksbudget)
var _meshy_haeuser: Dictionary = {}  ## Datei -> [Lagen, Farben, Winkel]
const PUTZ_HAEUSER := ["haus_mehrfamilie", "haus_satteldach", "haus_fachwerk", "haus_altbau", "haus_eckladen",  # text-ok: Dateinamen
	"haus_mietshaus", "haus_siedlung", "haus_bungalow", "haus_bauernhaus", "haus_reihenhaus"]  # text-ok: Dateinamen
const BACKSTEIN := Color(0.66, 0.38, 0.28)  ## Fernform des Reihenhauses


## AP152: Putzfarbe eines Hauses aus weltkarte.putzfarben, fest nach der Lage.
func _putzfarbe(m: Vector2) -> Color:
	var farben: Array = karte.get("putzfarben", {}).get("farben", [])
	if farben.is_empty():
		return Color.WHITE
	var f: Array = farben[int(_hash(m, 43.0) * farben.size()) % farben.size()]
	return Color(float(f[0]), float(f[1]), float(f[2]))


func _meshy_haus_id(m: Vector2, h: float, region: String, siedlung: bool) -> String:
	if region in ["halle", "hinterhof", "lindhafen", "neubau"]:  # AP154/AP177: Hallen, Hinterhaeuser und Grossstadtbloecke bleiben Kisten
		return ""
	var nah := region in ["vorort", "dorf", "hof"]  # AP154: auch weit draussen echte Haeuser
	for id in ort_positionen:
		var q: Vector3 = ort_positionen[id]
		if Vector2(q.x, q.z).distance_squared_to(m) < MESHY_HAUS_RADIUS * MESHY_HAUS_RADIUS:
			nah = true
			break
	if not nah:
		return ""
	var id := _hausmodell(m, _dachform(m, h, region, siedlung), region, siedlung)
	return id if ResourceLoader.exists(MeshyForm.ORDNER + id + ".glb") else ""


## AP153: Hausmodell aus weltkarte.hausmodelle, fest nach der Lage; ohne Eintrag bleibt die Kiste.
func _hausmodell(m: Vector2, form: String, region: String, siedlung: bool) -> String:
	var cfg: Dictionary = karte.get("hausmodelle", {})
	var liste: Array = cfg.get("siedlung", [])
	if not siedlung:
		var je_region: Dictionary = cfg.get("flach" if form == "" else "dach", {})
		liste = je_region.get(region, je_region.get("standard", []))
	if liste.is_empty():
		return ""
	return str(liste[int(_hash(m, 41.0) * liste.size()) % liste.size()])


## Ein Haus der Fuellbebauung oder einer Siedlung eintragen: Freihaltung, Verdecker, Fassaden-Lage je Farbstufe und die
## Angaben fuer Dach, Sockel, Hecke und Einfahrt. Lokale X-Achse = Breite (quer zur Strasse), Z = Tiefe (entlang).
func _haus_eintragen(je_farbe: Dictionary, m: Vector2, br: float, tf: float, h: float, winkel: float, region: String,
		zur_strasse: Vector2, farbe: Color, siedlung: bool = false) -> void:
	gebaeude_boxen.append([Vector3(m.x, 0, m.y), Vector2(br, tf), winkel])
	# AP107: alle Haeuser in zwei MultiMeshes mit Instanzfarbe (vorher eins je Farbstufe, rund 20 mit Schatten);
	# Siedlungshaeuser getrennt, weil sie im Erdgeschoss keine Laeden haben
	var meshy_id := _meshy_haus_id(m, h, region, siedlung)
	var hm := h * float(karte.get("hausmodelle", {}).get("hoehe_faktor", {}).get(meshy_id, 1.0))  # Bungalow bleibt flach
	_verdecker.append([Vector3(m.x, 0, m.y), Vector3(br, hm, tf), winkel])  # Verdecker nie hoeher als das Haus
	if meshy_id != "":
		# AP129e: Haus aus Meshy statt Kiste mit Dach; Kollision und Freihaltung wie vorher, Details (Dach, Sockel) entfallen
		if not _meshy_haeuser.has(meshy_id):
			_meshy_haeuser[meshy_id] = [[], [], []]
		# AP132: Fassade (Modell-X) liegt entlang der Strasse, die Front (Modell -Z nach der Drehung um 180 Grad) zeigt zur Strasse
		var wm := atan2(-zur_strasse.x, -zur_strasse.y)
		var putz := _putzfarbe(m)
		if meshy_id == "haus_reihenhaus":  # Backstein, nur heller oder dunkler je Haus
			var v := 0.85 + _hash(m, 43.0) * 0.3
			putz = Color(BACKSTEIN.r * v, BACKSTEIN.g * v, BACKSTEIN.b * v)
		# AP153: schmale Modelle auf breiten Grundstuecken mehrfach nebeneinander statt in die Breite gezogen
		var soll := float(karte.get("hausmodelle", {}).get("hausbreite_m", {}).get(meshy_id, 0.0))
		var teile := maxi(1, roundi(tf / soll)) if soll > 0.0 else 1
		var basis := Basis(Vector3.UP, wm)
		for i in teile:
			var q := Vector3(m.x, hm * 0.5, m.y) + basis.x * ((i + 0.5) / float(teile) - 0.5) * tf
			_meshy_haeuser[meshy_id][0].append(Transform3D(basis.scaled_local(Vector3(tf / teile, hm, br)), q))
			_meshy_haeuser[meshy_id][1].append(putz if i == 0 else _putzfarbe(m + Vector2(i * 31.0, 0)))
			_meshy_haeuser[meshy_id][2].append(wm)
		_haus_details.append({"m": m, "br": br, "tf": tf, "h": h, "winkel": winkel, "region": region,
			"zur_strasse": zur_strasse, "farbe": farbe, "siedlung": siedlung, "meshy": true})
		return
	if region in ["lindhafen", "neubau"]:  # AP177: hellere Putzfarben, sonst wirkt die Grossstadt wie ein einziger Backsteinblock
		farbe = farbe.lerp(_putzfarbe(m), 0.6)
	var stufe := 1 if siedlung else 0
	if region == "neubau":
		stufe = 4
	elif region == "lindhafen" or (region == "hinterhof" and region_bei(m) == "lindhafen"):  # AP177: je Stadtteil ein
		stufe = 2  # eigenes MultiMesh, sonst zeichnet jeder Blick (und Schatten) die ganze Grossstadt mit
	elif region == "hinterhof":
		stufe = 3
	if not je_farbe.has(stufe):
		je_farbe[stufe] = {"farbe": Color.WHITE, "lagen": [], "wohnen": siedlung}
	# scaled_local: Masse entlang der Hausachsen (scaled() skaliert entlang der Weltachsen; gedrehte Haeuser
	# hatten vertauschte Breite und Tiefe, die Kollision passte nicht zur Optik), Korrektur AP75
	je_farbe[stufe]["lagen"].append([Transform3D(Basis(Vector3.UP, winkel).scaled_local(Vector3(br, h, tf)), Vector3(m.x, h * 0.5, m.y)), Vector3(br, h, tf), winkel, Vector3(m.x, h * 0.5, m.y), farbe])
	_haus_details.append({"m": m, "br": br, "tf": tf, "h": h, "winkel": winkel, "region": region,
		"zur_strasse": zur_strasse, "farbe": farbe, "siedlung": siedlung})


const NEBEN_SICHT := 700.0  ## AP174: Garagen und Schuppen sieht man nur bis hier
const NEBEN_FARBEN := [Color(0.52, 0.27, 0.21), Color(0.62, 0.34, 0.25), Color(0.78, 0.76, 0.71), Color(0.55, 0.56, 0.57),
	Color(0.44, 0.33, 0.24), Color(0.36, 0.22, 0.18)]  ## Klinker, Putz, Blech, Holz


## AP154 (V73): Haeuser mit Lage, Groesse und Drehung nach echten Grundrissen (daten/werlte_haeuser.json). Was auf
## einer Strasse, im Wasser oder auf einem Ort des Spiels laege, faellt weg; untereinander gilt der Grundriss.
func _echte_haeuser(je_farbe: Dictionary, haeuser: Array) -> void:
	var bis := gebaeude_boxen.size()
	var zahl := 0
	var neben: Array = []  # AP174: Garagen und Schuppen
	var neben_farben: Array = []
	var mitte := Vector2(karte["stadtnetz"]["bezug_spiel"][0], karte["stadtnetz"]["bezug_spiel"][1])
	for e in haeuser:
		var m := Vector2(e[0], e[1])
		var front := float(e[2])
		var tiefe := float(e[3])
		var zur := Vector2(e[4], e[5]).normalized()
		var klein := minf(front, tiefe) * 0.4
		if _im_wasser(m, klein) or _ragt_auf_strasse(m, zur, front, tiefe) or not _frei_bis(m, klein, bis):
			continue
		var z := _hash(m, 51.0)
		if int(e[7]) == 2:
			var hn := clampf(float(e[6]), 2.2, 4.2) if float(e[6]) > 0.0 else 2.4 + z * 0.8
			var lage := Transform3D(Basis(Vector3.UP, atan2(-zur.y, zur.x)).scaled_local(Vector3(tiefe, hn, front)), Vector3(m.x, hn * 0.5, m.y))
			gebaeude_boxen.append([Vector3(m.x, 0, m.y), Vector2(tiefe, front), atan2(-zur.y, zur.x)])
			neben.append(lage)
			neben_farben.append(NEBEN_FARBEN[int(_hash(m, 54.0) * NEBEN_FARBEN.size()) % NEBEN_FARBEN.size()])
			continue
		var innen := m.distance_to(mitte) < 450.0
		var h := float(e[6])
		var region := "vorort" if m.distance_to(mitte) < 1400.0 else "dorf"
		var farbe := Color.from_hsv(0.02 + z * 0.1, 0.15 + _hash(m, 52.0) * 0.25, 0.38 + _hash(m, 53.0) * 0.24)
		if int(e[7]) == 1:
			region = "halle"
			h = minf(h, 9.0) if h > 0.0 else 4.5 + z * 2.0
			farbe = Color.from_hsv(0.08 + z * 0.5, 0.04 + _hash(m, 52.0) * 0.08, 0.55 + _hash(m, 53.0) * 0.25)
		elif front * tiefe > 260.0 and region == "dorf":
			region = "hof"
		if h <= 0.0:
			h = (7.5 if innen else 5.8) + z * 2.4
		_haus_eintragen(je_farbe, m, tiefe, front, clampf(h, 4.0, 14.0), atan2(-zur.y, zur.x), region, zur, farbe)
		_haus_details.back()["echt"] = true  # AP155: bekommt einen Garten (WeltGaerten)
		zahl += 1
	statistik["echte_haeuser"] = zahl
	statistik["nebengebaeude"] = neben.size()
	if not neben.is_empty():
		for l: Transform3D in neben:
			_box_kollision(l.origin, l.basis.get_scale(), l.basis.get_euler().y)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.9
		_kacheln("Nebengebaeude", WeltRequisiten.nebengebaeude(), neben, neben_farben, mat, NEBEN_SICHT)  # text-ok: Knotenname


const HOCHHAUS_SHADER := preload("res://shader/hochhaus.gdshader")
const TURM_SOCKEL_M := 8.0
var _turm_aufbauten: Array = []  ## [Transform3D, Color]: Technik und Antennen, baut _hausdetails mit


## AP177 (V95): Hochhaeuser in den Stadtkernen (weltkarte.hochhaeuser). Kandidaten auf einem Raster, zur Mitte hin
## zuerst. AP178: was frei steht, bekommt eine verglaste Halle mit Vordach und eine von vier Formen (Stufenturm, Turm
## mit gefasten Ecken und Kranz, Rundturm, Doppelscheibe), Dachtechnik und teils eine Antenne. Drei MultiMeshes
## (Quader, Fase, Rund) mit einem Material, man sieht sie von weitem.
func _hochhaeuser() -> void:
	var cfg: Dictionary = karte.get("hochhaeuser", {})
	if cfg.is_empty():
		return
	var lagen := {"quader": [], "fase": [], "rund": []}
	var toene := {"quader": [], "fase": [], "rund": []}
	var bau := func(form: String, mass: Vector3, fuss: Vector3, farbe: Color) -> void:
		lagen[form].append(Transform3D(Basis().scaled_local(mass), fuss + Vector3(0, mass.y * 0.5, 0)))
		toene[form].append(farbe)
	var gf: Array = cfg["grundflaeche"]
	var zahl := 0
	for g in cfg["gebiete"]:
		var mitte := Vector2(g["mitte"][0], g["mitte"][1])
		var radius := float(g["radius_m"])
		var kandidaten: Array = []
		var n := int(radius / 20.0)
		for ix in range(-n, n + 1):
			for iz in range(-n, n + 1):
				var p := mitte + Vector2(ix, iz) * 20.0
				p += Vector2(_hash(p, 61.0) - 0.5, _hash(p, 62.0) - 0.5) * 14.0
				if p.distance_to(mitte) <= radius:
					kandidaten.append([p.distance_to(mitte) + _hash(p, 63.0) * 260.0, p])
		kandidaten.sort_custom(func(a, b): return a[0] < b[0])
		var hier := 0
		for k in kandidaten:
			if hier >= int(g["anzahl"]):
				break
			var p: Vector2 = k[1]
			var br := lerpf(float(gf[0]), float(gf[1]), _hash(p, 64.0))
			var tf := lerpf(float(gf[0]), float(gf[1]), _hash(p, 65.0))
			var platz := maxf(br, tf) + 6.0
			if region_bei(p) != str(g["region"]) or _im_wasser(p, platz * 0.7) or _neben_strasse(p, platz * 0.75) or not _frei(p, platz * 0.55):
				continue
			var spanne: Array = g["hoehe_kern"] if p.distance_to(mitte) < float(g["kern_m"]) else g["hoehe_rand"]
			var h := lerpf(float(spanne[0]), float(spanne[1]), _hash(p, 66.0))
			var ist_glas := _hash(p, 67.0) < float(cfg["glasanteil"])
			var farben: Array = cfg["glasfarben"] if ist_glas else cfg["betonfarben"]
			var c: Array = farben[int(_hash(p, 68.0) * farben.size()) % farben.size()]
			# Alpha waehlt die Fassadenart im Shader: 0, 0,25, 0,5 Glas, 0,75 Stein
			var farbe := Color(c[0], c[1], c[2], float(int(_hash(p, 69.0) * 3.0) % 3) * 0.25 if ist_glas else 0.75)
			var ort := Vector3(p.x, 0, p.y)
			var stein := Color(0.66, 0.63, 0.58, 0.75)
			bau.call("quader", Vector3(br + 6.0, TURM_SOCKEL_M, tf + 6.0), ort, stein)
			bau.call("quader", Vector3(br + 9.0, 0.35, tf + 9.0), ort + Vector3(0, 4.6, 0), Color(0.20, 0.21, 0.23, 0.75))  # Vordach
			var oben := h
			var typ := int(_hash(p, 71.0) * 4.0) % 4
			match typ:
				0:  # Stufenturm
					bau.call("quader", Vector3(br, h * 0.55, tf), ort, farbe)
					bau.call("quader", Vector3(br * 0.82, h * 0.26, tf * 0.82), ort + Vector3(0, h * 0.55, 0), farbe)
					bau.call("quader", Vector3(br * 0.62, h * 0.19, tf * 0.62), ort + Vector3(0, h * 0.81, 0), farbe)
				1:  # gefaste Ecken mit ueberstehendem Kranz
					bau.call("fase", Vector3(br, h, tf), ort, farbe)
					bau.call("fase", Vector3(br * 1.07, 1.3, tf * 1.07), ort + Vector3(0, h - 6.0, 0), farbe)
					oben = h * 1.09
					bau.call("fase", Vector3(br * 0.68, h * 0.09, tf * 0.68), ort + Vector3(0, h, 0), farbe)
				2:  # Rundturm mit Deckel
					var d := minf(br, tf) * 1.08
					bau.call("rund", Vector3(d, h, d), ort, farbe)
					bau.call("rund", Vector3(d * 1.08, 1.0, d * 1.08), ort + Vector3(0, h - 4.5, 0), farbe)
					oben = h + 4.0
					bau.call("rund", Vector3(d * 0.7, 4.0, d * 0.7), ort + Vector3(0, h, 0), farbe)
				_:  # Doppelscheibe mit Kern dazwischen
					bau.call("quader", Vector3(br * 0.46, h, tf), ort + Vector3(-br * 0.27, 0, 0), farbe)
					bau.call("quader", Vector3(br * 0.46, h * 0.82, tf * 0.88), ort + Vector3(br * 0.27, 0, 0), farbe)
					bau.call("quader", Vector3(br * 0.14, h + 4.0, tf * 0.5), ort, Color(0.62, 0.62, 0.62, 0.75))
					oben = h + 4.0
			var technik := Vector3(br * 0.24, 2.6, tf * 0.24)
			var dach := ort + Vector3(-br * 0.27 if typ == 3 else 0.0, h if typ == 3 else oben, 0)
			_turm_aufbauten.append([Transform3D(Basis().scaled_local(technik), dach + Vector3(0, technik.y * 0.5, 0)), Color(0.48, 0.49, 0.51)])
			if _hash(p, 70.0) < 0.45:
				_turm_aufbauten.append([Transform3D(Basis().scaled_local(Vector3(0.5, 18.0, 0.5)), dach + Vector3(0, 9.0, 0)), Color(0.75, 0.22, 0.18)])
				_turm_aufbauten.append([Transform3D(Basis().scaled_local(Vector3(0.18, 9.0, 0.18)), dach + Vector3(0, 22.0, 0)), Color(0.85, 0.85, 0.86)])
			gebaeude_boxen.append([ort, Vector2(br + 6.0, tf + 6.0), 0.0])
			var deck := Vector3(br * 0.7, h * 0.8, tf * 0.7) if typ >= 2 else Vector3(br * 0.9, h * (0.55 if typ == 0 else 0.95), tf * 0.9)
			if typ == 2:  # der Rundturm ist nur so breit wie die kurze Seite, sonst verdeckte er zu viel
				var rund := minf(br, tf) * 0.7
				deck = Vector3(rund, h * 0.8, rund)
			_verdecker.append([ort, deck, 0.0])
			_box_kollision(ort + Vector3(0, h * 0.5, 0), Vector3(br, h, tf), 0.0)
			_box_kollision(ort + Vector3(0, TURM_SOCKEL_M * 0.5, 0), Vector3(br + 6.0, TURM_SOCKEL_M, tf + 6.0), 0.0)
			hier += 1
		zahl += hier
	var wuerfel := BoxMesh.new()
	wuerfel.size = Vector3.ONE
	var mat := ShaderMaterial.new()
	mat.shader = HOCHHAUS_SHADER
	for satz_name in ["turm_a", "turm_b"]:  # AP178: Foto-Fassaden fuer Lamellen- und Steintuerme
		var s := Texturen.satz(satz_name)
		if not s.is_empty():
			mat.set_shader_parameter("mit_%s" % satz_name, 1.0)  # text-ok: Uniform-Name
			mat.set_shader_parameter("tex_%s" % satz_name, s["farbe"])  # text-ok: Uniform-Name
			mat.set_shader_parameter("tex_%s_rau" % satz_name, s["rau"])  # text-ok: Uniform-Name
	_mm_global("Hochhaus_Quader", wuerfel, lagen["quader"], toene["quader"], mat)  # text-ok: Knotenname
	_mm_global("Hochhaus_Fase", WeltRequisiten.turm_fase(), lagen["fase"], toene["fase"], mat)  # text-ok: Knotenname
	_mm_global("Hochhaus_Rund", WeltRequisiten.turm_rund(), lagen["rund"], toene["rund"], mat)  # text-ok: Knotenname
	statistik["hochhaeuser"] = zahl
	statistik["gebaeude"] += zahl


## AP177: Hinterhaeuser hinter der Strassenfront der Stadtteile (weltkarte.hinterhaeuser), nur auf freien Flaechen.
func _hinterhaeuser(je_farbe: Dictionary) -> void:
	var cfg: Dictionary = karte.get("hinterhaeuser", {})
	if cfg.is_empty():
		return
	var regionen: Array = cfg["regionen"]
	var zahl := 0
	for s in karte["strassen"]:
		if s.get("netz", false) or s.get("bruecke", false) or s.get("belag", "") in ["feldweg", "landstrasse"]:
			continue
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			var r := (b - a) / maxf(l, 0.001)
			var d := 20.0
			while d < l - 20.0:
				for seite: float in [-1.0, 1.0]:
					var n := Vector2(-r.y, r.x) * seite
					var p := a + r * d
					var br := lerpf(float(cfg["breite"][0]), float(cfg["breite"][1]), _hash(p + n, 71.0))
					var tf := lerpf(float(cfg["tiefe"][0]), float(cfg["tiefe"][1]), _hash(p + n, 72.0))
					var m := p + n * (float(s["breite"]) * 0.5 + float(cfg["ruecksprung_m"]) + tf * 0.5)
					var radius := maxf(br, tf) * 0.55
					if not regionen.has(region_bei(m)) or _im_wasser(m, radius) or _neben_strasse(m, radius + 3.0) or not _frei(m, radius):
						continue
					var farbe := Color.from_hsv(0.02 + _hash(m, 73.0) * 0.1, 0.15 + _hash(m, 74.0) * 0.25, 0.4 + _hash(m, 75.0) * 0.22)
					var h := lerpf(float(cfg["hoehe"][0]), float(cfg["hoehe"][1]), _hash(m, 76.0))
					_haus_eintragen(je_farbe, m, tf, br, h, atan2(r.x, r.y), "hinterhof", -n, farbe)
					zahl += 1
				d += float(cfg["abstand_m"])
	statistik["hinterhaeuser"] = zahl


## Liegt irgendein Rand des Grundrisses auf einer Fahrbahn? Probepunkte hoechstens 6 m auseinander.
func _ragt_auf_strasse(m: Vector2, zur: Vector2, front: float, tiefe: float) -> bool:
	var quer := Vector2(-zur.y, zur.x)
	var nx := ceili(front / 6.0)
	var nz := ceili(tiefe / 6.0)
	for i in nx + 1:
		for j in nz + 1:
			var p := m + quer * front * (float(i) / nx - 0.5) * 0.95 + zur * tiefe * (float(j) / nz - 0.5) * 0.95
			if _neben_strasse(p, 0.3):
				return true
	return false


## Siedlungen (AP104; Vorschlag Claude 2026-12-03): Wohnwege, die senkrecht von den Ortsstrassen abgehen, mit Haeusern
## auf beiden Seiten und einem Wendehammer am Ende. Kandidaten alle 23 m an jeder Strasse, gemischt nach einem Hash der
## Lage, damit die Wege sich ueber die Region verteilen; Masse und Hoechstzahl je Region aus weltkarte.siedlungen.
## Ein Weg entsteht nur, wenn er frei von Wasser, Strassen und Gebaeuden ist und mindestens vier Haeuser Platz haben.
var wohnwege: Array = []  ## [Vector2 Anfang (Strassenrand), Vector2 Richtung, Laenge, Region, Breite]
var siedlung_lampen: Array = []  ## Lagen der Laternen an den Wohnwegen (Ortsbild baut sie)


func _siedlungen(je_farbe: Dictionary) -> void:
	var cfg: Dictionary = karte.get("siedlungen", {})
	if cfg.is_empty():
		return
	var regionen: Dictionary = cfg["regionen"]
	var weg_b := float(cfg["wohnweg_breite"])
	var kandidaten: Array = []
	for s in karte["strassen"]:
		if s.get("netz", false) or s.get("bruecke", false) or s.get("belag", "") in ["feldweg", "landstrasse"]:
			continue
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			var r := (b - a) / maxf(l, 0.001)
			var d := 30.0
			while d < l - 30.0:
				for seite: float in [-1.0, 1.0]:
					var n := Vector2(-r.y, r.x) * seite
					var p := a + r * d + n * float(s["breite"]) * 0.5
					var region := region_bei(p + n * 30.0)
					if regionen.has(region):
						kandidaten.append([_hash(p, 40.0), p, n, region])
				d += 23.0
	kandidaten.sort_custom(func(x, y): return x[0] < y[0])
	var zahl := {}
	var haeuser := 0
	for k in kandidaten:
		var region: String = k[3]
		var rc: Dictionary = regionen[region]
		if int(zahl.get(region, 0)) >= int(rc["wege"]):
			continue
		var plan := _siedlung_planen(k[1], k[2], region, rc, cfg)
		if plan.is_empty():
			continue
		zahl[region] = int(zahl.get(region, 0)) + 1
		var anfang: Vector2 = k[1]
		var n: Vector2 = k[2]
		var laenge: float = plan["laenge"]
		var winkel_weg := atan2(n.x, n.y)
		# Wegband und Wendehammer freihalten (kurze Stuecke, damit _frei nicht weit um den Weg herum sperrt)
		var t := 0.0
		while t <= laenge:
			var q := anfang + n * t
			gebaeude_boxen.append([Vector3(q.x, 0, q.y), Vector2(weg_b, 6.0), winkel_weg])
			t += 6.0
		var ende := anfang + n * laenge
		gebaeude_boxen.append([Vector3(ende.x, 0, ende.y), Vector2(14.0, 14.0), winkel_weg])
		wohnwege.append([anfang, n, laenge, region, weg_b])
		for hs in plan["haeuser"]:
			_haus_eintragen(je_farbe, hs[0], hs[1], hs[2], hs[3], winkel_weg, region, hs[4], hs[5], true)
			haeuser += 1
		# Laternen alle 28 m im Wechsel links und rechts, Ausleger zum Weg (-Z)
		var quer := Vector2(-n.y, n.x)
		var j := 0
		var lt := 10.0
		while lt < laenge - 4.0:
			var sl := 1.0 if j % 2 == 0 else -1.0
			var lq := anfang + n * lt + quer * sl * (weg_b * 0.5 + 0.7)
			var zum_weg := -quer * sl
			siedlung_lampen.append(Transform3D(Basis(Vector3.UP, atan2(-zum_weg.x, -zum_weg.y)), Vector3(lq.x, 0, lq.y)))
			lt += 28.0
			j += 1
	statistik["siedlungen"] = {"wege": wohnwege.size(), "haeuser": haeuser, "je_region": zahl}


## Plan fuer einen Wohnweg ab `anfang` (Strassenrand) in Richtung `n`: Laenge und Haeuser [Mitte, Breite, Tiefe, Hoehe,
## zum Weg, Farbe], oder {} wenn der Weg nicht passt. Alles aus Hashes der Lage, der Weltzufall bleibt unberuehrt.
func _siedlung_planen(anfang: Vector2, n: Vector2, region: String, rc: Dictionary, cfg: Dictionary) -> Dictionary:
	var weg_b := float(cfg["wohnweg_breite"])
	var vorgarten := float(cfg["vorgarten"])
	var laenge := lerpf(float(cfg["laenge"][0]), float(cfg["laenge"][1]), _hash(anfang, 41.0))
	var s := 6.0
	while s <= laenge + 8.0:
		var q := anfang + n * s
		if _im_wasser(q, 12.0) or region_bei(q) != region or not _frei(q, 7.0):
			return {}
		if s > 12.0 and _neben_strasse(q, weg_b * 0.5 + 6.0):
			return {}
		s += 6.0
	var quer := Vector2(-n.y, n.x)
	var haeuser: Array = []
	var t := 14.0
	while t <= laenge - 10.0:
		for seite: float in [-1.0, 1.0]:
			var schluessel := anfang + n * t + quer * seite * 3.0
			var br := lerpf(float(rc["breite"][0]), float(rc["breite"][1]), _hash(schluessel, 42.0))
			var tf := lerpf(float(rc["tiefe"][0]), float(rc["tiefe"][1]), _hash(schluessel, 43.0))
			var h := lerpf(float(rc["hoehe"][0]), float(rc["hoehe"][1]), _hash(schluessel, 44.0))
			var m := anfang + n * t + quer * seite * (weg_b * 0.5 + vorgarten + br * 0.5)
			var radius := maxf(br, tf) * 0.6
			if _im_wasser(m, radius) or region_bei(m) != region or _neben_strasse(m, maxf(br, tf) * 0.5 + 3.0) or not _frei(m, radius):
				continue
			var farbe := Color.from_hsv(0.03 + _hash(schluessel, 45.0) * 0.10, 0.12 + _hash(schluessel, 46.0) * 0.26,
				0.46 + _hash(schluessel, 47.0) * 0.22)
			haeuser.append([m, br, tf, h, -quer * seite, farbe])
		t += float(rc["abstand"])
	if haeuser.size() < 4:
		return {}
	return {"laenge": laenge, "haeuser": haeuser}


## Hausdetails (Kap. 05b Runde 2, AP65; Vorschlag Claude 2026-12-01): Satteldach auf Wohnhaeusern in Seegrund,
## Oberdorne und teils Walbek, Attika mit Dachaufbauten in Mitte und Lindhafen, Sockel an jedem Haus, Hecke vor den
## Villen in Seegrund. Abwechslung aus einem Hash der Lage, nicht aus dem Weltzufall: Baeume und Haeuser bleiben, wo sie
## waren. Je Art ein MultiMesh in Kacheln.
var _haus_details: Array = []
var _parkplaetze: Array = []  ## [Vector2, Winkel (Nase zur Strasse), Region]
const PARK_REGIONEN := ["seegrund", "walbek", "oberdorne", "grauthal_mitte"]
## Welche Klassen wo in der Einfahrt stehen (Weltbibel 01 §3: Nachfrage je Region); Gestaltung, keine Spielzahl.
const PARK_TYPEN := {"seegrund": ["oberklasse", "cabrio_roadster", "suv_gelaendewagen", "obere_mittelklasse"],
	"walbek": ["kleinwagen", "kleinstwagen", "transporter", "kompaktklasse"],
	"oberdorne": ["suv_gelaendewagen", "mittelklasse", "kleinwagen", "transporter"],
	"grauthal_mitte": ["kompaktklasse", "mittelklasse", "kleinstwagen", "oberklasse"]}
const PARK_FARBEN := ["silber", "schwarz", "weiss", "dunkelblau", "rot", "grau", "gruen", "blau"]
const PARK_HOECHSTENS := 120  # AP83: dazu Stellflaechen an Nordkranz und Auktionshalle
const PARK_SCHMUTZ := 0.25  # Grundwerte der parkenden Vorbilder; AP114 verschiebt sie je Kopie
const PARK_GLANZ := 0.55
## Ziegelrot, Altrot, Anthrazit, Braun, Schiefergrau (AP103: dazu Schiefer fuer Mansarden und Villen)
const DACHFARBEN := [Color(0.50, 0.24, 0.17), Color(0.42, 0.20, 0.15), Color(0.26, 0.26, 0.28), Color(0.36, 0.30, 0.26),
	Color(0.30, 0.32, 0.36), Color(0.55, 0.30, 0.20)]
## AP177: Trapezblech auf Hallen: Grau, Anthrazit, Moosgruen, Rostrot, Hellgrau
const BLECHFARBEN := [Color(0.46, 0.48, 0.50), Color(0.24, 0.25, 0.28), Color(0.28, 0.36, 0.30), Color(0.48, 0.25, 0.18),
	Color(0.64, 0.65, 0.66)]
## AP178: Markisenstoffe: Rot, Gruen, Blau, Creme, Senf
const MARKISEN := [Color(0.66, 0.14, 0.12), Color(0.12, 0.34, 0.22), Color(0.12, 0.24, 0.45), Color(0.88, 0.83, 0.68),
	Color(0.80, 0.58, 0.16)]
## Dachhoehe als Anteil der kurzen Hausseite je Form (Gestaltung, keine Spielzahl)
const DACHHOEHE := {"sattel": 0.38, "walm": 0.40, "mansard": 0.52}


static func _hash(p: Vector2, k: float) -> float:
	return fposmod(sin(p.x * 12.9898 + p.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


## Dachform je Haus (AP103; Vorschlag Claude 2026-12-03) aus einem Hash der Lage: Seegrund Sattel, Walm und Mansarde
## (Villen), Oberdorne Sattel und Walm (Hoefe), Walbek niedrige Haeuser mit Satteldach, Mitte Mansarde auf Teilen der
## Gruenderzeitbloecke, Siedlungen Sattel und Walm mit einzelnen Mansarden. "" = Flachdach (Attika oder Sheddach).
func _dachform(m: Vector2, h: float, region: String, siedlung: bool) -> String:
	var z := _hash(m, 1.0)
	if region == "halle":  # AP154
		return ""
	if region == "hinterhof":  # AP177
		return "sattel" if z < 0.65 else ""
	if region in ["vorort", "dorf", "hof"]:
		return "sattel"
	if siedlung:
		return "sattel" if z < 0.45 else ("walm" if z < 0.82 else "mansard")
	match region:
		"seegrund":
			return "sattel" if z < 0.35 else ("walm" if z < 0.68 else "mansard")
		"oberdorne":
			return "sattel" if z < 0.62 else "walm"
		"walbek":
			return "sattel" if h < 9.0 and z < 0.5 else ""
		"grauthal_mitte":
			return "mansard" if h < 16.0 and z < 0.55 else ""
	return ""


func _hausdetails() -> void:
	var daecher := {"sattel": [], "walm": [], "mansard": []}
	var daecher_farben := {"sattel": [], "walm": [], "mansard": []}
	var gauben: Array = []
	var gauben_farben: Array = []
	var gauben_dachfarben: Array = []
	var attika: Array = []
	var attika_farben: Array = []
	var aufbau: Array = []
	var sockel: Array = []
	var sockel_farben: Array = []
	var hecke: Array = []
	var hecke_farben: Array = []
	var shed: Array = []
	var shed_farben: Array = []
	var schornsteine: Array = []
	var aufbau_f: Array = []
	var dachzeug: Array = []  # AP177: Solarfelder und Lichtkuppeln, nur aus der Naehe
	var dachzeug_f: Array = []
	for d in _haus_details:
		var m: Vector2 = d["m"]
		var br: float = d["br"]
		var tf: float = d["tf"]
		var h: float = d["h"]
		var basis := Basis(Vector3.UP, float(d["winkel"]))
		var region: String = d["region"]
		var farbe: Color = d["farbe"]
		var meshy: bool = d.get("meshy", false)
		if not meshy:
			sockel.append(Transform3D(basis.scaled_local(Vector3(br + 0.12, 0.8, tf + 0.12)), Vector3(m.x, 0.4, m.y)))
			sockel_farben.append(farbe.darkened(0.45))
		var form := _dachform(m, h, region, bool(d.get("siedlung", false)))
		if meshy:
			pass  # Meshy-Haus bringt Dach und Sockel mit
		elif form != "":
			# AP103: First entlang der langen Seite; Dachhoehe je Form (Mansarde steiler und hoeher)
			var lang := maxf(br, tf)
			var kurz := minf(br, tf)
			var dreh := basis if br >= tf else basis * Basis(Vector3.UP, PI * 0.5)
			var dachhoehe: float = minf(kurz * float(DACHHOEHE[form]), 6.0)  # breite Bloecke: Dach nicht hoeher als 6 m
			var lage := Transform3D(dreh.scaled_local(Vector3(lang + 0.8, dachhoehe, kurz + 0.8)), Vector3(m.x, h, m.y))
			var dfarbe: Color = DACHFARBEN[int(_hash(m, 2.0) * DACHFARBEN.size()) % DACHFARBEN.size()]
			daecher[form].append(lage)
			daecher_farben[form].append(dfarbe)
			if form in ["sattel", "mansard"] and lang >= 8.0 and region != "hinterhof":  # AP177: Hinterhaeuser ohne Gauben
				# Gauben auf beiden Langseiten: beim Satteldach auf einem Drittel der Flaeche, bei der Mansarde auf dem
				# steilen Unterteil; Fuss knapp unter der Dachflaeche, der Rest steckt im Dach
				# Gaube 1,6 m tief, in der Tiefe 1,6-fach gestreckt, damit ihr First auch auf flacheren Daechern im Dach endet
				var halb := (kurz + 0.8) * 0.5
				var vorn := halb * (0.7 if form == "sattel" else 0.86)  # Fensterwand
				var y_vorn: float = h + (dachhoehe * (1.0 - vorn / halb) if form == "sattel" else dachhoehe * 0.65 * (halb - vorn) / (halb * 0.4))
				var groesse := clampf(kurz / 9.0, 0.75, 1.25)
				var tiefe := groesse * 1.6
				var anzahl := clampi(int(lang / 5.0), 1, 3)
				for seite in [-1.0, 1.0]:
					if _hash(m, 31.0 + seite) < 0.25:
						continue  # manche Seite ohne Gaube
					for k in anzahl:
						var x := (float(k) - (anzahl - 1) * 0.5) * (lang / maxf(anzahl, 1)) * 0.8
						var g_basis := dreh * (Basis() if seite < 0.0 else Basis(Vector3.UP, PI))
						var p := Vector3(m.x, y_vorn - 0.08, m.y) + dreh * Vector3(x, 0, seite * (vorn - 0.6 * tiefe))
						gauben.append(Transform3D(g_basis.scaled_local(Vector3(groesse, groesse, tiefe)), p))
						gauben_farben.append(Color.WHITE)
						gauben_dachfarben.append(dfarbe)
			if region != "hinterhof" and _hash(m, 23.0) < (0.6 if region == "oberdorne" else 0.4):
				var oben := Vector3(m.x, h + dachhoehe * 0.62, m.y) + dreh * Vector3(lang * 0.22, 0, (kurz + 0.8) * 0.12)
				schornsteine.append(Transform3D(dreh, oben))
		elif region == "halle" and minf(br, tf) <= 30.0:
			# AP177: Blechdach mit flacher Neigung statt grauer Platte
			var lang_h := maxf(br, tf)
			var kurz_h := minf(br, tf)
			var dreh_h := basis if br >= tf else basis * Basis(Vector3.UP, PI * 0.5)
			daecher["sattel"].append(Transform3D(dreh_h.scaled_local(Vector3(lang_h + 0.6, clampf(kurz_h * 0.14, 0.8, 3.0), kurz_h + 0.6)), Vector3(m.x, h, m.y)))
			daecher_farben["sattel"].append(BLECHFARBEN[int(_hash(m, 81.0) * BLECHFARBEN.size()) % BLECHFARBEN.size()])
		elif region == "walbek" and _hash(m, 14.0) < 0.55:
			# alte Drahtzieherei: Sheddach mit Glasflaechen (Nr. 38)
			shed.append(Transform3D(basis.scaled_local(Vector3(br, 2.4, tf)), Vector3(m.x, h, m.y)))
			shed_farben.append(Color(0.80, 0.80, 0.78).lerp(farbe, 0.2))
		else:
			attika.append(Transform3D(basis.scaled_local(Vector3(br + 0.3, 0.6, tf + 0.3)), Vector3(m.x, h + 0.3, m.y)))
			attika_farben.append(Color(0.30, 0.30, 0.32).lerp(farbe, 0.25))
			for k in int(_hash(m, 3.0) * 3.0):  # Lueftung und Technik auf dem Flachdach
				var off := Vector3((_hash(m, 4.0 + k) - 0.5) * br * 0.6, 0, (_hash(m, 7.0 + k) - 0.5) * tf * 0.6)
				var g := Vector3(1.2 + _hash(m, 9.0 + k) * 2.0, 1.0 + _hash(m, 11.0 + k), 1.2 + _hash(m, 13.0 + k) * 1.5)
				aufbau.append(Transform3D(basis.scaled_local(g), Vector3(m.x, h + g.y * 0.5, m.y) + basis * off))
				aufbau_f.append(Color(0.55, 0.56, 0.57))
			if br >= 9.0 and tf >= 9.0:  # AP177: Treppenaufgang, Solarreihen oder Lichtkuppeln
				if h > 9.0 and _hash(m, 82.0) < 0.6:
					aufbau.append(Transform3D(basis.scaled_local(Vector3(2.6, 2.6, 3.2)), Vector3(m.x, h + 1.3, m.y) + basis * Vector3(br * 0.28, 0, -tf * 0.28)))
					aufbau_f.append(farbe.darkened(0.15))
				var wahl := _hash(m, 83.0)
				if wahl < 0.65:
					var solar := wahl < 0.35
					for k in clampi(int(tf / 5.0), 1, 4):
						var z_ort := (float(k) - (clampi(int(tf / 5.0), 1, 4) - 1) * 0.5) * 3.4
						var mass := Vector3(br * 0.6, 0.25, 1.9) if solar else Vector3(1.5, 0.45, 1.5)
						dachzeug.append(Transform3D(basis.scaled_local(mass), Vector3(m.x, h + 0.75, m.y) + basis * Vector3(-br * 0.08, 0, z_ort)))
						dachzeug_f.append(Color(0.10, 0.14, 0.28) if solar else Color(0.78, 0.86, 0.92))
		if region in ["lindhafen", "neubau"] and h >= 9.0:
			# AP178: Markisen ueber den Schaufenstern an der Strassenseite, je Laden zwei Fensterachsen
			var zur: Vector2 = d["zur_strasse"]
			var lang_m := Vector2(-zur.y, zur.x)
			var wand: Vector2 = m + zur * br * 0.5
			var dreh_m := Basis.looking_at(Vector3(zur.x, 0, zur.y), Vector3.UP) * Basis(Vector3.RIGHT, -0.4)
			var laeden := int(tf / 6.8)
			for k in laeden:
				var wahl_m := _hash(m, 90.0 + k)
				if wahl_m < 0.55:
					var ort_m: Vector2 = wand + lang_m * ((float(k) - (laeden - 1) * 0.5) * 6.8) + zur * 0.55
					dachzeug.append(Transform3D(dreh_m.scaled_local(Vector3(5.2, 0.1, 1.25)), Vector3(ort_m.x, 2.55, ort_m.y)))
					dachzeug_f.append(MARKISEN[int(wahl_m * 31.0) % MARKISEN.size()])
		if region in PARK_REGIONEN and _hash(m, 21.0) < 0.45:
			# Auto in der Einfahrt neben dem Haus, Nase zur Strasse
			var zs: Vector2 = d["zur_strasse"]
			var entlang := Vector2(-zs.y, zs.x) * (1.0 if _hash(m, 22.0) < 0.5 else -1.0)
			var q: Vector2 = m + entlang * (br * 0.5 + 1.8) + zs * (tf * 0.5 - 2.6)
			_parkplaetze.append([q, atan2(zs.x, zs.y), region])
		# AP107: in den Siedlungen baut WeltGaerten die Einfriedung an der Grundstuecksgrenze (mit Tor)
		if (region == "seegrund" and not d.get("siedlung", false)) or (d.get("siedlung", false) and not karte.has("gaerten")):
			# AP104: Hecke parallel zur Strasse; die Strasse liegt entlang der lokalen X-Achse (Breite), die Hecke
			# laeuft entlang Z (Tiefe). Frueher quer gestellt, sie ragte in Gehweg und Wohnweg.
			var s: Vector2 = d["zur_strasse"]
			var q: Vector2 = m + s * (br * 0.5 + 2.0)
			hecke.append(Transform3D(basis.scaled_local(Vector3(0.8, 1.1, tf * 0.95)), Vector3(q.x, 0.55, q.y)))
			hecke_farben.append(Color.from_hsv(0.27 + _hash(m, 5.0) * 0.05, 0.45, 0.30 + _hash(m, 6.0) * 0.08))
	var mat := WeltRequisiten.material(0.9)
	var wuerfel := WeltRequisiten.einheitswuerfel()
	_kacheln("Haus_Sockel", wuerfel, sockel, sockel_farben, mat, 900.0, ZIERRAT_KACHEL)  # text-ok: Knotenname
	# Daecher weltweit je Form ein MultiMesh ohne Sichtweite (von weitem sichtbar, wenige Zeichenaufrufe, AP103)
	var dmat := WeltRequisiten.dach_material()
	_mm_global("Haus_Satteldach", WeltRequisiten.satteldach(), daecher["sattel"], daecher_farben["sattel"], dmat)  # text-ok: Knotenname
	_mm_global("Haus_Walmdach", WeltRequisiten.walmdach(), daecher["walm"], daecher_farben["walm"], dmat)  # text-ok: Knotenname
	_mm_global("Haus_Mansarddach", WeltRequisiten.mansarddach(), daecher["mansard"], daecher_farben["mansard"], dmat)  # text-ok: Knotenname
	_mm_global("Haus_Gauben", WeltRequisiten.gaube(), gauben, gauben_farben, mat)  # text-ok: Knotenname
	_mm_global("Haus_Gaubendach", WeltRequisiten.gaube_dach(), gauben, gauben_dachfarben, dmat)  # text-ok: Knotenname
	_kacheln("Haus_Attika", wuerfel, attika, attika_farben, mat, 5000.0, ZIERRAT_KACHEL)  # text-ok: Knotenname
	for a in _turm_aufbauten:
		aufbau.append(a[0])
		aufbau_f.append(a[1])
	_turm_aufbauten.clear()
	_kacheln("Haus_Dachaufbau", wuerfel, aufbau, aufbau_f, mat, 700.0, ZIERRAT_KACHEL)  # text-ok: Knotenname
	_kacheln("Haus_Dachzeug", wuerfel, dachzeug, dachzeug_f, mat, 220.0, KACHEL)  # text-ok: Knotenname
	_kacheln("Haus_Hecke", wuerfel, hecke, hecke_farben, mat, 500.0)  # text-ok: Knotenname
	for i in hecke.size():
		nahlaub.hecke(hecke[i], hecke_farben[i])  # AP157
	_kacheln("Haus_Sheddach", WeltRequisiten.sheddach(), shed, shed_farben, mat, 5000.0)  # text-ok: Knotenname
	var weiss_s: Array = []
	for i in schornsteine.size():
		weiss_s.append(Color.WHITE)
	_kacheln("Haus_Schornstein", WeltRequisiten.schornstein_klein(), schornsteine, weiss_s, mat, 900.0)  # text-ok: Knotenname
	for i in mini(schornsteine.size(), 14):  # Rauch nur an einigen, eingeschaltet vom Wetter (Winter, spaeter Herbst)
		var r := _rauch()
		r.position = (schornsteine[i] as Transform3D).origin + Vector3(0, 1.8, 0)
		add_child(r)
	statistik["hausdetails"] = {"sheddach": shed.size(), "satteldach": daecher["sattel"].size(), "walmdach": daecher["walm"].size(),
		"mansarddach": daecher["mansard"].size(), "gauben": gauben.size(), "schornsteine": schornsteine.size(),
		"attika": attika.size(), "dachaufbau": aufbau.size(), "hecke": hecke.size()}
	if _ortsbild != null:
		_ortsbild.einfahrten(_haus_details)  # Seegrund: Kies, Doppelgarage, Briefkasten, Bootsanhaenger (AP88)
	WeltGaerten.new(self).baue(_haus_details)  # Vorgaerten, Spielplaetze, Balkone, Blumenkaesten (AP107, AP108)
	_haus_details.clear()


## Hafen am Becken in Walbek (Kap. 05b Nr. 40-42, AP74; Vorschlag Claude 2026-12-02): betonierter Kai am Nordufer,
## zwei Portalkraene mit Ausleger uebers Wasser, Containerstapel in gedeckten Farben, Palettenstapel. Je Art ein
## MultiMesh; Kollision fuer Container und Kranbeine.
const CONTAINER_FARBEN := [Color(0.55, 0.20, 0.16), Color(0.18, 0.32, 0.50), Color(0.24, 0.40, 0.30), Color(0.55, 0.55, 0.55),
	Color(0.62, 0.45, 0.20), Color(0.30, 0.30, 0.34)]


func _hafen() -> void:
	var becken: Dictionary = {}
	for w in karte["wasser"]:
		if w["id"] == "hafenbecken":
			becken = w
	if becken.is_empty():
		return
	var mn := Vector2(INF, INF)
	var mx := -mn
	for q in becken["polygon"]:
		mn = mn.min(Vector2(q[0], q[1]))
		mx = mx.max(Vector2(q[0], q[1]))
	var kai_z := mx.y  # Nordufer
	var kai := MeshInstance3D.new()  # Kaiflaeche aus Beton
	var pm := PlaneMesh.new()
	pm.size = Vector2(mx.x - mn.x - 10.0, 30.0)
	kai.mesh = pm
	kai.position = Vector3((mn.x + mx.x) * 0.5, 0.04, kai_z + 15.0)
	kai.material_override = _shader_mat(BODEN_SHADER, Color(0.52, 0.52, 0.50))
	(kai.material_override as ShaderMaterial).set_shader_parameter("trocken", 0.0)
	add_child(kai)
	var kante := MeshInstance3D.new()  # Kaikante mit gelber Markierung
	var km := BoxMesh.new()
	km.size = Vector3(mx.x - mn.x - 10.0, 0.5, 0.6)
	kante.mesh = km
	kante.position = Vector3((mn.x + mx.x) * 0.5, 0.25, kai_z + 0.3)
	kante.material_override = _mat(Color(0.80, 0.65, 0.18), 0.7)
	add_child(kante)
	var kraene: Array = []
	for x in [mn.x + (mx.x - mn.x) * 0.35, mn.x + (mx.x - mn.x) * 0.62]:
		var p := Vector2(x, kai_z + 5.0)
		if _frei(p, 6.0):
			kraene.append(Transform3D(Basis(), Vector3(p.x, 0, p.y)))
			for dx in [-5.0, 5.0]:
				for dz in [-4.0, 4.0]:
					_box_kollision(Vector3(p.x + dx, 7.0, p.y + dz), Vector3(0.8, 14.0, 0.8), 0.0)
	var behaelter: Array = []
	var farben: Array = []
	var stapel: Array = []
	var x := mn.x + 12.0
	var reihe := 0
	while x < mx.x - 12.0:
		for r in 3:
			var p := Vector2(x, kai_z + 14.0 + r * 3.0)
			if not _frei(p, 3.0) or _neben_strasse(p, 3.0):
				continue
			var hoehe := 1 + int(_hash(p, 40.0) * 3.0)
			for k in hoehe:
				behaelter.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(p.x, k * 2.6, p.y)))
				farben.append(CONTAINER_FARBEN[int(_hash(p, 41.0 + k) * CONTAINER_FARBEN.size()) % CONTAINER_FARBEN.size()])
			_box_kollision(Vector3(p.x, hoehe * 1.3, p.y), Vector3(12.2, hoehe * 2.6, 2.44), 0.0)
		x += 13.5
		reihe += 1
		if reihe % 4 == 0:
			x += 6.0  # Gasse fuer Stapler
			var pp := Vector2(x - 3.0, kai_z + 9.0)
			stapel.append(Transform3D(Basis(Vector3.UP, _hash(pp, 42.0) * TAU), Vector3(pp.x, 0.04, pp.y)))
	var mat := WeltRequisiten.material(0.6)
	var weiss_k: Array = []
	for i in kraene.size():
		weiss_k.append(Color.WHITE)
	var weiss_p: Array = []
	for i in stapel.size():
		weiss_p.append(Color.WHITE)
	_kacheln("Hafen_Kran", WeltRequisiten.hafenkran(), kraene, weiss_k, mat, 3000.0)  # text-ok: Knotenname
	_kacheln("Hafen_Container_nah", WeltRequisiten.container(), behaelter, farben, mat, CONTAINER_NAH, NAH_KACHEL, 0.0, false, NAH_RAND)  # text-ok: Knotenname
	_kacheln("Hafen_Container", WeltRequisiten.container_fern(), behaelter, farben, mat, 1500.0, NAH_KACHEL, CONTAINER_NAH)  # text-ok: Knotenname
	_kacheln_m("Hafen_Paletten", "paletten", WeltRequisiten.paletten(), stapel, weiss_p, mat, 300.0)  # text-ok: Knotenname
	statistik["hafen"] = {"kraene": kraene.size(), "container": behaelter.size(), "paletten": stapel.size()}


## Parkende Autos (Kap. 05b Nr. 11, AP65): in Einfahrten neben den Haeusern und am Rand der Walbeker Strasse, die
## als einzige breit genug neben der Fahrspur ist. Je Klasse und Farbe ein gebackenes Vorbild; die Kopien teilen Meshes
## und Materialien (Forward+ instanziert sie). Mit Kollision, ohne Regelwirkung.
func _parkende_autos() -> void:
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	if typen.is_empty():
		return
	var lagen: Array = _parkplaetze.duplicate()
	for s in karte["strassen"]:
		if float(s["breite"]) < 14.0 or s.get("bruecke", false) or s.get("platz", false):
			continue
		var halb := float(s["breite"]) * 0.5
		var seite := 1.0
		var zaehler := 0
		for schritt in _schritte(s["linie"], 6.5):
			zaehler += 1
			var p: Vector2 = schritt[0]
			var r: Vector2 = schritt[1]
			if _hash(p, 30.0) > 0.42 or _quert_strasse(p, s, karte["strassen"]) or not region_bei(p) in ORTSREGIONEN:
				continue
			var q: Vector2 = p + r.orthogonal() * seite * (halb - 1.05)
			if _frei_von_laternen(q, 2.5) and _frei(q, 1.0):
				lagen.append([q, atan2(r.x, r.y), region_bei(p), true])
			if zaehler % 9 == 0:
				seite = -seite
	var vorbilder := {}
	var n := 0
	var zd := FahrzeugZustand.daten()  # AP114
	for l in lagen:
		if n >= int(PARK_HOECHSTENS * minf(1.0, _sicht_faktor)):
			break
		var q: Vector2 = l[0]
		if _im_wasser(q, 2.0) or _quert_strasse(q, {}, karte["strassen"]) and not _neben_strasse(q, 0.0):
			continue
		var auswahl: Array = PARK_TYPEN.get(l[2], PARK_TYPEN["walbek"])
		var typ_id: String = auswahl[int(_hash(q, 31.0) * auswahl.size()) % auswahl.size()]
		if not typen.has(typ_id):
			typ_id = "kompaktklasse"
		var farbe: String = PARK_FARBEN[int(_hash(q, 32.0) * PARK_FARBEN.size()) % PARK_FARBEN.size()]
		# AP113: ein Katalogmodell dieses Grundtyps nach Lage (Bauplan), sonst der Grundtyp selbst
		var plaene: Array = FahrzeugFormen.mit_basis(typ_id)
		var plan: Dictionary = plaene[int(_hash(q, 33.0) * plaene.size()) % plaene.size()] if not plaene.is_empty() else typen[typ_id]
		var meshy_id := MeshyAuto.id_fuer(typ_id, _hash(q, 37.0), str(plan.get("marke", "")))  # AP129e
		var meshy_kopie: Node3D = MeshyAuto.knoten(meshy_id, plan, Daten.farbe(farbe), 220.0 * _sicht_faktor, MeshyAuto.NAH_M * _sicht_faktor) if meshy_id != "" else null
		var schluessel := str(plan.get("modell", typ_id)) + ":" + farbe
		if meshy_kopie != null:
			meshy_kopie.name = "Parkend_%d" % n  # text-ok: Knotenname
			meshy_kopie.transform = Transform3D(Basis(Vector3.UP, float(l[1]) + PI), Vector3(q.x, 0.0, q.y))
			add_child(meshy_kopie)
			if l.size() > 3:
				parkbuchten.append([q, float(l[1])])
			_box_kollision(Vector3(q.x, float(plan["hoehe"]) * 0.5, q.y), Vector3(float(plan["breite"]), float(plan["hoehe"]), float(plan["laenge"])), float(l[1]))
			n += 1
			continue
		if not vorbilder.has(schluessel):
			var m := FahrzeugModell.baue(plan, Daten.farbe(farbe), {"schmutz": PARK_SCHMUTZ, "glanz": PARK_GLANZ}, "", true)
			FahrzeugModell.backe(m)
			FahrzeugModell.mit_fernmodell(m, 35.0, 160.0 * _sicht_faktor)  # AP84
			vorbilder[schluessel] = m
		var kopie: Node3D = (vorbilder[schluessel] as Node3D).duplicate()
		kopie.name = "Parkend_%d" % n  # text-ok: Knotenname
		kopie.transform = Transform3D(Basis(Vector3.UP, float(l[1]) + PI), Vector3(q.x, 0.0, q.y))  # Modellfront -Z
		if not zd.is_empty():  # AP114: jede Kopie eigen alt und gepflegt (Instanzwerte, das Vorbild bleibt geteilt)
			var o := FahrzeugZustand.zufaellig(zd, "parkend", _hash(q, 34.0), _hash(q, 35.0), int(_hash(q, 36.0) * 997.0))
			FahrzeugZustand.anwenden(kopie, o, PARK_SCHMUTZ, PARK_GLANZ)
		add_child(kopie)
		if l.size() > 3:
			parkbuchten.append([q, float(l[1])])
		_box_kollision(Vector3(q.x, float(plan["hoehe"]) * 0.5, q.y), Vector3(float(plan["breite"]), float(plan["hoehe"]), float(plan["laenge"])), float(l[1]))
		n += 1
	for v in vorbilder.values():
		(v as Node).free()
	statistik["parkend"] = n
	_parkplaetze.clear()


static func _sichtweite(n: Node, weite: float) -> void:
	if n is GeometryInstance3D:
		var klein := n is MeshInstance3D and (n as MeshInstance3D).get_aabb().get_longest_axis_size() < 0.7
		(n as GeometryInstance3D).visibility_range_end = 70.0 if klein else weite
	for c in n.get_children():
		_sichtweite(c, weite)


## Strassenraum in den Orten (Grafik Durchgang 3, Vorschlag Claude 2026-12-01): Gehweg mit Bordstein an beiden
## Seiten, an Kreuzungen, Plaetzen, Bruecken und Feldwegen ausgespart, dazu Laternen alle 28 Meter im Wechsel.
## Alles in drei Meshes (Gehweg, Bordstein, Laternen als MultiMesh), damit die Draw Calls kaum steigen. Nur Optik.
const ORTSREGIONEN := ["grauthal_mitte", "walbek", "lindhafen", "seegrund", "oberdorne"]
const GEHWEG_BREITE := 2.4
const GEHWEG_Y := 0.12
const LATERNE_ABSTAND := 28.0


const FELD_M := 800.0  ## AP154: Buendel fuer Asphalt und Gehwege, damit Fernes nicht mitgezeichnet wird
var _plaetze := 0
var _netz_baender: Dictionary = {}
var _netz_striche: Dictionary = {}


func _strassenraum() -> void:
	var felder := {}  ## Feld -> [Gehweg, Bordkante]
	var laternen: Array = []
	var strassen: Array = karte["strassen"]
	for s in strassen:
		if s.get("belag", "") in ["feldweg", "landstrasse"] or s.get("platz", false) or s.get("bruecke", false) or s.get("land", false):
			continue
		var halb := float(s["breite"]) * 0.5
		var linie: Array = s["linie"]
		var bis_laterne := LATERNE_ABSTAND * 0.5
		var seite_laterne := 1
		for i in linie.size() - 1:
			var a0 := Vector2(linie[i][0], linie[i][1])
			var b0 := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a0.distance_to(b0)
			if l < 0.5:
				continue
			var r := (b0 - a0) / l
			var n := r.orthogonal()
			var stuecke := maxi(1, int(ceil(l / 2.0)))
			var lauf := {-1.0: [], 1.0: []}  # AP156: je Seite [Anfang, Ende, Feld]; ein Viereck je durchgehendem Stueck statt alle 2 m
			for k in stuecke:
				var a := a0.lerp(b0, float(k) / stuecke)
				var b := a0.lerp(b0, float(k + 1) / stuecke)
				var feld := Vector2i((a / FELD_M).floor())
				for seite: float in [-1.0, 1.0]:
					var mitte: Vector2 = (a + b) * 0.5 + n * seite * (halb + GEHWEG_BREITE * 0.5)
					var frei: bool = region_bei(mitte) in ORTSREGIONEN and not (_im_wasser(mitte, 1.0) or _quert_strasse(mitte, s, strassen) or _in_eigener_kurve(mitte, s))
					var bisher: Array = lauf[seite]
					if not bisher.is_empty() and (not frei or bisher[2] != feld):
						_gehweg_stueck(felder, bisher, n * seite, halb)
						bisher.clear()
					if not frei:
						continue
					if bisher.is_empty():
						bisher.assign([a, b, feld])
					else:
						bisher[1] = b
					if seite == float(seite_laterne):
						bis_laterne -= a.distance_to(b)
						if bis_laterne <= 0.0:
							var fuss: Vector2 = b + n * seite * (halb + GEHWEG_BREITE - 0.45)
							var nach_strasse := Vector3(-n.x * seite, 0, -n.y * seite)
							laternen.append(Transform3D(Basis.looking_at(nach_strasse, Vector3.UP), Vector3(fuss.x, GEHWEG_Y, fuss.y)))
							bis_laterne = LATERNE_ABSTAND
							seite_laterne = -seite_laterne
			for seite: float in [-1.0, 1.0]:
				if not lauf[seite].is_empty():
					_gehweg_stueck(felder, lauf[seite], n * seite, halb)
	var gm_mat := _shader_mat(BODEN_SHADER, Color(0.62, 0.61, 0.58))
	gm_mat.set_shader_parameter("trocken", 0.0)
	if _boden_welt(gm_mat, "gehweg", 0.9, 0.72):
		gm_mat.set_shader_parameter("uv_meter", 1.0)
	var gm_b := _shader_mat(BODEN_SHADER, Color(0.62, 0.61, 0.58))  # AP158: Platten des zweiten Satzes
	gm_b.set_shader_parameter("trocken", 0.0)
	# AP178: der zweite Plattensatz nur leicht farbig, sein Hell-Dunkel sah wie ein Schachbrett aus
	if _boden_welt(gm_b, "gehweg", 0.3, 0.72, 0.45, 1):
		gm_b.set_shader_parameter("uv_meter", 1.0)
	var km_mat := _shader_mat(BODEN_SHADER, Color(0.74, 0.73, 0.70))  # AP180: Bordstein mit Fugen je Meter
	km_mat.set_shader_parameter("trocken", 0.0)
	km_mat.set_shader_parameter("fugen", 1.0)
	var rinne_mat := _shader_mat(BODEN_SHADER, Color(0.46, 0.45, 0.43))
	rinne_mat.set_shader_parameter("trocken", 0.0)
	rinne_mat.set_shader_parameter("fugen", 0.5)
	gm_mat.set_shader_parameter("flecken", 1.0)
	gm_b.set_shader_parameter("flecken", 1.0)
	for feld in felder:
		for paar in [[felder[feld][0], gm_mat], [felder[feld][1], km_mat], [felder[feld][2], gm_b], [felder[feld][3], rinne_mat]]:
			var netz: ArrayMesh = (paar[0] as SurfaceTool).commit()
			if netz.get_surface_count() == 0:
				continue
			var mi := MeshInstance3D.new()
			mi.mesh = netz
			mi.material_override = paar[1]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # AP134
			add_child(mi)
	if not laternen.is_empty():
		var weiss: Array = []
		for i in laternen.size():
			weiss.append(Color.WHITE)
		var metall := WeltRequisiten.metallstoff()  # AP176: nah die volle Laterne, dahinter die einfache
		_kacheln("Laternen", WeltRequisiten.laterne(), laternen, weiss, metall, LATERNE_NAH, FERN_KACHEL, 0.0, false, NAH_RAND)  # text-ok: Knotenname
		_kacheln("Laternen_fern", WeltRequisiten.laterne_fern(), laternen, weiss, metall, 450.0, FERN_KACHEL, LATERNE_NAH)  # text-ok: Knotenname
	statistik["laternen"] = laternen.size()
	laternen_lagen = laternen.duplicate()
	for l in laternen:
		_laternen_orte.append(Vector2(l.origin.x, l.origin.z))


# ------------------------------------------------------------------ Requisiten (Kap. 05b, Runde 1, AP63)
## Vorschlag Claude 2026-12-01: Strassenmoebel in den Orten, Leitpfosten und Ortstafeln draussen, Strommasten und
## Heuballen auf dem Land. Abstaende sind Gestaltung, keine Spielzahl. Jede Art ist ein MultiMesh.
const LINDEN_REGIONEN := ["grauthal_mitte", "walbek", "seegrund"]
const LINDE_ABSTAND := 18.0
const BANK_ABSTAND := 70.0
const HALTESTELLE_ABSTAND := 260.0
const LEITPFOSTEN_ABSTAND := 50.0
const STROMMAST_ABSTAND := 40.0
const POLLER_ABSTAND := 4.0
const STADT_PFLASTER := ["grauthal_mitte", "lindhafen"]  # hier liegen die Platten aus Satz b
const SCHILD_ORTE := ["grauthal_mitte", "walbek", "lindhafen", "seegrund", "oberdorne"]  # Reihenfolge wie tools/baue_schilder.py


## Welcher Ort steht auf der Ortstafel an `fuss`? Die Region dort oder ein paar Schritte die Strasse entlang.
func _schild_ort(fuss: Vector2, r: Vector2) -> int:
	for d in [0.0, 8.0, -8.0, 20.0, -20.0, 45.0, -45.0]:
		var i := SCHILD_ORTE.find(region_bei(fuss + r * d))
		if i >= 0:
			return i
	return 0
const ZEBRA_REGIONEN := ["grauthal_mitte", "walbek", "seegrund", "lindhafen"]
var _laternen_orte: Array = []
var _rng_req := RandomNumberGenerator.new()
var _sicht_faktor := 1.0  ## aus der Grafikstufe: Sichtweite der Kleinteile


func _requisiten() -> void:
	_rng_req.seed = 20261201  # eigener Zufall: Baeume und Fuellbebauung bleiben, wo sie waren
	var lagen := {"linde": [], "bank": [], "poller": [], "haltestelle": [], "leitpfosten": [], "strommast": [],
		"heuballen": [], "schild_zebra": [], "schild_tempo": []}
	var zebra := SurfaceTool.new()
	zebra.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leitungen := SurfaceTool.new()
	leitungen.begin(Mesh.PRIMITIVE_LINES)
	var strassen: Array = handstrassen(true)  # AP154: Wohnstrassen bleiben ohne Moebel
	for s in strassen:
		if s.get("bruecke", false):
			continue
		var platz: bool = s.get("platz", false)
		var land: bool = s.get("belag", "") in ["feldweg", "landstrasse"]
		var halb := float(s["breite"]) * 0.5
		var weg := {"linde": LINDE_ABSTAND * 0.5, "bank": BANK_ABSTAND * 0.4, "haltestelle": HALTESTELLE_ABSTAND * 0.5,
			"leitpfosten": 0.0, "strommast": 0.0, "poller": 0.0}
		var war_im_ort := false
		var war_kreuzung := false
		var erster := true
		var mast_vorher: Variant = null
		var haltestelle_seite := 1.0
		for schritt in _schritte(s["linie"], 2.0):
			var p: Vector2 = schritt[0]
			var r: Vector2 = schritt[1]
			var n := r.orthogonal()
			var region := region_bei(p)
			var im_ort: bool = region in ORTSREGIONEN
			var kreuzung := _quert_strasse(p, s, strassen)
			for k in weg:
				weg[k] -= 2.0
			# Ortstafel an jedem Wechsel zwischen Land und Ort, je eine Tafel fuer jede Fahrtrichtung
			if not erster and im_ort != war_im_ort and not platz and s.get("belag", "") != "feldweg":
				for seite: float in [-1.0, 1.0]:
					var fuss: Vector2 = p + n * seite * (halb + 1.2)
					var blick := Vector3(r.x, 0, r.y) * seite
					var tafel := "ortstafel_%d" % _schild_ort(fuss, r)
					if not lagen.has(tafel):
						lagen[tafel] = []
					lagen[tafel].append(Transform3D(Basis.looking_at(-blick, Vector3.UP), Vector3(fuss.x, 0.0, fuss.y)))
					var tempo: Vector2 = fuss + Vector2(r.x, r.y) * seite * 3.0
					lagen["schild_tempo"].append(Transform3D(Basis.looking_at(-blick, Vector3.UP), Vector3(tempo.x, 0.0, tempo.y)))
			# Zebrastreifen kurz vor und nach jeder Kreuzung in den Staedten
			if not erster and kreuzung != war_kreuzung and region in ZEBRA_REGIONEN and not platz and not land:
				var zp: Vector2 = p - r * 3.5 if kreuzung else p + r * 1.5
				_zebrastreifen(zebra, zp, r, halb)
				for seite: float in [-1.0, 1.0]:  # Schild Fussgaengerueberweg rechts vor dem Streifen, je Fahrtrichtung
					var fuss: Vector2 = zp + r * (1.5 - seite * 2.2) + n * seite * (halb + 0.45)
					lagen["schild_zebra"].append(Transform3D(Basis.looking_at(Vector3(r.x, 0, r.y) * seite, Vector3.UP), Vector3(fuss.x, GEHWEG_Y, fuss.y)))
			erster = false
			war_im_ort = im_ort
			war_kreuzung = kreuzung
			if kreuzung or _im_wasser(p, 2.0):
				continue
			if platz:
				if weg["poller"] <= 0.0 and region in ["grauthal_mitte", "walbek"]:
					weg["poller"] = POLLER_ABSTAND
					for seite: float in [-1.0, 1.0]:
						var q: Vector2 = p + n * seite * (halb + 0.35)
						if not _quert_strasse(q, s, strassen):
							lagen["poller"].append(Transform3D(Basis(), Vector3(q.x, STRASSE_Y, q.y)))
				continue
			if im_ort and not land:
				if weg["linde"] <= 0.0 and region in LINDEN_REGIONEN and float(s["breite"]) >= 8.0:
					weg["linde"] = LINDE_ABSTAND
					for seite: float in [-1.0, 1.0]:
						var q: Vector2 = p + n * seite * (halb + GEHWEG_BREITE - 0.75)
						if _frei_von_laternen(q, 4.0) and _frei(q, 1.0) and not _quert_strasse(q, s, strassen):
							lagen["linde"].append(Transform3D(Basis(Vector3.UP, _rng_req.randf() * TAU), Vector3(q.x, GEHWEG_Y, q.y)))
				if weg["bank"] <= 0.0 and region in ["grauthal_mitte", "seegrund", "oberdorne", "walbek"]:
					weg["bank"] = BANK_ABSTAND
					var q: Vector2 = p + n * (halb + GEHWEG_BREITE - 0.35)
					if _frei_von_laternen(q, 3.0) and _frei(q, 1.0) and not _quert_strasse(q, s, strassen):
						lagen["bank"].append(Transform3D(Basis.looking_at(Vector3(-n.x, 0, -n.y), Vector3.UP), Vector3(q.x, GEHWEG_Y, q.y)))
				if weg["haltestelle"] <= 0.0:
					weg["haltestelle"] = HALTESTELLE_ABSTAND
					var q: Vector2 = p + n * haltestelle_seite * (halb + GEHWEG_BREITE + 0.9)
					if _frei(q, 2.0) and _frei_von_laternen(q, 3.0) and not _quert_strasse(q, s, strassen) \
							and not _quert_strasse(q + r * 3.0, s, strassen) and not _quert_strasse(q - r * 3.0, s, strassen):
						var zur_strasse := Vector3(-n.x, 0, -n.y) * haltestelle_seite
						lagen["haltestelle"].append(Transform3D(Basis.looking_at(zur_strasse, Vector3.UP), Vector3(q.x, GEHWEG_Y, q.y)))
						haltestelle_seite = -haltestelle_seite
			if not im_ort and weg["leitpfosten"] <= 0.0:
				weg["leitpfosten"] = LEITPFOSTEN_ABSTAND
				for seite: float in [-1.0, 1.0]:
					var q: Vector2 = p + n * seite * (halb + 0.8)
					lagen["leitpfosten"].append(Transform3D(Basis.looking_at(Vector3(r.x, 0, r.y), Vector3.UP), Vector3(q.x, 0.0, q.y)))
			if (region == "oberdorne" or not im_ort) and weg["strommast"] <= 0.0:
				weg["strommast"] = STROMMAST_ABSTAND
				var q: Vector2 = p + n * (halb + (GEHWEG_BREITE + 1.6 if im_ort else 3.0))
				if _frei(q, 1.0) and not _im_wasser(q, 1.0) and not _quert_strasse(q, s, strassen):
					var lage := Transform3D(Basis.looking_at(Vector3(r.x, 0, r.y), Vector3.UP), Vector3(q.x, 0.0, q.y))
					lagen["strommast"].append(lage)
					if mast_vorher != null and (mast_vorher as Transform3D).origin.distance_to(lage.origin) < STROMMAST_ABSTAND * 1.6:
						for x in [-0.75, 0.75]:
							_leitung(leitungen, (mast_vorher as Transform3D) * Vector3(x, 8.82, 0), lage * Vector3(x, 8.82, 0))
					mast_vorher = lage
				else:
					mast_vorher = null
	haltestellen = (lagen["haltestelle"] as Array).duplicate()  # AP90: Wartende
	baenke_lagen.append_array(lagen["bank"])  # AP105: Sitzende
	lagen["heuballen"] = _heuballen()
	var formen := {"linde": WeltRequisiten.linde_fern(), "bank": WeltRequisiten.bank(), "poller": WeltRequisiten.poller(),
		"haltestelle": WeltRequisiten.haltestelle(),
		"leitpfosten": WeltRequisiten.leitpfosten(), "strommast": WeltRequisiten.strommast(), "heuballen": WeltRequisiten.heuballen(),
		"schild_zebra": WeltRequisiten.schild_fussgaenger(), "schild_tempo": WeltRequisiten.schild_tempo()}
	var sicht := {"linde": 420.0, "bank": 220.0, "poller": 80.0, "haltestelle": 350.0, "leitpfosten": 250.0,
		"strommast": 700.0, "heuballen": 450.0, "schild_zebra": 200.0, "schild_tempo": 250.0}
	for art in lagen:
		if art.begins_with("ortstafel_"):
			formen[art] = WeltRequisiten.ortstafel(int(art.get_slice("_", 1)))
			sicht[art] = 350.0
	var anzahl := {}
	var mat := WeltRequisiten.material()
	for art in lagen:
		var liste: Array = lagen[art]
		anzahl[art] = liste.size()
		var farben: Array = []
		for i in liste.size():
			var v := _rng_req.randf_range(0.88, 1.08) if art in ["linde", "heuballen"] else 1.0
			farben.append(Color(v, v, v * (0.95 if art == "linde" else 1.0)))
		if MESHY_REQUISIT.has(art):  # AP129: Meshy-Teil, falls vorhanden; Linden nur in der Naehe
			var m: Array = MESHY_REQUISIT[art]
			_kacheln_m("Requisit_" + art, m[0], formen[art], liste, farben, mat, sicht[art], m[1], m[2], m[3])  # text-ok: Knotenname
		else:
			var eigen: bool = art.begins_with("ortstafel_") or art in ["schild_zebra", "schild_tempo", "haltestelle"]  # AP157: Netz bringt seine Materialien mit
			var kachel: float = FERN_KACHEL if art == "poller" else KACHEL  # AP176: 80 m Sicht hiess mit 400-m-Kacheln 360 m
			_kacheln("Requisit_" + art, formen[art], liste, farben, null if eigen else mat, sicht[art], kachel)  # text-ok: Knotenname
	var zm := MeshInstance3D.new()
	zm.name = "Zebrastreifen"
	zm.mesh = zebra.commit()
	zm.material_override = _mat(Color(0.86, 0.86, 0.82), 0.7)
	add_child(zm)
	var lm := MeshInstance3D.new()
	lm.name = "Stromleitungen"
	lm.mesh = leitungen.commit()
	lm.material_override = _mat(Color(0.12, 0.12, 0.12), 0.8)
	lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # AP176: ein Draht wirft keinen sichtbaren Schatten
	add_child(lm)
	statistik["requisiten"] = anzahl


## MultiMesh in Kacheln: Godot misst die Sichtweite von der Mitte einer Instanz aus. Ein MultiMesh ueber die ganze
## Welt hat seine Mitte weit weg und verschwand darum ganz (so fehlten die Laternen aus AP61 im Bild). Je Kachel ein
## eigenes MultiMesh, dann wirkt die Sichtweite je Viertel und spart Zeichenaufrufe in der Ferne.
const KACHEL := 400.0  # AP84: 200 -> 400 m, weniger Kacheln in Sichtweite = weniger Zeichenaufrufe
const ZIERRAT_KACHEL := 800.0  ## AP161: Sockel und Dachraender haben nur 12 Dreiecke je Stueck, grosse Kacheln sparen Aufrufe


func _kacheln(name_: String, form: Mesh, lagen_: Array, farben: Array, mat: Material, sicht: float,
		kachel: float = KACHEL, ab: float = 0.0, schatten: bool = false, rand: float = 0.7, nur_schatten: bool = false,
		stumm: bool = false) -> void:
	var gruppen := {}
	for i in lagen_.size():
		var o: Vector3 = (lagen_[i] as Transform3D).origin
		var k := Vector2i(floori(o.x / kachel), floori(o.z / kachel))
		if not gruppen.has(k):
			gruppen[k] = []
		gruppen[k].append(i)
	for k in gruppen:
		var idx: Array = gruppen[k]
		var mitte := Vector3((k.x + 0.5) * kachel, 0, (k.y + 0.5) * kachel)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not farben.is_empty()
		mm.mesh = form
		mm.instance_count = idx.size()
		for j in idx.size():
			var lage: Transform3D = lagen_[idx[j]]
			mm.set_instance_transform(j, Transform3D(lage.basis, lage.origin - mitte))
			if mm.use_colors:
				mm.set_instance_color(j, farben[idx[j]])
		var mi := MultiMeshInstance3D.new()
		mi.name = "%s_%d_%d" % [name_, k.x, k.y]
		mi.multimesh = mm
		mi.position = mitte
		mi.material_override = mat
		mi.visibility_range_end = sicht * _sicht_faktor + kachel * rand  # Kachelrand: bis zur Ecke der Kachel noch sichtbar
		if ab > 0.0:  # AP129: Ferne Form, beginnt dort, wo die Meshy-Form (Sichtweite ab) einer Kachel endet; weiche Ueberblendung
			mi.visibility_range_begin = ab * _sicht_faktor + kachel * NAH_RAND
			mi.visibility_range_begin_margin = 25.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif schatten and sicht <= 450.0:
			mi.visibility_range_end_margin = 25.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if stumm:  # AP156
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif nur_schatten:  # AP136: unsichtbarer Schattenwerfer (einfache Form) fuer den Bereich, in dem das Meshy-Netz keinen Schatten wirft
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		elif ab >= FERN_OHNE_SCHATTEN_AB and not schatten:  # AP142: ferne Haeuser (Sonne wirft Schatten nur 160 m weit, die Schattenschicht deckt bis ab)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif sicht <= 450.0 and not schatten:  # Kleinteile werfen keinen eigenen Schatten: jede Schattenstufe zeichnet sie sonst erneut (AP84)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


const FERN_KACHEL := 200.0  ## AP176: Kacheln fuer nah/fern bei Laternen und Schilf
const LATERNE_NAH := 45.0  ## AP176: volle Laterne bis Kachelmitte in LATERNE_NAH + 80 m
const SCHILF_NAH := 60.0  ## AP176
const FERN_OHNE_SCHATTEN_AB := 100.0  # AP142: Fernschichten ab dieser Nahgrenze (Haeuser 130 m) werfen keinen Schatten
const CONTAINER_NAH := 120.0  # AP141: Containerrippen nur nah, dahinter eine Kiste
const SCHATTEN_M := 30.0  ## AP136: Meshy-Netz wirft nur bis hierher Schatten (bei 60 m kein messbarer Gewinn, bei 20 m -9 %)
const NAH_RAND := 0.4  ## AP133: Rand der Nahschicht als Anteil der Kachel (statt 0,7): Kacheln, deren Mitte weiter weg liegt, zeigen schon die Kiste
const NAH_KACHEL := 100.0  ## AP129: feine Kacheln fuer die Meshy-Nahform (Sichtweite je Baum statt je 400-m-Kachel)


## AP129: wie _kacheln, aber mit Meshy-Form (id) statt alter Form; fehlt die Datei, bleibt alles wie vorher. nah > 0: Meshy-Form nur
## bis nah Meter, danach die alte Form (Baeume, Straeucher, zu viele Dreiecke fuer die ganze Sichtweite); sonst ersetzt Meshy ganz.
func _kacheln_m(name_: String, id: String, alt: Mesh, lagen_: Array, farben: Array, mat: Material, sicht: float,
		nah: float = 0.0, nach: String = "hoehe", drehen: float = 0.0, schatten: bool = false, ton_gesamt: Color = Color.WHITE) -> void:
	var form: Mesh = Laubwerk.passend(id, alt)  # AP149: Baeume aus Blattwerk statt Meshy-Klumpen
	if form == null:
		form = MeshyForm.passend(id, alt, nach, drehen, ton_gesamt)
	if form == null or lagen_.is_empty():
		_kacheln(name_, alt, lagen_, farben, mat, sicht)
		return
	var ton := MeshyForm.neutral(farben)
	if id in PUTZ_HAEUSER and form is ArrayMesh:  # AP152: eigene Putzfarbe je Haus statt Einheitsweiss
		form = MeshyForm.verputzt(form as ArrayMesh, id == "haus_reihenhaus")  # text-ok: Dateiname, AP157 Backstein
		ton = farben
	if nah <= 0.0:
		_kacheln(name_, form, lagen_, ton, null, sicht, KACHEL, 0.0, schatten)
		return
	if id.begins_with("haus_") and nah > SCHATTEN_M:  # AP156: das Netz wirft keinen Schatten, das tut eine Huelle mit 18 Dreiecken
		_kacheln(name_ + "_nah", form, lagen_, ton, null, SCHATTEN_M, NAH_KACHEL, 0.0, true, NAH_RAND, false, true)  # text-ok: Knotenname
		_kacheln(name_ + "_mitte", MeshyForm.grob(form as ArrayMesh), lagen_, ton, null, nah, NAH_KACHEL, SCHATTEN_M, false, NAH_RAND)  # text-ok: Knotenname
		_kacheln(name_ + "_schatten", WeltRequisiten.haus_huelle(), lagen_, [], mat, nah, NAH_KACHEL, 0.0, true, NAH_RAND, true)  # text-ok: Knotenname
		_kacheln(name_, alt, lagen_, farben, mat, haus_fern_grenzen(_sicht_faktor)[0], NAH_KACHEL, nah, true)
		(_haus_fern["lagen"] as Array).append_array(lagen_)  # AP161: die weite Ferne erst am Ende, fuer alle Modelle zusammen
		(_haus_fern["farben"] as Array).append_array(farben)
		return
	elif nah > SCHATTEN_M:  # AP136: Meshy-Netz wirft nur bis SCHATTEN_M Schatten, dahinter wirft die einfache Form ihn (Schattenwerfer ohne Bild)
		_kacheln(name_ + "_nah", form, lagen_, ton, null, SCHATTEN_M, NAH_KACHEL, 0.0, true, NAH_RAND)  # text-ok: Knotenname
		_kacheln(name_ + "_mitte", form, lagen_, ton, null, nah, NAH_KACHEL, SCHATTEN_M, false, NAH_RAND)  # text-ok: Knotenname
		_kacheln(name_ + "_schatten", alt, lagen_, farben, mat, nah, NAH_KACHEL, SCHATTEN_M, true, NAH_RAND, true)  # text-ok: Knotenname
	else:
		_kacheln(name_ + "_nah", form, lagen_, ton, null, nah, NAH_KACHEL, 0.0, true, NAH_RAND)  # text-ok: Knotenname
	_kacheln(name_, alt, lagen_, farben, mat, sicht, NAH_KACHEL, nah)


## Lagen und Farben reihum auf n Teillisten verteilen (zwei Meshy-Formen je Art).
static func _reihum(lagen_: Array, farben: Array, n: int) -> Array:
	var aus: Array = []
	for j in n:
		aus.append([[], []])
	for i in lagen_.size():
		aus[i % n][0].append(lagen_[i])
		if not farben.is_empty():
			aus[i % n][1].append(farben[i])
	return aus


## Ein MultiMesh fuer die ganze Welt ohne Sichtweite (AP103): fuer grosse Teile, die man von weitem sieht (Daecher).
## Keine Sichtweite setzen: Godot misst sie von der Mitte der Welt-AABB aus, das Ganze verschwaende sonst auf einmal.
func _mm_global(name_: String, form: Mesh, lagen_: Array, farben: Array, mat: Material) -> void:
	if lagen_.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not farben.is_empty()
	mm.mesh = form
	mm.instance_count = lagen_.size()
	for i in lagen_.size():
		mm.set_instance_transform(i, lagen_[i])
		if mm.use_colors:
			mm.set_instance_color(i, farben[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = name_
	mi.multimesh = mm
	mi.material_override = mat
	add_child(mi)


## Punkte alle `schritt` Meter entlang einer Linie: [Punkt, Richtung].
func _schritte(linie: Array, schritt: float) -> Array:
	var aus: Array = []
	for i in linie.size() - 1:
		var a := Vector2(linie[i][0], linie[i][1])
		var b := Vector2(linie[i + 1][0], linie[i + 1][1])
		var l := a.distance_to(b)
		if l < 0.5:
			continue
		var r := (b - a) / l
		var n := maxi(1, int(l / schritt))
		for k in n:
			aus.append([a.lerp(b, (k + 0.5) / n), r])
	return aus


func _frei_von_laternen(p: Vector2, abstand: float) -> bool:
	for q: Vector2 in _laternen_orte:
		if p.distance_squared_to(q) < abstand * abstand:
			return false
	return true


## Zebrastreifen: Balken 0,5 m breit, 3 m lang, parallel zur Fahrtrichtung, ueber die ganze Fahrbahn.
func _zebrastreifen(st: SurfaceTool, mitte: Vector2, r: Vector2, halb: float) -> void:
	var n := r.orthogonal()
	var y := STRASSE_Y + 0.015
	var x := -halb + 0.5
	while x + 0.5 <= halb - 0.4:
		var a := mitte + n * x
		var b := mitte + n * (x + 0.5)
		_viereck(st, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x + r.x * 3.0, y, b.y + r.y * 3.0),
			Vector3(a.x + r.x * 3.0, y, a.y + r.y * 3.0), Vector3.UP)
		x += 1.0


## Stromleitung mit Durchhang als Linienzug.
func _leitung(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var vorher := a
	for k in range(1, 9):
		var u := k / 8.0
		var q := a.lerp(b, u) + Vector3(0, -0.9 * 4.0 * u * (1.0 - u), 0)
		st.add_vertex(vorher)
		st.add_vertex(q)
		vorher = q


## Rundballen in Gruppen auf den Wiesen von Oberdorne (Nr. 58).
func _heuballen() -> Array:
	var aus: Array = []
	var flaeche: Dictionary = {}
	for f in karte["flaechen"]:
		if f["id"] == "oberdorne":
			flaeche = f
	if flaeche.is_empty():
		return aus
	var mn := Vector2(INF, INF)
	var mx := -mn
	for q in flaeche["polygon"]:
		mn = mn.min(Vector2(q[0], q[1]))
		mx = mx.max(Vector2(q[0], q[1]))
	var gruppen := 0
	var versuche := 0
	while gruppen < 30 and versuche < 600:
		versuche += 1
		var p := Vector2(_rng_req.randf_range(mn.x, mx.x), _rng_req.randf_range(mn.y, mx.y))
		if not im_polygon(p, flaeche["polygon"]) or _im_wasser(p, 5.0) or _neben_strasse(p, 10.0) or not _frei(p, 6.0):
			continue
		gruppen += 1
		for i in _rng_req.randi_range(3, 7):
			var q := p + Vector2(_rng_req.randf_range(-9, 9), _rng_req.randf_range(-9, 9))
			aus.append(Transform3D(Basis(Vector3.UP, _rng_req.randf() * TAU), Vector3(q.x, 0.0, q.y)))
	return aus


## AP154: In scharfen Kurven laege der Gehweg auf der Fahrbahn der eigenen Strasse (Mitte naeher als die Gehwegbreite).
func _in_eigener_kurve(p: Vector2, s: Dictionary) -> bool:
	return abstand_zur_linie(p, s["linie"]) < float(s["breite"]) * 0.5 + GEHWEG_BREITE * 0.5 - 0.1


## Liegt ein Gehwegstueck auf einer anderen Strasse (Kreuzung, Einmuendung)? Dann bleibt es weg.
func _quert_strasse(p: Vector2, eigene: Dictionary, _strassen: Array) -> bool:
	for e in _abschnitte(p, 8.0 + GEHWEG_BREITE + 0.5):
		if is_same(e[3], eigene):
			continue
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, e[0], e[1])) < float(e[2]) + GEHWEG_BREITE + 0.5:
			return true
	return false


## Gehweg und Bordkante eines durchgehenden Stuecks [Anfang, Ende, Feld]; aussen zeigt von der Fahrbahnmitte zur Seite.
func _gehweg_stueck(felder: Dictionary, lauf: Array, aussen: Vector2, halb: float) -> void:
	var a: Vector2 = lauf[0]
	var b: Vector2 = lauf[1]
	var feld: Vector2i = lauf[2]
	if not felder.has(feld):
		felder[feld] = [SurfaceTool.new(), SurfaceTool.new(), SurfaceTool.new(), SurfaceTool.new()]  # Gehweg a, Bordstein, Gehweg b, Rinne
		for st in felder[feld]:
			(st as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	var i1 := aussen * halb
	var i2 := aussen * (halb + GEHWEG_BREITE)
	var lang := a.distance_to(b)
	var platten: int = 2 if region_bei((a + b) * 0.5) in STADT_PFLASTER else 0  # AP158
	_viereck(felder[feld][platten], Vector3(a.x + i1.x, GEHWEG_Y, a.y + i1.y), Vector3(b.x + i1.x, GEHWEG_Y, b.y + i1.y),
		Vector3(b.x + i2.x, GEHWEG_Y, b.y + i2.y), Vector3(a.x + i2.x, GEHWEG_Y, a.y + i2.y), Vector3.UP,
		[Vector2(0, 0), Vector2(lang, 0), Vector2(lang, GEHWEG_BREITE), Vector2(0, GEHWEG_BREITE)])
	var uv := [Vector2(0, 0), Vector2(lang, 0), Vector2(lang, 0.2), Vector2(0, 0.2)]
	_viereck(felder[feld][1], Vector3(a.x + i1.x, STRASSE_Y, a.y + i1.y), Vector3(b.x + i1.x, STRASSE_Y, b.y + i1.y),
		Vector3(b.x + i1.x, GEHWEG_Y, b.y + i1.y), Vector3(a.x + i1.x, GEHWEG_Y, a.y + i1.y), Vector3(-aussen.x, 0, -aussen.y), uv)
	# AP180: heller Bordstein oben und eine gefugte Rinne auf der Fahrbahn
	var bord := aussen * (halb + 0.2)
	_viereck(felder[feld][1], Vector3(a.x + i1.x, GEHWEG_Y + 0.006, a.y + i1.y), Vector3(b.x + i1.x, GEHWEG_Y + 0.006, b.y + i1.y),
		Vector3(b.x + bord.x, GEHWEG_Y + 0.006, b.y + bord.y), Vector3(a.x + bord.x, GEHWEG_Y + 0.006, a.y + bord.y), Vector3.UP, uv)
	var rinne := aussen * (halb - 0.32)
	_viereck(felder[feld][3], Vector3(a.x + rinne.x, STRASSE_Y + 0.008, a.y + rinne.y), Vector3(b.x + rinne.x, STRASSE_Y + 0.008, b.y + rinne.y),
		Vector3(b.x + i1.x, STRASSE_Y + 0.008, b.y + i1.y), Vector3(a.x + i1.x, STRASSE_Y + 0.008, a.y + i1.y), Vector3.UP, uv)


func _viereck(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normale: Vector3, uv: Array = []) -> void:
	# Godot zeichnet im Uhrzeigersinn gewickelte Flaechen als Vorderseite; je Strassenseite dreht sich die Reihenfolge
	st.set_normal(normale)
	var reihe := [0, 1, 2, 0, 2, 3] if (b - a).cross(c - a).dot(normale) < 0.0 else [0, 2, 1, 0, 3, 2]
	var ecken := [a, b, c, d]
	for k: int in reihe:
		if not uv.is_empty():
			st.set_uv(uv[k])
		st.add_vertex(ecken[k])


## Baeume in Seegrund, Oberdorne und im Umland: Stamm und Krone als zwei MultiMeshes, Stamm mit Kollision.
const LAUB_TON := Color(0.80, 0.88, 0.74)  ## AP129: Meshy-Laub war zu hell, leicht abdunkeln und ins Gruene
const MESHY_LAUBBAUM := ["baum_probe", "baum_breit", "baum_birke"]  # AP129: Meshy-Formen der drei Laubbaumarten
const MESHY_NAH_BAUM := 150.0  ## Meshy-Baeume (rund 3.000 Dreiecke) nur bis hierher, danach die alten Klumpenbaeume


## AP129: Art -> [Meshy-Datei, nah (0 = ganz ersetzen), eingepasst nach, Drehung in Grad]
const MESHY_REQUISIT := {"linde": ["baum_linde", 50.0, "hoehe", 0.0], "bank": ["bank", 0.0, "breite", 0.0],
	"poller": ["poller", 0.0, "hoehe", 0.0], "heuballen": ["heuballen", 0.0, "hoehe", 0.0]}


## AP174: Hoechstzahlen fuer den Bewuchs wachsen mit der Flaeche der Welt.
func _flaechenfaktor() -> float:
	var m: Dictionary = karte["massstab"]
	var km2 := (float(m["welt_max"][0]) - float(m["welt_min"][0])) * (float(m["welt_max"][1]) - float(m["welt_min"][1])) / 1e6
	return maxf(1.0, km2 / float(m.get("bewuchs_bezug_km2", km2)))


func _baeume() -> void:
	var lagen: Array = []
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var versuche := 0
	while lagen.size() < int(1400 * _flaechenfaktor()) and versuche < int(12000 * _flaechenfaktor()):
		versuche += 1
		var p := Vector2(_rng.randf_range(mn[0] + 20, mx[0] - 20), _rng.randf_range(mn[1] + 20, mx[1] - 20))
		var region := region_bei(p)
		if region in ["grauthal_mitte", "lindhafen"]:
			continue
		if region == "walbek" and _rng.randf() < 0.85:
			continue
		if _im_wasser(p, 4.0) or _neben_strasse(p, 6.0) or not _frei(p, 3.0):
			continue
		lagen.append([p, _rng.randf_range(4.0, 9.0)])
	# AP154: Alleebaeume an den erzeugten Landstrassen
	for s in karte["strassen"]:
		if not s.get("netz", false) or s.get("belag", "") != "landstrasse":
			continue
		for schritt in _schritte(s["linie"], 22.0):
			for seite: float in [-1.0, 1.0]:
				var q: Vector2 = schritt[0] + (schritt[1] as Vector2).orthogonal() * seite * (float(s["breite"]) * 0.5 + 3.2)
				if not _im_wasser(q, 4.0) and not _neben_strasse(q, 1.5) and _frei(q, 2.0) and _hash(q, 121.0) < 0.85:
					lagen.append([q, 6.0 + _hash(q, 122.0) * 3.0])
	# AP94: drei Laubbaumarten (rund, breit, Birke) mit Aesten und unregelmaessiger Krone, in Kacheln (Sichtweite je
	# Kachel). Die Art kommt aus dem Hash der Lage; die vier Zufallszuege je Baum bleiben wie vorher (Drehung, Farbton),
	# damit alles, was danach aus _rng gezogen wird, an seinem Platz bleibt.
	var arten := [[], [], []]
	var tinten := [[], [], []]
	for i in lagen.size():
		var p: Vector2 = lagen[i][0]
		var h: float = lagen[i][1]
		var dreh := Basis(Vector3.UP, _rng.randf() * TAU)
		var ton := Color.from_hsv(_rng.randf_range(0.22, 0.30), _rng.randf_range(0.45, 0.62), _rng.randf_range(0.30, 0.44))
		var z := _hash(p, 120.0)
		var art := 2 if z < 0.18 and h < 7.5 else (1 if z > 0.7 else 0)
		var masse := Vector3(h * 0.95, h, h * 0.95) if art != 2 else Vector3(h * 0.8, h * 1.1, h * 0.8)
		arten[art].append(Transform3D(dreh.scaled(masse), Vector3(p.x, 0.0, p.y)))
		tinten[art].append(Color.from_hsv(ton.h - 0.02, ton.s * 0.3, 0.88 + (ton.v - 0.37) * 1.4))
	var mat := WeltRequisiten.material(0.9)  # Kronen verfaerben sich im Herbst (AP79), wiegen im Wind (AP94)
	for art in 3:  # AP127: je Art Kacheln mit Sichtweite (vorher ein MultiMesh ueber die Welt: 1,6 Mio. Dreiecke immer im Bild)
		_kacheln_m("Baum_%d" % art, MESHY_LAUBBAUM[art], WeltRequisiten.laubbaum(art), arten[art], tinten[art], mat, 460.0, MESHY_NAH_BAUM, "hoehe", 0.0, false, LAUB_TON)  # text-ok: Knotenname
	for l in lagen:
		var f := CollisionShape3D.new()
		var c := CylinderShape3D.new()
		c.radius = 0.3
		c.height = 3.0
		f.shape = c
		f.position = Vector3(l[0].x, 1.5, l[0].y)
		_kollision.add_child(f)
	statistik["baeume"] = lagen.size()


## Natur (Kap. 05b Nr. 78-81, 85; AP75; Vorschlag Claude 2026-12-02): Waldstuecke mit Nadel- und Laubbaeumen im
## Umland und in Oberdorne, Buesche an Wegraendern, Schilf an Dorne und See, Findlinge auf den Feldern. Eigener Zufall
## mit festem Startwert, damit alles andere bleibt, wo es war. Je Art ein MultiMesh in Kacheln.
var _rng_natur := RandomNumberGenerator.new()
var wald_mitte := Vector2.ZERO  ## erstes Waldstueck, fuer den Bildlauf


func _natur() -> void:
	_rng_natur.seed = 20261202
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var nadel: Array = []
	var nadel_f: Array = []
	var busch: Array = []
	var busch_f: Array = []
	var stein: Array = []
	var stein_f: Array = []
	var schilf: Array = []
	var schilf_f: Array = []
	# Waldstuecke
	var waelder := 0
	var versuche := 0
	while waelder < int(16 * _flaechenfaktor()) and versuche < int(800 * _flaechenfaktor()):
		versuche += 1
		var c := Vector2(_rng_natur.randf_range(mn[0] + 80, mx[0] - 80), _rng_natur.randf_range(mn[1] + 80, mx[1] - 80))
		var region := region_bei(c)
		if region != "" and region != "oberdorne":
			continue
		if _im_wasser(c, 30.0) or _neben_strasse(c, 40.0) or not _frei(c, 40.0):
			continue
		waelder += 1
		if waelder == 1:
			wald_mitte = c
		var r := _rng_natur.randf_range(30.0, 60.0)
		for i in _rng_natur.randi_range(30, 60):
			var p := c + Vector2(_rng_natur.randfn(0.0, r * 0.45), _rng_natur.randfn(0.0, r * 0.45))
			if _im_wasser(p, 4.0) or _neben_strasse(p, 6.0) or not _frei(p, 3.0):
				continue
			var h := _rng_natur.randf_range(7.0, 15.0)
			nadel.append(Transform3D(Basis(Vector3.UP, _rng_natur.randf() * TAU).scaled(Vector3.ONE * h / 10.0), Vector3(p.x, 0, p.y)))
			nadel_f.append(Color.from_hsv(_rng_natur.randf_range(0.30, 0.38), _rng_natur.randf_range(0.40, 0.55), _rng_natur.randf_range(0.55, 0.80)))
			var f := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.3
			cyl.height = 3.0
			f.shape = cyl
			f.position = Vector3(p.x, 1.5, p.y)
			_kollision.add_child(f)
	# Buesche an Wegraendern ausserhalb der Staedte und in Oberdorne/Seegrund
	for s in handstrassen(true):
		for schritt in _schritte(s["linie"], 9.0):
			var p0: Vector2 = schritt[0]
			var region := region_bei(p0)
			if region in ["grauthal_mitte", "lindhafen"] or _rng_natur.randf() < 0.45:
				continue
			var seite := 1.0 if _rng_natur.randf() < 0.5 else -1.0
			var abstand := float(s["breite"]) * 0.5 + (GEHWEG_BREITE + 1.5 if region != "" else 2.5) + _rng_natur.randf_range(0.0, 3.0)
			var p: Vector2 = p0 + (schritt[1] as Vector2).orthogonal() * seite * abstand
			if _im_wasser(p, 1.5) or _quert_strasse(p, s, karte["strassen"]) or not _frei(p, 1.5) or _neben_strasse(p, 1.0):
				continue
			var g := _rng_natur.randf_range(0.7, 1.6)
			busch.append(Transform3D(Basis(Vector3.UP, _rng_natur.randf() * TAU).scaled(Vector3(g, g * _rng_natur.randf_range(0.7, 1.0), g)), Vector3(p.x, 0, p.y)))
			busch_f.append(Color.from_hsv(_rng_natur.randf_range(0.22, 0.32), _rng_natur.randf_range(0.40, 0.60), _rng_natur.randf_range(0.55, 0.85)))
	# Schilf an Fluss und See
	for w in karte["wasser"]:
		var kanten: Array = []
		if w.has("linie"):
			var linie: Array = w["linie"]
			for seite in [-1.0, 1.0]:
				for i in linie.size() - 1:
					var a := Vector2(linie[i][0], linie[i][1])
					var b := Vector2(linie[i + 1][0], linie[i + 1][1])
					var n: Vector2 = (b - a).normalized().orthogonal() * (float(w["breite"]) * 0.5 - 1.2) * seite
					kanten.append([a + n, b + n])
		elif w["id"] == "see":
			var poly: Array = w["polygon"]
			for i in poly.size():
				kanten.append([Vector2(poly[i][0], poly[i][1]), Vector2(poly[(i + 1) % poly.size()][0], poly[(i + 1) % poly.size()][1])])
		for k in kanten:
			var a: Vector2 = k[0]
			var b: Vector2 = k[1]
			var n := maxi(1, int(a.distance_to(b) / 5.0))
			for i in n:
				if _rng_natur.randf() < 0.5:
					continue
				var p := a.lerp(b, (i + _rng_natur.randf()) / n)
				if _neben_strasse(p, 8.0):
					continue
				schilf.append(Transform3D(Basis(Vector3.UP, _rng_natur.randf() * TAU).scaled(Vector3.ONE * _rng_natur.randf_range(0.8, 1.3)), Vector3(p.x, 0.02, p.y)))
				schilf_f.append(Color(1, 1, 1).lerp(Color(1.1, 1.05, 0.8), _rng_natur.randf()))
	# Findlinge
	versuche = 0
	while stein.size() < int(140 * _flaechenfaktor()) and versuche < int(3000 * _flaechenfaktor()):
		versuche += 1
		var p := Vector2(_rng_natur.randf_range(mn[0] + 40, mx[0] - 40), _rng_natur.randf_range(mn[1] + 40, mx[1] - 40))
		var region := region_bei(p)
		if region != "oberdorne" and region != "":
			continue
		if _im_wasser(p, 3.0) or _neben_strasse(p, 5.0) or not _frei(p, 2.0):
			continue
		var g := _rng_natur.randf_range(0.5, 1.8)
		stein.append(Transform3D(Basis(Vector3(_rng_natur.randf(), 1, _rng_natur.randf()).normalized(), _rng_natur.randf() * TAU).scaled(Vector3(g * 1.3, g * 0.8, g)), Vector3(p.x, g * 0.2, p.y)))
		var v := _rng_natur.randf_range(0.5, 0.75)
		stein_f.append(Color(v, v * 0.98, v * 0.94))
	var mat := WeltRequisiten.material(0.9)
	var nadel_teile := _reihum(nadel, nadel_f, 2)  # AP129: je Art zwei Meshy-Formen reihum
	for i in busch.size():
		nahlaub.busch(busch[i], busch_f[i])  # AP157: Blaetter in der Naehe
	var busch_teile := _reihum(busch, busch_f, 2)
	var stein_teile := _reihum(stein, stein_f, 2)
	var nadel_alt := WeltRequisiten.nadelbaum()
	for j in 2:
		_kacheln_m("Natur_Nadelbaum_%d" % j, ["baum_fichte", "baum_kiefer"][j], nadel_alt, nadel_teile[j][0], nadel_teile[j][1], mat, 1200.0, 160.0)  # text-ok: Knotenname
		_kacheln_m("Natur_Busch_%d" % j, ["busch_rund", "busch_bluete"][j], WeltRequisiten.busch(), busch_teile[j][0], busch_teile[j][1], mat, 350.0, 90.0)  # text-ok: Knotenname
		_kacheln_m("Natur_Findling_%d" % j, ["findling_a", "findling_b"][j], WeltRequisiten.findling(), stein_teile[j][0], stein_teile[j][1], mat, 400.0)  # text-ok: Knotenname
	var schilf_meshy := MeshyForm.passend("schilf", WeltRequisiten.schilf())  # AP176: Meshy-Form nur nah  # text-ok: Dateiname
	_kacheln("Natur_Schilf", schilf_meshy if schilf_meshy != null else WeltRequisiten.schilf(), schilf,  # text-ok: Knotenname
		MeshyForm.neutral(schilf_f) if schilf_meshy != null else schilf_f, null if schilf_meshy != null else mat,
		SCHILF_NAH, FERN_KACHEL, 0.0, false, NAH_RAND)  # text-ok: Knotenname
	_kacheln("Natur_Schilf_fern", WeltRequisiten.schilf_fern(), schilf, schilf_f, mat, 300.0, FERN_KACHEL, SCHILF_NAH)  # text-ok: Knotenname
	statistik["natur"] = {"waelder": waelder, "nadelbaeume": nadel.size(), "buesche": busch.size(), "schilf": schilf.size(), "findlinge": stein.size()}


## Felder und Weiden (Kap. 05b Nr. 59, 60; AP77): Rechtecke im Umland und in Oberdorne, Abstand zu Strassen, Wasser und
## Haeusern; als Gebaeudeflaeche eingetragen, damit Baeume und Waelder nicht hineinwachsen. Weiden bekommen einen Zaun.
const FELD_ARTEN := [[Color(0.45, 0.33, 0.22), "acker"], [Color(0.80, 0.68, 0.36), "weizen"], [Color(0.86, 0.80, 0.25), "raps"],
	[Color(0.42, 0.55, 0.28), "weide"], [Color(0.50, 0.58, 0.30), "gruenland"]]
const ACKER_SHADER := preload("res://shader/acker.gdshader")


func _felder() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261203
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var lagen: Array = []
	var zaun: Array = []
	var versuche := 0
	while lagen.size() < int(34 * _flaechenfaktor()) and versuche < int(2500 * _flaechenfaktor()):
		versuche += 1
		var c := Vector2(rng.randf_range(mn[0] + 60, mx[0] - 60), rng.randf_range(mn[1] + 60, mx[1] - 60))
		var region := region_bei(c)
		if region != "" and region != "oberdorne":
			continue
		var g := Vector2(rng.randf_range(60.0, 140.0), rng.randf_range(40.0, 90.0))
		var radius := g.length() * 0.5
		if _im_wasser(c, radius) or _neben_strasse(c, radius + 6.0) or not _frei(c, radius):
			continue
		var winkel := rng.randf_range(-0.3, 0.3) + (PI * 0.5 if rng.randf() < 0.5 else 0.0)
		var art: Array = FELD_ARTEN[rng.randi() % FELD_ARTEN.size()]
		lagen.append([Transform3D(Basis(Vector3.UP, winkel).scaled_local(Vector3(g.x, 1, g.y)), Vector3(c.x, 0.02, c.y)), art[0],
			g.y / rng.randf_range(0.9, 1.6)])
		gebaeude_boxen.append([Vector3(c.x, 0, c.y), g, winkel])
		if art[1] == "weide":
			var basis := Basis(Vector3.UP, winkel)
			for kante in [[Vector2(-0.5, -0.5), Vector2(0.5, -0.5)], [Vector2(0.5, -0.5), Vector2(0.5, 0.5)], [Vector2(0.5, 0.5), Vector2(-0.5, 0.5)], [Vector2(-0.5, 0.5), Vector2(-0.5, -0.5)]]:
				var a3: Vector3 = basis * Vector3(kante[0].x * g.x, 0, kante[0].y * g.y)
				var b3: Vector3 = basis * Vector3(kante[1].x * g.x, 0, kante[1].y * g.y)
				var n := int(a3.distance_to(b3) / 3.0)
				var dreh := _gier3(a3, b3)
				for i in n:
					var q: Vector3 = a3.lerp(b3, (i + 0.5) / n)
					zaun.append(Transform3D(Basis(Vector3.UP, dreh), Vector3(c.x + q.x, 0, c.y + q.y)))
	if lagen.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	mm.mesh = pm
	mm.instance_count = lagen.size()
	for i in lagen.size():
		mm.set_instance_transform(i, lagen[i][0])
		mm.set_instance_color(i, lagen[i][1])
		mm.set_instance_custom_data(i, Color(float(lagen[i][2]), 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Felder"  # text-ok: Knotenname
	mi.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = ACKER_SHADER
	mi.material_override = mat
	add_child(mi)
	var weiss: Array = []
	for i in zaun.size():
		weiss.append(Color.WHITE)
	_kacheln_m("Weidezaun", "weidezaun", WeltRequisiten.weidezaun(), zaun, weiss, WeltRequisiten.material(0.9), 350.0, 0.0, "breite")  # text-ok: Knotenname
	statistik["felder"] = {"felder": lagen.size(), "zaunfelder": zaun.size()}


static func _gier3(a: Vector3, b: Vector3) -> float:
	var d := b - a
	return atan2(-d.z, d.x)


const HUEGEL_TEILE := 6  ## AP176: Ausschnitte des Huegelrings


## Kulisse jenseits der Weltgrenze (Kap. 05b Nr. 83; AP77): grosse Bodenflaeche und ein Ring sanfter Huegel, dahinter
## nimmt der Dunst sie in die Himmelsfarbe. Ohne Kollision: die Randwaende der Welt halten Fahrer davor.
func _hintergrund() -> void:
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var mitte := Vector2((mn[0] + mx[0]) * 0.5, (mn[1] + mx[1]) * 0.5)
	var halb := Vector2((mx[0] - mn[0]) * 0.5, (mx[1] - mn[1]) * 0.5)
	var land := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(halb.x * 2.0 + 6000.0, halb.y * 2.0 + 6000.0)
	land.mesh = pm
	land.position = Vector3(mitte.x, -0.06, mitte.y)
	land.material_override = _shader_mat(BODEN_SHADER, Color(0.36, 0.44, 0.29))
	_boden_textur(land.material_override, "wiese")
	add_child(land)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261204
	var huegel: Array = []
	var farben: Array = []
	var umfang := 4.0 * (halb.x + halb.y) * 2.0
	var n := int(umfang / 260.0)
	for i in n:
		var u := float(i) / n
		var w := u * TAU
		var richtung := Vector2(cos(w), sin(w))
		# Punkt auf dem Rechteckrand, dann nach aussen versetzt
		var s := minf(halb.x / maxf(0.001, absf(richtung.x)), halb.y / maxf(0.001, absf(richtung.y)))
		var p := mitte + richtung * (s + rng.randf_range(250.0, 700.0))
		var r := rng.randf_range(220.0, 520.0)
		var h := rng.randf_range(35.0, 110.0)
		huegel.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled_local(Vector3(r, h, r * rng.randf_range(0.6, 1.0))), Vector3(p.x, -h * 0.35, p.y)))
		farben.append(Color.from_hsv(rng.randf_range(0.20, 0.30), rng.randf_range(0.30, 0.45), rng.randf_range(0.36, 0.48)))
	# AP176: Kuppen statt Kugeln und Ausschnitte statt eines Rings: was hinter der Kamera liegt, faellt weg
	var kuppe := WeltRequisiten.kuppe()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	for teil in HUEGEL_TEILE:
		var von := huegel.size() * teil / HUEGEL_TEILE
		var bis := huegel.size() * (teil + 1) / HUEGEL_TEILE
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = kuppe
		mm.instance_count = bis - von
		for i in range(von, bis):
			mm.set_instance_transform(i - von, huegel[i])
			mm.set_instance_color(i - von, farben[i])
		var mi := MultiMeshInstance3D.new()
		mi.name = "Huegel_%d" % teil  # text-ok: Knotenname
		mi.multimesh = mm
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = 1 << 9  # Ebene 10: Kulisse, die Kartenkamera blendet sie aus
		add_child(mi)
	statistik["huegel"] = huegel.size()


## Gewerbe (Kap. 05b Nr. 43, 44; AP77): Sattelzuege rueckwaerts an Hallen, Reifenstapel vor Werkstaetten.
const LKW_ORTE := ["speditionshof_walbek", "teilehof_grasnick", "bauhof_renk"]
const REIFEN_ORTE := ["reifenhaus_jandt", "werkstatt_kessel", "lackiererei_brauch", "aufbereitung_walbek", "abschleppdienst_lossau",
	"schrottplatz_immen"]
const LKW_FARBEN := [Color(0.85, 0.85, 0.84), Color(0.20, 0.32, 0.55), Color(0.65, 0.15, 0.12), Color(0.25, 0.40, 0.28)]


func _gewerbe() -> void:
	var arten: Dictionary = karte["gebaeudearten"]
	var lkw: Array = []
	var lkw_f: Array = []
	var reifen: Array = []
	for o in karte["orte"]:
		var id: String = o["id"]
		if not ort_positionen.has(id) or o.has("im"):
			continue
		var m: Vector3 = ort_positionen[id]
		var basis := Basis(Vector3.UP, float(ort_drehung[id]))
		var tiefe := float(arten.get(o.get("gebaeude", ""), {}).get("tiefe", 12.0))
		var breite := float(arten.get(o.get("gebaeude", ""), {}).get("breite", 12.0))
		if id in LKW_ORTE:
			for k in 2:  # seitlich an der Halle, Front zur Strasse (vorn ist nur 4 m Platz bis zur Fahrbahn)
				var lokal := Vector3(breite * 0.5 + 2.2 + k * 3.6, 0, tiefe * 0.5 - 9.0)
				lkw.append(Transform3D(basis, m + basis * lokal))
				lkw_f.append(LKW_FARBEN[(hash(id) + k) % LKW_FARBEN.size()])
		if id in REIFEN_ORTE:
			for k in 4:
				var lokal := Vector3((0.5 - 0.06 * k) * breite - 1.2, 0, -tiefe * 0.5 - 1.4 - (k % 2) * 1.0)
				reifen.append(Transform3D(basis * Basis(Vector3.UP, k * 0.7), m + basis * lokal))
	var weiss: Array = []
	for i in reifen.size():
		weiss.append(Color.WHITE)
	_kacheln("Gewerbe_Lkw", WeltRequisiten.sattelzug(), lkw, lkw_f, WeltRequisiten.material(0.6), 600.0)  # text-ok: Knotenname
	_kacheln_m("Gewerbe_Reifen", "reifenstapel", WeltRequisiten.reifenstapel(), reifen, weiss, WeltRequisiten.material(0.9), 250.0)  # text-ok: Knotenname
	statistik["gewerbe"] = {"lkw": lkw.size(), "reifenstapel": reifen.size()}


## Rauch aus dem Schornstein (Kap. 05b Nr. 98, AP80): graue Ballen, die steigen, wachsen und verblassen. Aus, bis
## das Wetter ihn einschaltet (Gruppe "rauch").
func _rauch() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.amount = 14
	p.lifetime = 5.0
	p.direction = Vector3(0.25, 1, 0)
	p.spread = 12.0
	p.initial_velocity_min = 0.7
	p.initial_velocity_max = 1.1
	p.gravity = Vector3(0.15, 0.05, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.0
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 0.4))
	kurve.add_point(Vector2(1, 2.6))
	p.scale_amount_curve = kurve
	var verlauf := Gradient.new()
	verlauf.set_color(0, Color(0.62, 0.62, 0.64, 0.55))
	verlauf.set_color(1, Color(0.80, 0.80, 0.82, 0.0))
	p.color_ramp = verlauf
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 8
	ball.rings = 4
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ball.material = m
	p.mesh = ball
	p.visibility_range_end = 500.0
	p.add_to_group("rauch")
	return p


## Strassendetails (Kap. 05b Nr. 14, 18, 20; AP80): Gelaender an Bruecken, Leitplanken an der Landstrasse ausserhalb der
## Orte, Kanaldeckel in der Fahrspur und Gullys am Bordstein in den Orten.
func _strassendetails() -> void:
	var gel: Array = []
	var planke: Array = []
	var deckel: Array = []
	var gullys: Array = []
	for s in handstrassen(true):
		var halb := float(s["breite"]) * 0.5
		var bruecke: bool = s.get("bruecke", false)
		var land: bool = s.get("belag", "") == "landstrasse"
		var schritt_m := 2.5 if bruecke else 4.0
		var zaehler := 0
		for sch in _schritte(s["linie"], schritt_m):
			zaehler += 1
			var p: Vector2 = sch[0]
			var r: Vector2 = sch[1]
			var n := r.orthogonal()
			var dreh := atan2(-r.y, r.x)
			if bruecke:
				if _quert_strasse(p, s, karte["strassen"]) or not _im_wasser(p, 8.0):
					continue
				for seite: float in [-1.0, 1.0]:
					var q: Vector2 = p + n * seite * (halb + 0.15)
					gel.append(Transform3D(Basis(Vector3.UP, dreh), Vector3(q.x, STRASSE_Y, q.y)))
				continue
			var region := region_bei(p)
			if land and not region in ORTSREGIONEN and not _quert_strasse(p, s, karte["strassen"]):
				for seite: float in [-1.0, 1.0]:
					var q: Vector2 = p + n * seite * (halb + 0.55)
					planke.append(Transform3D(Basis(Vector3.UP, dreh), Vector3(q.x, 0.0, q.y)))
			if region in ORTSREGIONEN and not s.get("platz", false) and not _quert_strasse(p, s, karte["strassen"]):
				if zaehler % 10 == 0:
					var versatz := clampf(halb * 0.5, 1.5, 3.2)
					var q: Vector2 = p + n * versatz * (1.0 if zaehler % 20 == 0 else -1.0)
					deckel.append(Transform3D(Basis(Vector3.UP, _hash(q, 50.0) * TAU), Vector3(q.x, STRASSE_Y + 0.002, q.y)))
				if zaehler % 6 == 3:
					for seite: float in [-1.0, 1.0]:
						var q: Vector2 = p + n * seite * (halb - 0.25)
						gullys.append(Transform3D(Basis(Vector3.UP, dreh + PI * 0.5), Vector3(q.x, STRASSE_Y + 0.002, q.y)))
	var mat := WeltRequisiten.material(0.6)
	for liste in [[gel, "Strasse_Gelaender", WeltRequisiten.gelaender(), 400.0], [planke, "Strasse_Leitplanke", WeltRequisiten.leitplanke(), 400.0],  # text-ok: Knotennamen
			[deckel, "Strasse_Kanaldeckel", WeltRequisiten.kanaldeckel(), 120.0], [gullys, "Strasse_Gully", WeltRequisiten.gully(), 100.0]]:  # text-ok: Knotennamen
		var weiss: Array = []
		for i in (liste[0] as Array).size():
			weiss.append(Color.WHITE)
		_kacheln(liste[1], liste[2], liste[0], weiss, mat, liste[3], FERN_KACHEL if liste[3] <= 150.0 else KACHEL)  # AP176
	statistik["strassendetails"] = {"gelaender": gel.size(), "leitplanken": planke.size(), "kanaldeckel": deckel.size(), "gullys": gullys.size()}


## Leben (Kap. 05b Nr. 91, 92; AP80): Vogelschwaerme ueber Feldern und Hafen (Moewen weiss), Radfahrer auf Promenade,
## Seeweg und Uferschleife. Bewegung im Shader `bewegt.gdshader`, kein Skript je Frame.
const BEWEGT_SHADER := preload("res://shader/bewegt.gdshader")
const RAD_STRASSEN := ["dornepromenade", "seeweg", "uferschleife", "birkenhang"]


func _leben() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261205
	var voegel: Array = []
	var radler: Array = []
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var schwaerme := 0
	var versuche := 0
	while schwaerme < 8 and versuche < 400:
		versuche += 1
		var c := Vector2(rng.randf_range(mn[0] + 100, mx[0] - 100), rng.randf_range(mn[1] + 100, mx[1] - 100))
		var region := region_bei(c)
		if region in ["grauthal_mitte", "lindhafen"]:
			continue
		schwaerme += 1
		var hoehe := rng.randf_range(18.0, 40.0)
		var radius := rng.randf_range(25.0, 60.0)
		for i in rng.randi_range(8, 16):
			voegel.append([Transform3D(Basis(), Vector3(c.x, hoehe, c.y)), Color(0.18, 0.18, 0.2),
				Color(radius + rng.randf_range(-4, 4), rng.randf_range(6.0, 9.0), rng.randf_range(0, 40.0), 0.0)])
	for w in karte["wasser"]:  # Moewen ueber dem Hafenbecken
		if w["id"] == "hafenbecken":
			var poly: Array = w["polygon"]
			var c := Vector2((float(poly[0][0]) + float(poly[2][0])) * 0.5, (float(poly[0][1]) + float(poly[2][1])) * 0.5)
			for i in 14:
				voegel.append([Transform3D(Basis(), Vector3(c.x, rng.randf_range(14.0, 24.0), c.y)), Color(0.95, 0.95, 0.95),
					Color(rng.randf_range(30.0, 70.0), rng.randf_range(5.0, 8.0), rng.randf_range(0, 40.0), 0.0)])
	for s in karte["strassen"]:
		if not s["id"] in RAD_STRASSEN:
			continue
		var halb := float(s["breite"]) * 0.5
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			if l < 40.0:
				continue
			var r := (b - a) / l
			var n := r.orthogonal()
			for k in 2:
				var start: Vector2 = a + r * 8.0 + n * (halb + 0.7)
				var basis := Basis(Vector3.UP, atan2(-r.x, -r.y))  # lokal -Z zeigt entlang der Strecke
				radler.append([Transform3D(basis, Vector3(start.x, GEHWEG_Y, start.y)),
					Color.from_hsv(rng.randf(), 0.6, 0.75), Color(l - 16.0, rng.randf_range(3.5, 5.5), rng.randf_range(0, 200.0), 1.0)])
	for gruppe in [[voegel, WeltRequisiten.vogel(), "Leben_Voegel", 900.0], [radler, WeltRequisiten.radfahrer(), "Leben_Radfahrer", 300.0]]:  # text-ok: Knotennamen
		var lagen: Array = gruppe[0]
		if lagen.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = gruppe[1]
		mm.instance_count = lagen.size()
		for i in lagen.size():
			mm.set_instance_transform(i, lagen[i][0])
			mm.set_instance_color(i, lagen[i][1])
			mm.set_instance_custom_data(i, lagen[i][2])
		mm.custom_aabb = AABB(Vector3(mn[0], -10, mn[1]), Vector3(mx[0] - mn[0], 80, mx[1] - mn[1]))  # bewegt sich im Shader
		var mi := MultiMeshInstance3D.new()
		mi.name = gruppe[2]
		mi.multimesh = mm
		var sm := ShaderMaterial.new()
		sm.shader = BEWEGT_SHADER
		mi.material_override = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	statistik["leben"] = {"voegel": voegel.size(), "radfahrer": radler.size(), "schwaerme": schwaerme}


## See, Rand und Gaerten (Kap. 05b Nr. 51, 54, 55, 74, 75, 87, 88; AP85; Vorschlag Claude 2026-12-02): Bootsstege,
## Strandbad und schaukelnde Segelboote am Nordufer des Sees, Windraeder am noerdlichen Horizont (Kulisse, Rotor dreht
## im Shader), Laermschutzwand an der Landstrasse vor Lindhafen, Kleingartenanlage und Friedhof am Stadtrand.
func _see_und_rand() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261207
	var mat := WeltRequisiten.material(0.8)
	var see: Dictionary = {}
	for w in karte["wasser"]:
		if w["id"] == "see":
			see = w
	var stege: Array = []
	var boote: Array = []
	if not see.is_empty():
		var mn := Vector2(INF, INF)
		var mx := -mn
		for q in see["polygon"]:
			mn = mn.min(Vector2(q[0], q[1]))
			mx = mx.max(Vector2(q[0], q[1]))
		for x in range(int(mn.x) + 120, int(mx.x) - 100, 260):
			var p := Vector2(x, mn.y - 1.0)
			if _neben_strasse(p, 4.0):
				continue
			stege.append(Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0.0, p.y)))  # Steg reicht nach +Z ins Wasser
		for i in 18:
			var p := Vector2(rng.randf_range(mn.x + 60, mx.x - 60), rng.randf_range(mn.y + 40, mx.y - 60))
			boote.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, 0.05, p.y)),
				Color.from_hsv(rng.randf(), 0.25, 0.9), Color(0, rng.randf_range(0.8, 1.4), rng.randf() * 10.0, 2.0)])
		# Strandbad: heller Sandstreifen am Ufer, Liegewiese mit Schirmen
		var strand := Vector2(mn.x + (mx.x - mn.x) * 0.72, mn.y - 14.0)
		if _frei(strand, 20.0):
			var sand := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(90.0, 26.0)
			sand.mesh = pm
			sand.position = Vector3(strand.x, 0.03, strand.y + 1.0)
			sand.material_override = _shader_mat(BODEN_SHADER, Color(0.86, 0.78, 0.58))
			add_child(sand)
			for i in 10:
				var s := strand + Vector2(rng.randf_range(-40, 40), rng.randf_range(-10, 8))
				var schirm := MeshInstance3D.new()
				var k := CylinderMesh.new()
				k.top_radius = 0.02
				k.bottom_radius = 1.4
				k.height = 0.5
				k.radial_segments = 8
				schirm.mesh = k
				schirm.position = Vector3(s.x, 2.1, s.y)
				schirm.add_to_group("sommer")  # AP97: Strandschirme nicht im Winter
				schirm.material_override = _mat(Color.from_hsv(rng.randf(), 0.6, 0.85), 0.7)
				add_child(schirm)
				var stab := _kiste_mit(self, Vector3(0.05, 2.2, 0.05), Vector3(s.x, 1.1, s.y), _mat(Color(0.85, 0.85, 0.85), 0.5))
				stab.name = "Strandschirm"  # text-ok: Knotenname
				stab.add_to_group("sommer")
	var weiss_s: Array = []
	for i in stege.size():
		weiss_s.append(Color.WHITE)
	_kacheln("See_Steg", WeltRequisiten.bootssteg(), stege, weiss_s, mat, 600.0)  # text-ok: Knotenname
	# Windraeder am Horizont im Norden (Ebene 10, nicht auf der Karte)
	var grenze: Array = karte["massstab"]["welt_min"]
	var grenze2: Array = karte["massstab"]["welt_max"]
	var tuerme: Array = []
	var rotoren: Array = []
	for i in 9:
		var p := Vector2(lerpf(float(grenze[0]) + 400.0, float(grenze2[0]) - 400.0, (i + rng.randf_range(-0.3, 0.3)) / 8.0),
			float(grenze[1]) - rng.randf_range(700.0, 1400.0))
		var dreh := Basis(Vector3.UP, PI + rng.randf_range(-0.3, 0.3))
		tuerme.append(Transform3D(dreh, Vector3(p.x, 0, p.y)))
		rotoren.append([Transform3D(dreh, Vector3(p.x, 0, p.y) + dreh * Vector3(0, 81.0, -3.2)), Color.WHITE,
			Color(0, rng.randf_range(0.9, 1.3), rng.randf() * 6.0, 3.0)])
	var wt := MultiMesh.new()
	wt.transform_format = MultiMesh.TRANSFORM_3D
	wt.mesh = WeltRequisiten.windrad_turm()
	wt.instance_count = tuerme.size()
	for i in tuerme.size():
		wt.set_instance_transform(i, tuerme[i])
	var wti := MultiMeshInstance3D.new()
	wti.name = "Kulisse_Windraeder"  # text-ok: Knotenname
	wti.multimesh = wt
	wti.material_override = mat
	wti.layers = 1 << 9
	wti.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wti)
	for gruppe in [[boote, WeltRequisiten.segelboot(), "See_Boote", 1], [rotoren, WeltRequisiten.windrad_rotor(), "Kulisse_Rotoren", 1 << 9]]:  # text-ok: Knotennamen
		var lagen: Array = gruppe[0]
		if lagen.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = gruppe[1]
		mm.instance_count = lagen.size()
		for i in lagen.size():
			mm.set_instance_transform(i, lagen[i][0])
			mm.set_instance_color(i, lagen[i][1])
			mm.set_instance_custom_data(i, lagen[i][2])
		var mi := MultiMeshInstance3D.new()
		mi.name = gruppe[2]
		mi.multimesh = mm
		var sm := ShaderMaterial.new()
		sm.shader = BEWEGT_SHADER
		mi.material_override = sm
		mi.layers = gruppe[3]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	# Laermschutzwand an der Landstrasse im letzten Stueck vor Lindhafen
	var wand: Array = []
	if ort_positionen.has("auktionshalle_lindhafen"):
		var ziel: Vector3 = ort_positionen["auktionshalle_lindhafen"]
		for s in karte["strassen"]:
			if s.get("belag", "") != "landstrasse":
				continue
			for sch in _schritte(s["linie"], 4.0):
				var p: Vector2 = sch[0]
				var r: Vector2 = sch[1]
				var d := p.distance_to(Vector2(ziel.x, ziel.z))
				if d < 250.0 or d > 900.0 or region_bei(p) in ORTSREGIONEN or _quert_strasse(p, s, karte["strassen"]):
					continue
				for seite: float in [-1.0, 1.0]:
					var q: Vector2 = p + r.orthogonal() * seite * (float(s["breite"]) * 0.5 + 3.0)
					wand.append(Transform3D(Basis(Vector3.UP, atan2(-r.y, r.x)), Vector3(q.x, 0, q.y)))
	var weiss_w: Array = []
	for i in wand.size():
		weiss_w.append(Color.WHITE)
	_kacheln("Strasse_Laermschutz", WeltRequisiten.laermschutzwand(), wand, weiss_w, mat, 900.0)  # text-ok: Knotenname
	# Kleingaerten und Friedhof: je ein Feld am Stadtrand von Walbek bzw. Grauthal-Mitte
	var gaerten: Array = []
	var graeber: Array = []
	for auftrag in [["kleingarten", Vector2(-700, 180), Vector2(70, 50)], ["friedhof", Vector2(330, -180), Vector2(60, 46)]]:
		var c: Vector2 = auftrag[1]
		var g: Vector2 = auftrag[2]
		var gefunden := false
		for versatz in [Vector2.ZERO, Vector2(60, 0), Vector2(-60, 0), Vector2(0, 60), Vector2(0, -60), Vector2(120, 0), Vector2(0, 120)]:
			var m: Vector2 = c + versatz
			if _frei(m, g.length() * 0.5) and not _neben_strasse(m, g.length() * 0.5) and not _im_wasser(m, 10.0):
				c = m
				gefunden = true
				break
		if not gefunden:
			continue
		gebaeude_boxen.append([Vector3(c.x, 0, c.y), g, 0.0])
		if auftrag[0] == "kleingarten":
			for x in range(int(-g.x * 0.5) + 5, int(g.x * 0.5) - 3, 9):
				for z in range(int(-g.y * 0.5) + 5, int(g.y * 0.5) - 3, 9):
					gaerten.append(Transform3D(Basis(), Vector3(c.x + x, 0, c.y + z)))
		else:
			var mauer := _mat(Color(0.60, 0.56, 0.50), 0.9)
			for kante in [[Vector3(c.x, 1.0, c.y - g.y * 0.5), Vector3(g.x, 2.0, 0.4)], [Vector3(c.x, 1.0, c.y + g.y * 0.5), Vector3(g.x, 2.0, 0.4)],
					[Vector3(c.x - g.x * 0.5, 1.0, c.y), Vector3(0.4, 2.0, g.y)], [Vector3(c.x + g.x * 0.5, 1.0, c.y), Vector3(0.4, 2.0, g.y)]]:
				_kiste_mit(self, kante[1], kante[0], mauer)
			var kapelle := _kiste_mit(self, Vector3(7.0, 6.0, 10.0), Vector3(c.x, 3.0, c.y + g.y * 0.3), _mat(Color(0.88, 0.86, 0.80), 0.9))
			kapelle.name = "Friedhofskapelle"  # text-ok: Knotenname
			_dach_mit(self, Vector3(7.6, 3.5, 10.6), Vector3(c.x, 6.0, c.y + g.y * 0.3), Color(0.40, 0.22, 0.17))
			for x in range(int(-g.x * 0.5) + 4, int(g.x * 0.5) - 3, 3):
				for z in range(int(-g.y * 0.5) + 4, int(g.y * 0.1), 3):
					graeber.append(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x + x, 0, c.y + z)))
	var w_g: Array = []
	for i in gaerten.size():
		w_g.append(Color.from_hsv(rng.randf(), 0.35, 0.8))
	_kacheln("Rand_Gaerten", WeltRequisiten.gartenlaube(), gaerten, w_g, mat, 500.0)  # text-ok: Knotenname
	var w_f: Array = []
	for i in graeber.size():
		w_f.append(Color.WHITE)
	_kacheln_m("Rand_Graeber", "grabstein", WeltRequisiten.grabstein(), graeber, w_f, mat, 300.0, SCHATTEN_M)  # text-ok: Knotenname, AP176
	statistik["see_rand"] = {"stege": stege.size(), "boote": boote.size(), "windraeder": tuerme.size(), "laermschutz": wand.size(),
		"gaerten": gaerten.size(), "graeber": graeber.size()}


## Sichtsperren (AP84, Recherche R13 "Occluder lassen sich zur Laufzeit bauen"): alle Gebaeude als ein ArrayOccluder3D aus
## leicht verkleinerten Quadern. Was dahinter liegt, zeichnet Godot nicht (Projekteinstellung use_occlusion_culling).
var _verdecker: Array = []  ## [Mitte (Boden), Groesse, Winkel]


func _verdecker_bauen() -> void:
	if _verdecker.is_empty():
		return
	var ecken := PackedVector3Array()
	var indizes := PackedInt32Array()
	var flaechen := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	for v in _verdecker:
		var m: Vector3 = v[0]
		var g: Vector3 = (v[1] as Vector3) * Vector3(0.92, 0.95, 0.92)
		var basis := Basis(Vector3.UP, float(v[2]))
		var start := ecken.size()
		for p in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1),
				Vector3(-1, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]:
			ecken.append(m + basis * Vector3(p.x * g.x * 0.5, p.y * g.y, p.z * g.z * 0.5))
		for f in flaechen:
			indizes.append_array(PackedInt32Array([start + f[0], start + f[1], start + f[2], start + f[0], start + f[2], start + f[3]]))
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(ecken, indizes)
	var oi := OccluderInstance3D.new()
	oi.name = "Verdecker"  # text-ok: Knotenname
	oi.occluder = occ
	add_child(oi)
	statistik["verdecker"] = _verdecker.size()


## AP161: ganz flache Netze (Fahrbahnen, Plaetze, Boden) werfen keinen sichtbaren Schatten; jede Schattenstufe zeichnet
## sie sonst trotzdem noch einmal.
const FLACH_M := 0.02


func _flache_ohne_schatten() -> void:
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):  # text-ok: Klassenname
		if mi.mesh != null and (mi.transform * mi.mesh.get_aabb()).size.y < FLACH_M:  # gedreht: aufrecht stehende Flaechen behalten ihn
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


var regionsschilder: Array[Label3D] = []


## AP174: Namen und Marken der Karte wachsen mit der Welt, sonst sind sie in der 11 km grossen nicht zu lesen.
func kartenfaktor() -> float:
	return (float(karte["massstab"]["welt_max"][1]) - float(karte["massstab"]["welt_min"][1])) / 3400.0


func _regionsnamen(sprache: String) -> void:
	for r in welt.get("regionen", []) + welt.get("gebiete", []).filter(func(g): return g["id"] == "lindhafen"):
		for f in karte["flaechen"]:
			if f["id"] != r["id"]:
				continue
			var mitte := Vector2.ZERO
			for q in f["polygon"]:
				mitte += Vector2(q[0], q[1])
			mitte /= f["polygon"].size()
			var l := Label3D.new()
			l.text = str(r.get("name_" + sprache, r.get("name_de", r["id"])))
			l.position = Vector3(mitte.x, 160, mitte.y)
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.pixel_size = kartenfaktor()
			l.no_depth_test = true
			l.font_size = 64
			l.outline_size = 12
			l.visible = false  # AP160: nur auf der Karte; in der Ferne hingen die Namen sonst am Himmel
			regionsschilder.append(l)
			add_child(l)
