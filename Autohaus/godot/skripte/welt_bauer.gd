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
var _kollision: StaticBody3D
var _rng := RandomNumberGenerator.new()


func baue(p_karte: Dictionary, p_welt: Dictionary, sprache: String = "de") -> void:
	karte = p_karte
	welt = p_welt
	_rng.seed = 20261129
	_sicht_faktor = float(Einstellungen.grafik()["sicht"])
	_kollision = StaticBody3D.new()
	_kollision.name = "Kollision"
	add_child(_kollision)
	_boden()
	_wasser()
	for s in karte["strassen"]:
		_strasse(s)
	_orte(sprache)
	_grundstuecke()
	_fuellbebauung()
	_strassenraum()
	_requisiten()
	_parkende_autos()
	_baeume()
	_regionsnamen(sprache)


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
	for s in karte["strassen"]:
		if abstand_zur_linie(p, s["linie"]) < float(s["breite"]) * 0.5 + rand:
			return true
	return false


func _frei(p: Vector2, radius: float) -> bool:
	for g in gebaeude_boxen:
		var m: Vector3 = g[0]
		var gr: Vector2 = g[1]
		if p.distance_to(Vector2(m.x, m.z)) < radius + maxf(gr.x, gr.y) * 0.6:
			return false
	return true


# ------------------------------------------------------------------ Bausteine
func _mat(farbe: Color, rauheit: float = 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	m.cull_mode = BaseMaterial3D.CULL_DISABLED  # flache Flaechen von oben und unten sichtbar
	return m


const FASSADE := preload("res://shader/fassade.gdshader")
const BODEN_SHADER := preload("res://shader/boden.gdshader")


## Material aus einem Shader mit Grundfarbe (Fassade, Boden); Vorschlag Claude 2026-12-01.
func _shader_mat(shader: Shader, farbe: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("farbe", farbe)
	return m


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
	return mi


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
		for k in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(Vector3(p[k].x, y, p[k].y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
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
		add_child(flaeche)
	var groesse := Vector3(float(mx[0] - mn[0]), 2.0, float(mx[1] - mn[1]))
	_box_kollision(Vector3((mn[0] + mx[0]) * 0.5, -1.0, (mn[1] + mx[1]) * 0.5), groesse, 0.0)
	# Rand der Welt: Waende, damit niemand ins Leere faehrt
	for seite in [[groesse.x, (mn[1] + mx[1]) * 0.5 - groesse.z * 0.5, 0.0], [groesse.x, (mn[1] + mx[1]) * 0.5 + groesse.z * 0.5, 0.0]]:
		_box_kollision(Vector3((mn[0] + mx[0]) * 0.5, 2.0, seite[1]), Vector3(groesse.x, 6.0, 2.0), 0.0)
	for x in [float(mn[0]), float(mx[0])]:
		_box_kollision(Vector3(x, 2.0, (mn[1] + mx[1]) * 0.5), Vector3(2.0, 6.0, groesse.z), 0.0)


func _wasser() -> void:
	var mat := _mat(Color(0.20, 0.36, 0.48), 0.15)
	mat.metallic = 0.3
	var bruecken: Array = karte["strassen"].filter(func(s): return s.get("bruecke", false))
	for w in karte["wasser"]:
		if w.has("polygon"):
			add_child(_polygon_mesh(w["polygon"], 0.03, Color(0.20, 0.36, 0.48), 0.15))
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
	var farbe := Color(0.47, 0.40, 0.30) if feldweg else Color(0.36, 0.37, 0.39)
	var belag := _shader_mat(BODEN_SHADER, farbe)  # Flicken und Spuren, ohne Sandton
	belag.set_shader_parameter("trocken", 1.0 if feldweg else 0.0)
	add_child(_band(s["linie"], float(s["breite"]), STRASSE_Y, belag))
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
		_mittelstreifen(s["linie"])
	statistik["strassen"] += 1


func _mittelstreifen(linie: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var strich := BoxMesh.new()
	strich.size = Vector3(0.15, 0.02, 3.0)
	mm.mesh = strich
	var lagen: Array = []
	for i in linie.size() - 1:
		var a := Vector2(linie[i][0], linie[i][1])
		var b := Vector2(linie[i + 1][0], linie[i + 1][1])
		var l := a.distance_to(b)
		var r := (b - a).normalized()
		var d := 4.0
		while d < l - 2.0:
			var p := a + r * d
			lagen.append(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x, STRASSE_Y + 0.02, p.y)))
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
				Color(art["farbe"][0], art["farbe"][1], art["farbe"][2]))
		gebaeude_boxen.append([Vector3(mitte.x, 0, mitte.y), Vector2(art["breite"], art["tiefe"]), winkel])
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


func _gebaeude(mitte: Vector2, groesse: Vector3, winkel: float, farbe: Color) -> Array:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = groesse
	mi.mesh = m
	mi.material_override = _shader_mat(FASSADE, farbe)  # Fenster je Stockwerk aus dem Shader
	mi.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, groesse.y * 0.5, mitte.y))
	add_child(mi)
	# Dachkante und Fensterband machen aus der Kiste ein Haus
	var dach := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(groesse.x + 0.6, 0.4, groesse.z + 0.6)
	dach.mesh = dm
	dach.material_override = _mat(farbe.darkened(0.35), 0.8)
	dach.transform = Transform3D(Basis(Vector3.UP, winkel), Vector3(mitte.x, groesse.y + 0.2, mitte.y))
	add_child(dach)
	# Eingang mit Vordach statt des frueheren Fensterbands (die Fenster zeichnet jetzt der Fassaden-Shader)
	var fenster := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(minf(2.4, groesse.x * 0.4), minf(2.4, groesse.y * 0.6), 0.12)
	fenster.mesh = fm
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
	l.visibility_range_end = 450.0
	add_child(l)


## Fuellbebauung entlang der Strassen: Dichte, Hoehe und Groesse aus der Region (weltkarte.flaechen.bebauung).
## Grundstuecke der Immobilien-Engine (AP28): eingezaeunte Flaeche an der Strasse, Tor zur Strasse, bei der Halle
## in Lindhafen eine alte Halle, dazu ein Schild (Text setzt die Welt je nach Stand). Vor der Fuellbebauung, damit
## dort nichts anderes steht.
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
	for s in karte["strassen"]:
		if s.get("bruecke", false) or s.get("belag", "") == "feldweg":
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
					gebaeude_boxen.append([Vector3(m.x, 0, m.y), Vector2(br, tf), winkel])
					var farbe := Color.from_hsv(_rng.randf_range(0.02, 0.12), _rng.randf_range(0.15, 0.40), _rng.randf_range(0.38, 0.62))
					var stufe := int(farbe.v * 5) * 10 + int(farbe.h * 40)
					if not je_farbe.has(stufe):
						je_farbe[stufe] = {"farbe": farbe, "lagen": []}
					je_farbe[stufe]["lagen"].append([Transform3D(Basis(Vector3.UP, winkel).scaled(Vector3(br, h, tf)), Vector3(m.x, h * 0.5, m.y)), Vector3(br, h, tf), winkel, Vector3(m.x, h * 0.5, m.y)])
					_haus_details.append({"m": m, "br": br, "tf": tf, "h": h, "winkel": winkel, "region": region,
						"zur_strasse": -rechts * seite, "farbe": farbe})
				d += float(beb["abstand"])
	var wuerfel := BoxMesh.new()
	wuerfel.size = Vector3.ONE
	for stufe in je_farbe:
		var lagen: Array = je_farbe[stufe]["lagen"]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = wuerfel
		mm.instance_count = lagen.size()
		for i in lagen.size():
			mm.set_instance_transform(i, lagen[i][0])
			_box_kollision(lagen[i][3], lagen[i][1], lagen[i][2])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _shader_mat(FASSADE, je_farbe[stufe]["farbe"])  # Fenster auch an den Bloecken
		add_child(mi)
		statistik["gebaeude"] += lagen.size()
	_hausdetails()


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
const PARK_HOECHSTENS := 90
const SATTELDACH_REGIONEN := ["seegrund", "oberdorne"]
const DACHFARBEN := [Color(0.50, 0.24, 0.17), Color(0.42, 0.20, 0.15), Color(0.26, 0.26, 0.28), Color(0.36, 0.30, 0.26)]


static func _hash(p: Vector2, k: float) -> float:
	return fposmod(sin(p.x * 12.9898 + p.y * 78.233 + k * 37.719) * 43758.5453, 1.0)


func _hausdetails() -> void:
	var dach: Array = []
	var dach_farben: Array = []
	var attika: Array = []
	var attika_farben: Array = []
	var aufbau: Array = []
	var sockel: Array = []
	var sockel_farben: Array = []
	var hecke: Array = []
	var hecke_farben: Array = []
	for d in _haus_details:
		var m: Vector2 = d["m"]
		var br: float = d["br"]
		var tf: float = d["tf"]
		var h: float = d["h"]
		var basis := Basis(Vector3.UP, float(d["winkel"]))
		var region: String = d["region"]
		var farbe: Color = d["farbe"]
		sockel.append(Transform3D(basis.scaled(Vector3(br + 0.12, 0.8, tf + 0.12)), Vector3(m.x, 0.4, m.y)))
		sockel_farben.append(farbe.darkened(0.45))
		var sattel: bool = region in SATTELDACH_REGIONEN or (region == "walbek" and h < 9.0 and _hash(m, 1.0) < 0.5)
		if sattel:
			var lang := maxf(br, tf)
			var kurz := minf(br, tf)
			var dreh := basis if br >= tf else basis * Basis(Vector3.UP, PI * 0.5)
			dach.append(Transform3D(dreh.scaled(Vector3(lang + 0.8, kurz * 0.38, kurz + 0.8)), Vector3(m.x, h, m.y)))
			dach_farben.append(DACHFARBEN[int(_hash(m, 2.0) * DACHFARBEN.size()) % DACHFARBEN.size()])
		else:
			attika.append(Transform3D(basis.scaled(Vector3(br + 0.3, 0.6, tf + 0.3)), Vector3(m.x, h + 0.3, m.y)))
			attika_farben.append(Color(0.30, 0.30, 0.32).lerp(farbe, 0.25))
			for k in int(_hash(m, 3.0) * 3.0):  # Lueftung und Technik auf dem Flachdach
				var off := Vector3((_hash(m, 4.0 + k) - 0.5) * br * 0.6, 0, (_hash(m, 7.0 + k) - 0.5) * tf * 0.6)
				var g := Vector3(1.2 + _hash(m, 9.0 + k) * 2.0, 1.0 + _hash(m, 11.0 + k), 1.2 + _hash(m, 13.0 + k) * 1.5)
				aufbau.append(Transform3D(basis.scaled(g), Vector3(m.x, h + g.y * 0.5, m.y) + basis * off))
		if region in PARK_REGIONEN and _hash(m, 21.0) < 0.45:
			# Auto in der Einfahrt neben dem Haus, Nase zur Strasse
			var zs: Vector2 = d["zur_strasse"]
			var entlang := Vector2(-zs.y, zs.x) * (1.0 if _hash(m, 22.0) < 0.5 else -1.0)
			var q: Vector2 = m + entlang * (br * 0.5 + 1.8) + zs * (tf * 0.5 - 2.6)
			_parkplaetze.append([q, atan2(zs.x, zs.y), region])
		if region == "seegrund":
			var s: Vector2 = d["zur_strasse"]
			var q: Vector2 = m + s * (tf * 0.5 + 2.2)
			hecke.append(Transform3D(basis.scaled(Vector3(br * 0.95, 1.2, 0.8)), Vector3(q.x, 0.6, q.y)))
			hecke_farben.append(Color.from_hsv(0.27 + _hash(m, 5.0) * 0.05, 0.45, 0.30 + _hash(m, 6.0) * 0.08))
	var mat := WeltRequisiten.material(0.9)
	var wuerfel := WeltRequisiten.einheitswuerfel()
	_kacheln("Haus_Sockel", wuerfel, sockel, sockel_farben, mat, 900.0)  # text-ok: Knotenname
	_kacheln("Haus_Satteldach", WeltRequisiten.satteldach(), dach, dach_farben, mat, 5000.0)  # text-ok: Knotenname
	_kacheln("Haus_Attika", wuerfel, attika, attika_farben, mat, 5000.0)  # text-ok: Knotenname
	var grau: Array = []
	for i in aufbau.size():
		grau.append(Color(0.55, 0.56, 0.57))
	_kacheln("Haus_Dachaufbau", wuerfel, aufbau, grau, mat, 700.0)  # text-ok: Knotenname
	_kacheln("Haus_Hecke", wuerfel, hecke, hecke_farben, mat, 500.0)  # text-ok: Knotenname
	statistik["hausdetails"] = {"satteldach": dach.size(), "attika": attika.size(), "dachaufbau": aufbau.size(), "hecke": hecke.size()}
	_haus_details.clear()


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
				lagen.append([q, atan2(r.x, r.y), region_bei(p)])
			if zaehler % 9 == 0:
				seite = -seite
	var vorbilder := {}
	var n := 0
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
		var schluessel := typ_id + ":" + farbe
		if not vorbilder.has(schluessel):
			var m := FahrzeugModell.baue(typen[typ_id], Daten.farbe(farbe), {"schmutz": 0.25, "glanz": 0.55}, "", true)
			FahrzeugModell.backe(m)
			vorbilder[schluessel] = m
		var kopie: Node3D = (vorbilder[schluessel] as Node3D).duplicate()
		kopie.name = "Parkend_%d" % n  # text-ok: Knotenname
		kopie.transform = Transform3D(Basis(Vector3.UP, float(l[1]) + PI), Vector3(q.x, 0.0, q.y))  # Modellfront -Z
		_sichtweite(kopie, 160.0 * _sicht_faktor)
		add_child(kopie)
		var typ: Dictionary = typen[typ_id]
		_box_kollision(Vector3(q.x, float(typ["hoehe"]) * 0.5, q.y), Vector3(float(typ["breite"]), float(typ["hoehe"]), float(typ["laenge"])), float(l[1]))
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


func _strassenraum() -> void:
	var gehweg := SurfaceTool.new()
	gehweg.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kante := SurfaceTool.new()
	kante.begin(Mesh.PRIMITIVE_TRIANGLES)
	var laternen: Array = []
	var strassen: Array = karte["strassen"]
	for s in strassen:
		if s.get("belag", "") in ["feldweg", "landstrasse"] or s.get("platz", false) or s.get("bruecke", false):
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
			for k in stuecke:
				var a := a0.lerp(b0, float(k) / stuecke)
				var b := a0.lerp(b0, float(k + 1) / stuecke)
				for seite: float in [-1.0, 1.0]:
					var mitte: Vector2 = (a + b) * 0.5 + n * seite * (halb + GEHWEG_BREITE * 0.5)
					if not region_bei(mitte) in ORTSREGIONEN or _im_wasser(mitte, 1.0) or _quert_strasse(mitte, s, strassen):
						continue
					var i1: Vector2 = n * seite * halb
					var i2: Vector2 = n * seite * (halb + GEHWEG_BREITE)
					_viereck(gehweg, Vector3(a.x + i1.x, GEHWEG_Y, a.y + i1.y), Vector3(b.x + i1.x, GEHWEG_Y, b.y + i1.y),
						Vector3(b.x + i2.x, GEHWEG_Y, b.y + i2.y), Vector3(a.x + i2.x, GEHWEG_Y, a.y + i2.y), Vector3.UP)
					var nach_strasse: Vector3 = Vector3(-n.x * seite, 0, -n.y * seite)
					_viereck(kante, Vector3(a.x + i1.x, STRASSE_Y, a.y + i1.y), Vector3(b.x + i1.x, STRASSE_Y, b.y + i1.y),
						Vector3(b.x + i1.x, GEHWEG_Y, b.y + i1.y), Vector3(a.x + i1.x, GEHWEG_Y, a.y + i1.y), nach_strasse)
					if seite == float(seite_laterne):
						bis_laterne -= a.distance_to(b)
						if bis_laterne <= 0.0:
							var fuss: Vector2 = b + n * seite * (halb + GEHWEG_BREITE - 0.45)
							laternen.append(Transform3D(Basis.looking_at(nach_strasse, Vector3.UP), Vector3(fuss.x, GEHWEG_Y, fuss.y)))
							bis_laterne = LATERNE_ABSTAND
							seite_laterne = -seite_laterne
	var gm := MeshInstance3D.new()
	gm.mesh = gehweg.commit()
	gm.material_override = _shader_mat(BODEN_SHADER, Color(0.62, 0.61, 0.58))
	(gm.material_override as ShaderMaterial).set_shader_parameter("trocken", 0.0)
	add_child(gm)
	var km := MeshInstance3D.new()
	km.mesh = kante.commit()
	km.material_override = _mat(Color(0.74, 0.73, 0.70), 0.85)
	add_child(km)
	if not laternen.is_empty():
		var lmat := _mat(Color(0.26, 0.28, 0.30), 0.45)
		lmat.metallic = 0.5
		_kacheln("Laternen", _laternenmesh(), laternen, [], lmat, 450.0)  # text-ok: Knotenname
	statistik["laternen"] = laternen.size()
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
const ZEBRA_REGIONEN := ["grauthal_mitte", "walbek", "seegrund", "lindhafen"]
var _laternen_orte: Array = []
var _rng_req := RandomNumberGenerator.new()
var _sicht_faktor := 1.0  ## aus der Grafikstufe: Sichtweite der Kleinteile


func _requisiten() -> void:
	_rng_req.seed = 20261201  # eigener Zufall: Baeume und Fuellbebauung bleiben, wo sie waren
	var lagen := {"linde": [], "bank": [], "poller": [], "haltestelle": [], "ortstafel": [], "leitpfosten": [], "strommast": [],
		"heuballen": [], "schild_zebra": [], "schild_tempo": []}
	var zebra := SurfaceTool.new()
	zebra.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leitungen := SurfaceTool.new()
	leitungen.begin(Mesh.PRIMITIVE_LINES)
	var strassen: Array = karte["strassen"]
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
					lagen["ortstafel"].append(Transform3D(Basis.looking_at(-blick, Vector3.UP), Vector3(fuss.x, 0.0, fuss.y)))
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
	lagen["heuballen"] = _heuballen()
	var formen := {"linde": WeltRequisiten.linde(), "bank": WeltRequisiten.bank(), "poller": WeltRequisiten.poller(),
		"haltestelle": WeltRequisiten.haltestelle(), "ortstafel": WeltRequisiten.ortstafel(),
		"leitpfosten": WeltRequisiten.leitpfosten(), "strommast": WeltRequisiten.strommast(), "heuballen": WeltRequisiten.heuballen(),
		"schild_zebra": WeltRequisiten.schild_fussgaenger(), "schild_tempo": WeltRequisiten.schild_tempo()}
	var sicht := {"linde": 600.0, "bank": 220.0, "poller": 200.0, "haltestelle": 350.0, "ortstafel": 350.0, "leitpfosten": 250.0,
		"strommast": 700.0, "heuballen": 450.0, "schild_zebra": 200.0, "schild_tempo": 250.0}
	var anzahl := {}
	var mat := WeltRequisiten.material()
	for art in lagen:
		var liste: Array = lagen[art]
		anzahl[art] = liste.size()
		var farben: Array = []
		for i in liste.size():
			var v := _rng_req.randf_range(0.88, 1.08) if art in ["linde", "heuballen"] else 1.0
			farben.append(Color(v, v, v * (0.95 if art == "linde" else 1.0)))
		_kacheln("Requisit_" + art, formen[art], liste, farben, mat, sicht[art])  # text-ok: Knotenname
	var zm := MeshInstance3D.new()
	zm.name = "Zebrastreifen"
	zm.mesh = zebra.commit()
	zm.material_override = _mat(Color(0.86, 0.86, 0.82), 0.7)
	add_child(zm)
	var lm := MeshInstance3D.new()
	lm.name = "Stromleitungen"
	lm.mesh = leitungen.commit()
	lm.material_override = _mat(Color(0.12, 0.12, 0.12), 0.8)
	add_child(lm)
	statistik["requisiten"] = anzahl


## MultiMesh in Kacheln: Godot misst die Sichtweite von der Mitte einer Instanz aus. Ein MultiMesh ueber die ganze
## Welt hat seine Mitte weit weg und verschwand darum ganz (so fehlten die Laternen aus AP61 im Bild). Je Kachel ein
## eigenes MultiMesh, dann wirkt die Sichtweite je Viertel und spart Zeichenaufrufe in der Ferne.
const KACHEL := 200.0


func _kacheln(name_: String, form: Mesh, lagen_: Array, farben: Array, mat: Material, sicht: float) -> void:
	var gruppen := {}
	for i in lagen_.size():
		var o: Vector3 = (lagen_[i] as Transform3D).origin
		var k := Vector2i(floori(o.x / KACHEL), floori(o.z / KACHEL))
		if not gruppen.has(k):
			gruppen[k] = []
		gruppen[k].append(i)
	for k in gruppen:
		var idx: Array = gruppen[k]
		var mitte := Vector3((k.x + 0.5) * KACHEL, 0, (k.y + 0.5) * KACHEL)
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
		mi.visibility_range_end = sicht * _sicht_faktor + KACHEL * 0.7  # Kachelrand: bis zur Ecke der Kachel noch sichtbar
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


## Liegt ein Gehwegstueck auf einer anderen Strasse (Kreuzung, Einmuendung)? Dann bleibt es weg.
func _quert_strasse(p: Vector2, eigene: Dictionary, strassen: Array) -> bool:
	for t in strassen:
		if t == eigene:
			continue
		if abstand_zur_linie(p, t["linie"]) < float(t["breite"]) * 0.5 + GEHWEG_BREITE + 0.5:
			return true
	return false


func _viereck(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normale: Vector3) -> void:
	# Godot zeichnet im Uhrzeigersinn gewickelte Flaechen als Vorderseite; je Strassenseite dreht sich die Reihenfolge
	st.set_normal(normale)
	var reihe := [a, b, c, a, c, d] if (b - a).cross(c - a).dot(normale) < 0.0 else [a, c, b, a, d, c]
	for v in reihe:
		st.add_vertex(v)


## Eine Laterne: Mast, Ausleger zur Strasse (-Z der Basis), flacher Leuchtenkopf. Ein Mesh fuer das MultiMesh.
func _laternenmesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	var mast := CylinderMesh.new()
	mast.top_radius = 0.06
	mast.bottom_radius = 0.09
	mast.height = 6.0
	mast.radial_segments = 8
	var arm := BoxMesh.new()
	arm.size = Vector3(0.08, 0.08, 1.3)
	var kopf := BoxMesh.new()
	kopf.size = Vector3(0.28, 0.12, 0.55)
	var netz := ArrayMesh.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(mast, 0, Transform3D(Basis(), Vector3(0, 3.0, 0)))
	st.append_from(arm, 0, Transform3D(Basis(), Vector3(0, 5.95, -0.6)))
	st.append_from(kopf, 0, Transform3D(Basis(), Vector3(0, 5.88, -1.3)))
	return st.commit(netz)


## Baeume in Seegrund, Oberdorne und im Umland: Stamm und Krone als zwei MultiMeshes, Stamm mit Kollision.
func _baeume() -> void:
	var lagen: Array = []
	var mn: Array = karte["massstab"]["welt_min"]
	var mx: Array = karte["massstab"]["welt_max"]
	var versuche := 0
	while lagen.size() < 1400 and versuche < 12000:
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
	var stamm := CylinderMesh.new()
	stamm.top_radius = 0.18
	stamm.bottom_radius = 0.25
	stamm.height = 1.0
	stamm.radial_segments = 6
	# Krone aus drei Ballen statt einer Kugel; Gruenton je Baum leicht verschieden (Grafik Durchgang 3)
	var ball := SphereMesh.new()
	ball.radial_segments = 10
	ball.rings = 6
	var krone_st := SurfaceTool.new()
	krone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in [[Vector3(0, 0.05, 0), 0.52], [Vector3(0.24, -0.12, 0.12), 0.40], [Vector3(-0.2, -0.1, -0.16), 0.42], [Vector3(0.05, 0.28, -0.05), 0.34]]:
		# Kugelnormalen (Recherche R13): alle Ballen schattieren wie eine weiche Krone, ohne harte Naehte
		WeltRequisiten.teil(krone_st, ball, Transform3D(Basis().scaled(Vector3.ONE * float(b[1]) * 2.0), b[0]), Color.WHITE,
			Vector3(0, 0.0, 0), 0.75)
	var krone := krone_st.commit()
	for teil in [[stamm, Color(0.32, 0.24, 0.16)], [krone, Color(1, 1, 1)]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = teil[0] == krone
		mm.mesh = teil[0]
		mm.instance_count = lagen.size()
		for i in lagen.size():
			var p: Vector2 = lagen[i][0]
			var h: float = lagen[i][1]
			if teil[0] == stamm:
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(1, h * 0.45, 1)), Vector3(p.x, h * 0.225, p.y)))
			else:
				var dreh := Basis(Vector3.UP, _rng.randf() * TAU)
				mm.set_instance_transform(i, Transform3D(dreh.scaled(Vector3(h * 0.6, h * 0.62, h * 0.6)), Vector3(p.x, h * 0.66, p.y)))
				mm.set_instance_color(i, Color.from_hsv(_rng.randf_range(0.22, 0.30), _rng.randf_range(0.45, 0.62), _rng.randf_range(0.30, 0.44)))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var tm := _mat(teil[1], 0.9)
		tm.vertex_color_use_as_albedo = mm.use_colors
		mi.material_override = tm
		add_child(mi)
	for l in lagen:
		var f := CollisionShape3D.new()
		var c := CylinderShape3D.new()
		c.radius = 0.3
		c.height = 3.0
		f.shape = c
		f.position = Vector3(l[0].x, 1.5, l[0].y)
		_kollision.add_child(f)
	statistik["baeume"] = lagen.size()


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
			l.pixel_size = 0.9
			l.font_size = 64
			l.outline_size = 12
			l.visibility_range_begin = 1100.0  # nur in der Kartenansicht
			add_child(l)
