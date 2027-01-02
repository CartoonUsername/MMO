class_name WeltOrtsbild
extends RefCounted
## Runde 5 der Weltobjekte (Kap. 05b; AP86-AP89; Vorschlag Claude 2026-12-02): die letzten offenen Dinge der
## 100er-Liste. Rathausplatz mit Brunnen, Minikreisel, Cafes mit Markisen und Tischen, Fahrradstaender, Werkstatttore,
## Firmenschilder (grosse Schrift ist nach 05 §3 erlaubt), Klassikerhalle mit Rundbogentor, Gleisreste und Gleisstumpf
## mit altem Gueterwagen, Schlagloecher und Flicken, Einfahrten mit Kies, Doppelgarage, Briefkasten und Bootsanhaenger in
## Seegrund, Uferpromenade, Hohlweg mit Boeschungen und Spurrinnen, Feldkreuz und Wegweiser, Traktoren, Skyline hinter
## Lindhafen, Autobahn auf Stelzen mit Auffahrt, Widerlager-Boeschungen an der Dornebruecke, gepflasterte Parkbuchten.
## Nur Darstellung und Kollision, keine Spielregel. Lagen kommen aus der Karte und einem Hash der Lage (fest je Welt).

var w: WeltBauer
var statistik := {}
var _mat_req: ShaderMaterial
var _tische: Array = []  ## Lagen der Cafetische (AP105: Gaeste auf den Stuehlen)

const MARKISEN := [[Color(0.72, 0.16, 0.13), Color(0.93, 0.91, 0.86)], [Color(0.16, 0.38, 0.28), Color(0.93, 0.91, 0.86)],
	[Color(0.18, 0.28, 0.52), Color(0.95, 0.90, 0.76)]]
const CAFES := ["cafe_dorneblick", "baeckerei_trommer", "imbiss_hebebock"]
const SCHILD_ARTEN := ["werkstatt", "laden", "autohaus"]
const SCHILD_FARBEN := [Color(0.12, 0.22, 0.40), Color(0.50, 0.10, 0.09), Color(0.14, 0.30, 0.20), Color(0.20, 0.18, 0.16)]
const STUHL_FARBEN := [Color(0.85, 0.82, 0.74), Color(0.30, 0.32, 0.34), Color(0.55, 0.38, 0.24), Color(0.20, 0.35, 0.30)]
const GLEIS_SPUR := 1.435


func _init(p_welt: WeltBauer) -> void:
	w = p_welt
	_mat_req = WeltRequisiten.material(0.8)


## Vor Feldern, Baeumen und Strassenmoebeln: Flaechen freihalten, die erst spaeter gebaut werden (Autobahn mit Auffahrt).
func vorab() -> void:
	var mn: Array = w.karte["massstab"]["welt_min"]
	var mx: Array = w.karte["massstab"]["welt_max"]
	var z := float(mn[1])
	while z < float(mx[1]):
		w.gebaeude_boxen.append([Vector3(AUTOBAHN_X + 3.0, 0, z), Vector2(28.0, 28.0), 0.0])
		z += 24.0


func baue(sprache: String) -> void:
	_wohnwege()
	_rathausplatz()
	_minikreisel()
	_ortsfronten(sprache)
	_gleise()
	_fahrbahnschaeden()
	_uferpromenade()
	_hohlweg()
	_wegkreuze()
	_traktoren()
	_skyline()
	_autobahn()
	_widerlager()
	_parkbuchten()
	_menschen()
	_lichtflecken()
	_schneehaufen()
	_nebel()
	_jahreszeit_gruppen()
	w.statistik["ortsbild"] = statistik


# ------------------------------------------------------------------ Hilfen
func _weiss(n: int) -> Array:
	var a: Array = []
	for i in n:
		a.append(Color.WHITE)
	return a


func _knoten(name_: String, lage: Transform3D) -> Node3D:
	var n := Node3D.new()
	n.name = name_
	n.transform = lage
	w.add_child(n)
	return n


func _scheibe(eltern: Node3D, r: float, pos: Vector3, mat: Material, dicke: float = 0.12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = dicke
	c.radial_segments = 24
	c.rings = 1
	mi.mesh = c
	mi.rotation.x = PI * 0.5
	mi.position = pos
	mi.material_override = mat
	eltern.add_child(mi)
	return mi


func _walze(eltern: Node3D, r: float, hoehe: float, pos: Vector3, mat: Material, segmente: int = 16) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = hoehe
	c.radial_segments = segmente
	c.rings = 1
	mi.mesh = c
	mi.position = pos
	mi.material_override = mat
	eltern.add_child(mi)
	return mi


## Streifen entlang einer Linie, seitlich um `versatz` verschoben, mit Vertexfarbe (ein Mesh fuer viele Streifen).
func _streifen(st: SurfaceTool, linie: Array, versatz: float, breite: float, y: float, farbe: Color) -> void:
	for i in linie.size() - 1:
		var a := Vector2(linie[i][0], linie[i][1])
		var b := Vector2(linie[i + 1][0], linie[i + 1][1])
		var r := (b - a).normalized()
		var n := Vector2(-r.y, r.x)
		var p1 := a + n * (versatz - breite * 0.5)
		var p2 := a + n * (versatz + breite * 0.5)
		var p3 := b + n * (versatz + breite * 0.5)
		var p4 := b + n * (versatz - breite * 0.5)
		for p in [p1, p3, p2, p1, p4, p3]:
			st.set_color(farbe)
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3((p as Vector2).x, y, (p as Vector2).y))


func _vertexfarb_mat(rauheit: float, metall: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = rauheit
	m.metallic = metall
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Ein Rechteck (Mitte, Achse entlang, Masse) als Viereck in einen SurfaceTool.
func _rechteck(st: SurfaceTool, mitte: Vector2, entlang: Vector2, laenge: float, breite: float, y: float) -> void:
	var e := entlang.normalized() * laenge * 0.5
	var q := Vector2(-entlang.y, entlang.x).normalized() * breite * 0.5
	var ecken := [mitte - e - q, mitte + e - q, mitte + e + q, mitte - e + q]
	for k in [0, 1, 2, 0, 2, 3]:  # AP145: von oben im Uhrzeigersinn, sonst bleiben die Wohnwege ohne Sonne schwarz
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3((ecken[k] as Vector2).x, y, (ecken[k] as Vector2).y))


func _frei_ohne(p: Vector2, radius: float, ohne: Vector2) -> bool:
	for g in w.gebaeude_boxen:
		var m: Vector3 = g[0]
		if Vector2(m.x, m.z).distance_to(ohne) < 0.5:
			continue
		var gr: Vector2 = g[1]
		if p.distance_to(Vector2(m.x, m.z)) < radius + maxf(gr.x, gr.y) * 0.6:
			return false
	return true


# ------------------------------------------------------------------ Runde 12 (AP104)
## Wohnwege der Siedlungen (AP104; Vorschlag Claude 2026-12-03): Asphalt, in Seegrund Betonpflaster (verkehrsberuhigt),
## helle Rinne an beiden Raendern, Wendehammer am Ende, Laternen im Wechsel links und rechts. Ein Mesh je Belag.
func _wohnwege() -> void:
	if w.wohnwege.is_empty():
		return
	var asphalt := SurfaceTool.new()
	asphalt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pflaster := SurfaceTool.new()
	pflaster.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rinne := SurfaceTool.new()
	rinne.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := WeltBauer.STRASSE_Y + 0.004
	for ww in w.wohnwege:
		var anfang: Vector2 = ww[0]
		var n: Vector2 = ww[1]
		var laenge: float = ww[2]
		var breite: float = ww[4]
		var st: SurfaceTool = pflaster if ww[3] == "seegrund" else asphalt
		var a := anfang - n * 0.8  # etwas in die Strasse hinein, keine Fuge am Strassenrand
		_rechteck(st, a + n * (laenge + 0.8) * 0.5, n, laenge + 0.8, breite, y)
		var ende := anfang + n * laenge
		var teile := 20
		for k in teile:  # Wendehammer: Kreis mit 7 m Halbmesser
			var w1 := TAU * k / teile
			var w2 := TAU * (k + 1) / teile
			for p in [ende, ende + Vector2(sin(w2), cos(w2)) * 7.0, ende + Vector2(sin(w1), cos(w1)) * 7.0]:
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3((p as Vector2).x, y + 0.001, (p as Vector2).y))
		var linie := [[a.x, a.y], [ende.x - n.x * 6.5, ende.y - n.y * 6.5]]
		for seite in [-1.0, 1.0]:
			_streifen(rinne, linie, seite * (breite * 0.5 - 0.2), 0.4, y + 0.003, Color(0.58, 0.57, 0.55))
	for paar in [[asphalt, "Wohnweg_Asphalt", 0.0], [pflaster, "Wohnweg_Pflaster", 1.0]]:  # text-ok: Knotennamen
		var mi := MeshInstance3D.new()
		mi.name = paar[1]
		mi.mesh = (paar[0] as SurfaceTool).commit()
		var mat := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.30, 0.30, 0.31) if paar[2] < 0.5 else Color(0.52, 0.49, 0.45))
		mat.set_shader_parameter("pflaster", paar[2])
		mat.set_shader_parameter("stein", Vector2(0.2, 0.1))
		mi.material_override = mat
		w.add_child(mi)
	var rm := MeshInstance3D.new()
	rm.name = "Wohnweg_Rinne"  # text-ok: Knotenname
	rm.mesh = rinne.commit()
	rm.material_override = _vertexfarb_mat(0.85)
	w.add_child(rm)
	if not w.siedlung_lampen.is_empty():
		w._kacheln("Wohnweg_Laternen", WeltRequisiten.laterne(), w.siedlung_lampen, _weiss(w.siedlung_lampen.size()), WeltRequisiten.metallstoff(), 450.0)  # text-ok: Knotenname
		w.laternen_lagen.append_array(w.siedlung_lampen)
	statistik["wohnwege"] = {"wege": w.wohnwege.size(), "laternen": w.siedlung_lampen.size()}


# ------------------------------------------------------------------ AP86 Grauthal-Mitte
## Rathausplatz (Nr. 30): Granitplatten vor dem Portal, runder Brunnen mit Schale und Wasserspiel (im Winter aus),
## vier Baenke im Kreis und zwei Linden.
func _rathausplatz() -> void:
	if not w.wahrzeichen_lagen.has("rathaus"):
		return
	var m: Vector2 = w.wahrzeichen_lagen["rathaus"][0]
	var basis := Basis(Vector3.UP, float(w.wahrzeichen_lagen["rathaus"][1]))
	var mitte := Vector3(m.x, 0, m.y) + basis * Vector3(0, 0, -19.0)
	var platz := MeshInstance3D.new()
	platz.name = "Rathausplatz"  # text-ok: Knotenname
	var pm := PlaneMesh.new()
	pm.size = Vector2(38.0, 17.0)
	platz.mesh = pm
	platz.transform = Transform3D(basis, mitte + Vector3(0, 0.07, 0))
	var belag := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.62, 0.60, 0.56))
	belag.set_shader_parameter("pflaster", 1.0)
	belag.set_shader_parameter("stein", Vector2(0.6, 0.4))
	platz.material_override = belag
	w.add_child(platz)
	var b := _knoten("Brunnen", Transform3D(basis, mitte))  # text-ok: Knotenname
	var stein := w._mat(Color(0.66, 0.63, 0.58), 0.85)
	_walze(b, 3.4, 0.5, Vector3(0, 0.3, 0), stein, 28)
	var rand := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 3.05
	t.outer_radius = 3.5
	t.rings = 28
	t.ring_segments = 6
	rand.mesh = t
	rand.scale = Vector3(1, 0.8, 1)
	rand.position = Vector3(0, 0.6, 0)
	rand.material_override = stein
	b.add_child(rand)
	var wasser := StandardMaterial3D.new()
	wasser.albedo_color = Color(0.16, 0.27, 0.30)
	wasser.roughness = 0.04
	wasser.metallic = 0.2
	_walze(b, 3.1, 0.04, Vector3(0, 0.56, 0), wasser, 28)
	_walze(b, 0.35, 1.7, Vector3(0, 1.3, 0), stein, 12)
	var schale := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.0
	c.bottom_radius = 0.45
	c.height = 0.32
	c.radial_segments = 20
	schale.mesh = c
	schale.position = Vector3(0, 2.2, 0)
	schale.material_override = stein
	b.add_child(schale)
	_walze(b, 0.92, 0.03, Vector3(0, 2.36, 0), wasser, 20)
	var kugel := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.22
	s.height = 0.44
	s.radial_segments = 10  # AP131
	s.rings = 5
	kugel.mesh = s
	kugel.position = Vector3(0, 2.6, 0)
	kugel.material_override = stein
	b.add_child(kugel)
	for i in 4:  # Baenke im Kreis, Blick zum Brunnen
		var wk := TAU * (i + 0.5) / 4.0
		var p := Vector3(sin(wk) * 7.5, 0.07, cos(wk) * 7.5)
		var bank := MeshInstance3D.new()
		bank.mesh = WeltRequisiten.bank()
		bank.transform = Transform3D(Basis.looking_at(-p.normalized() * Vector3(1, 0, 1), Vector3.UP), p)
		bank.material_override = _mat_req
		b.add_child(bank)
		w.baenke_lagen.append(b.transform * bank.transform)  # AP105: Sitzende
	for x in [-15.0, 15.0]:
		var linde := MeshInstance3D.new()
		linde.mesh = WeltRequisiten.linde()
		linde.position = Vector3(x, 0.07, -3.0)
		linde.material_override = _mat_req
		b.add_child(linde)
	FahrzeugModell.backe_teil(b)
	w._box_kollision(mitte + Vector3(0, 0.5, 0), Vector3(6.8, 1.0, 6.8), basis.get_euler().y)
	for teil in [[Vector3(0, 2.4, 0), 0.92, 0.88, 0.8, 0.5, 90], [Vector3(0, 2.7, 0), 0.02, 0.0, 2.6, 2.6, 50]]:
		var sp := CPUParticles3D.new()  # Wasser: Ring von der Schale und Strahl aus der Mitte
		sp.position = teil[0]
		sp.amount = int(teil[5])
		sp.lifetime = 0.55 if float(teil[1]) > 0.5 else 0.9
		sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		sp.emission_ring_axis = Vector3.UP
		sp.emission_ring_radius = float(teil[1]) + 0.001
		sp.emission_ring_inner_radius = float(teil[2])
		sp.emission_ring_height = 0.0
		sp.direction = Vector3.UP
		sp.spread = 25.0 if float(teil[1]) > 0.5 else 4.0
		sp.initial_velocity_min = float(teil[3])
		sp.initial_velocity_max = float(teil[4]) + 0.4
		sp.gravity = Vector3(0, -9.8, 0)
		var tropfen := SphereMesh.new()
		tropfen.radius = 0.03
		tropfen.height = 0.06
		tropfen.radial_segments = 4
		tropfen.rings = 2
		var tm := StandardMaterial3D.new()
		tm.albedo_color = Color(0.85, 0.92, 0.98, 0.6)
		tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tropfen.material = tm
		sp.mesh = tropfen
		sp.visibility_range_end = 120.0
		sp.add_to_group("brunnen")
		b.add_child(sp)
	statistik["brunnen"] = 1


## Minikreisel (Nr. 15) mit ueberfahrbarer, gepflasterter Mittelinsel, Ringmarkierung, Asphaltrund und je Zufahrt
## Kreisverkehrszeichen ueber "Vorfahrt gewaehren".
func _minikreisel() -> void:
	var asphalt := w._shader_mat(WeltBauer.BODEN_SHADER, Color(0.36, 0.37, 0.39))
	asphalt.set_shader_parameter("trocken", 0.0)
	var insel_mat := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.55, 0.45, 0.38))
	insel_mat.set_shader_parameter("pflaster", 1.0)
	insel_mat.set_shader_parameter("kopfstein", 1.0)
	insel_mat.set_shader_parameter("stein", Vector2(0.14, 0.12))
	var anzahl := 0
	for k in w.karte.get("verkehr", {}).get("kreisel", []):
		var p := Vector2(float(k[0]), float(k[1]))
		var n := _knoten("Minikreisel_%d" % anzahl, Transform3D(Basis(), Vector3(p.x, 0, p.y)))  # text-ok: Knotenname
		var rund := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 11.5
		c.bottom_radius = 11.5
		c.height = 0.02
		c.radial_segments = 40
		rund.mesh = c
		rund.position = Vector3(0, WeltBauer.STRASSE_Y - 0.016, 0)
		rund.material_override = asphalt
		n.add_child(rund)
		var insel := MeshInstance3D.new()
		var ic := CylinderMesh.new()
		ic.top_radius = 3.4
		ic.bottom_radius = 4.2
		ic.height = 0.12
		ic.radial_segments = 32
		insel.mesh = ic
		insel.position = Vector3(0, WeltBauer.STRASSE_Y + 0.06, 0)
		insel.material_override = insel_mat
		n.add_child(insel)
		var ring := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 4.35
		t.outer_radius = 4.6
		t.rings = 40
		t.ring_segments = 4
		ring.mesh = t
		ring.scale = Vector3(1, 0.05, 1)
		ring.position = Vector3(0, WeltBauer.STRASSE_Y + 0.004, 0)
		ring.material_override = w._mat(Color(0.88, 0.88, 0.84), 0.6)
		n.add_child(ring)
		var schilder := Node3D.new()
		n.add_child(schilder)
		for d in _zufahrten(p):
			var dv: Vector2 = d[0]
			var halb: float = d[1]
			var rechts := Vector2(dv.y, -dv.x)  # rechts der ankommenden Fahrt (Richtung -dv)
			var q: Vector2 = dv * 13.0 + rechts * (halb + 1.0)
			var s := Node3D.new()
			s.transform = Transform3D(Basis(Vector3.UP, atan2(-dv.x, -dv.y)), Vector3(q.x, 0, q.y))
			schilder.add_child(s)
			w._kiste_mit(s, Vector3(0.07, 2.9, 0.07), Vector3(0, 1.45, 0.04), w._mat(Color(0.62, 0.63, 0.65), 0.5))
			_scheibe(s, 0.36, Vector3(0, 2.55, -0.02), w._mat(Color(0.10, 0.30, 0.65), 0.6), 0.03)
			for i in 3:  # drei Pfeile im Kreis
				var wp := TAU * i / 3.0
				var pf := w._kiste_mit(s, Vector3(0.22, 0.06, 0.02), Vector3(sin(wp) * 0.2, 2.55 + cos(wp) * 0.2, -0.045), w._mat(Color(0.95, 0.95, 0.95), 0.6))
				pf.rotation.z = -wp
			var dreieck := MeshInstance3D.new()
			var dc := CylinderMesh.new()
			dc.top_radius = 0.42
			dc.bottom_radius = 0.42
			dc.height = 0.03
			dc.radial_segments = 3
			dreieck.mesh = dc
			dreieck.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.85, -0.02))  # Spitze nach unten
			dreieck.material_override = w._mat(Color(0.80, 0.12, 0.10), 0.6)
			s.add_child(dreieck)
			var innen := MeshInstance3D.new()
			var ic2 := CylinderMesh.new()
			ic2.top_radius = 0.3
			ic2.bottom_radius = 0.3
			ic2.height = 0.035
			ic2.radial_segments = 3
			innen.mesh = ic2
			innen.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.85, -0.03))
			innen.material_override = w._mat(Color(0.95, 0.95, 0.93), 0.6)
			s.add_child(innen)
		FahrzeugModell.backe_teil(schilder)
		anzahl += 1
	statistik["minikreisel"] = anzahl


## Richtungen, in die von p aus Strassen weggehen: [Richtung, halbe Breite].
func _zufahrten(p: Vector2) -> Array:
	var aus: Array = []
	for s in w.karte["strassen"]:
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) > 0.5:
				continue
			for ende in [a, b]:
				if (ende as Vector2).distance_to(p) > 1.0:
					var d: Vector2 = ((ende as Vector2) - p).normalized()
					var neu := true
					for v in aus:
						if (v[0] as Vector2).dot(d) > 0.95:
							neu = false
					if neu:
						aus.append([d, float(s["breite"]) * 0.5])
	return aus


## Fronten der Orte (Nr. 27, 31, 36, 45, 65): Vorplatz als Pflaster bis zum Gehweg, Markisen an Laeden, Tische vor und
## neben den Cafes, offene Tore an Werkstaetten, Werkzeugwagen und Oelfaesser bei Kessel, Firmenschilder mit dem Namen,
## Fahrradstaender vor Aemtern und Laeden, Klassikerhalle in Backstein mit Rundbogentor und Satteldach.
func _ortsfronten(sprache: String) -> void:
	var arten: Dictionary = w.karte["gebaeudearten"]
	var tische: Array = []
	var tisch_farben: Array = []
	var staender: Array = []
	var schirme: Array = []
	var vorplatz := SurfaceTool.new()
	vorplatz.begin(Mesh.PRIMITIVE_TRIANGLES)
	var schilder := 0
	for o in w.karte["orte"]:
		var id: String = o["id"]
		if o.has("im") or not w.ort_positionen.has(id) or o["gebaeude"] == "hof" or id.begins_with("zweigbetrieb_"):
			continue
		var art_id: String = o["gebaeude"]
		var art: Dictionary = arten[art_id]
		var b := float(art["breite"])
		var t := float(art["tiefe"])
		var h := float(art["hoehe"])
		var mitte: Vector3 = w.ort_positionen[id]
		var basis := Basis(Vector3.UP, float(w.ort_drehung[id]))
		var lage := Transform3D(basis, mitte)
		var vorn := -t * 0.5
		var m2 := Vector2(mitte.x, mitte.z)
		var region := w.region_bei(m2)
		var zahl := WeltBauer._hash(m2, 70.0)
		var n := _knoten("Front_" + id, lage)  # text-ok: Knotenname
		if art_id in ["laden", "amt", "werkstatt", "autohaus"] and region in WeltBauer.ORTSREGIONEN:
			var zs := Vector2((basis * Vector3(0, 0, -1)).x, (basis * Vector3(0, 0, -1)).z)
			var vm := m2 + zs * (t * 0.5 + 0.8)
			_rechteck(vorplatz, vm, Vector2(-zs.y, zs.x), b, 1.6, 0.09)
		if art_id == "laden":
			_markise(n, b, h, vorn, MARKISEN[int(zahl * 3.0) % 3])
		if id in CAFES:
			for i in 4:
				var x := -b * 0.36 + i * b * 0.72 / 3.0
				tische.append(lage * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0.0, vorn - 1.0)))
				tisch_farben.append(STUHL_FARBEN[(i + int(zahl * 7.0)) % STUHL_FARBEN.size()])
			for k in 6:  # Freisitz neben dem Haus
				var p := Vector3(b * 0.5 + 2.4 + (k % 2) * 2.6, 0.0, vorn + 1.4 + floorf(k / 2.0) * 2.8)
				if not w._frei(Vector2((lage * p).x, (lage * p).z), 0.5) and k > 1:
					continue
				tische.append(lage * Transform3D(Basis(Vector3.UP, 0.3 * k), p))
				tisch_farben.append(STUHL_FARBEN[(k + int(zahl * 5.0)) % STUHL_FARBEN.size()])
				if k % 2 == 0:
					schirme.append(lage * (p + Vector3(1.3, 0, 0)))
		if art_id == "werkstatt":
			_werkstatttore(n, b, vorn, id == "werkstatt_kessel")
		if art_id in SCHILD_ARTEN and not id.begins_with("nordkranz"):
			_firmenschild(n, w._name_von(id, sprache), b, h - 1.1, vorn, SCHILD_FARBEN[int(zahl * 4.0) % 4])
			schilder += 1
		if art_id in ["amt", "laden"] and region in ["grauthal_mitte", "walbek", "seegrund"]:
			staender.append(lage * Transform3D(Basis(), Vector3(b * 0.5 - 3.0, 0.0, vorn - 0.8)))
		if id == "klassikerhalle_oberdorne":
			_klassikerhalle(n, id, b, t, h, vorn)
			_firmenschild(n, w._name_von(id, sprache), b, 11.0, vorn - 0.05, Color(0.16, 0.14, 0.12))
			schilder += 1
		FahrzeugModell.backe_teil(n)
	var vp := MeshInstance3D.new()
	vp.name = "Vorplaetze"  # text-ok: Knotenname
	vp.mesh = vorplatz.commit()
	var pf := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.58, 0.56, 0.53))
	pf.set_shader_parameter("pflaster", 1.0)
	pf.set_shader_parameter("stein", Vector2(0.3, 0.3))
	vp.material_override = pf
	w.add_child(vp)
	w._kacheln_m("Cafe_Tische", "cafe_tisch", WeltRequisiten.cafe_tisch(), tische, tisch_farben, _mat_req, 160.0, 25.0)  # text-ok: Knotenname, AP176: Meshy-Tisch nur nah
	_tische = tische  # AP105: Gaeste
	w._kacheln_m("Fahrradstaender", "fahrradstaender", WeltRequisiten.fahrradstaender(), staender, _weiss(staender.size()), _mat_req, 160.0)  # text-ok: Knotenname
	var sn := _knoten("Cafe_Schirme", Transform3D())  # text-ok: Knotenname
	for i in schirme.size():
		var p: Vector3 = schirme[i]
		w._kiste_mit(sn, Vector3(0.05, 2.3, 0.05), p + Vector3(0, 1.15, 0), w._mat(Color(0.85, 0.85, 0.85), 0.5))
		var dach := MeshInstance3D.new()
		var k := CylinderMesh.new()
		k.top_radius = 0.02
		k.bottom_radius = 1.5
		k.height = 0.5
		k.radial_segments = 8
		dach.mesh = k
		dach.position = p + Vector3(0, 2.35, 0)
		dach.material_override = w._mat(Color(0.90, 0.88, 0.80) if i % 2 == 0 else Color(0.70, 0.18, 0.14), 0.8)
		sn.add_child(dach)
	FahrzeugModell.backe_teil(sn)
	statistik["fronten"] = {"tische": tische.size(), "fahrradstaender": staender.size(), "schilder": schilder, "schirme": schirme.size()}


## Markise ueber der Ladenfront: geneigte Bahn in zwei Farben gestreift, Volant an der Vorderkante.
func _markise(n: Node3D, b: float, h: float, vorn: float, farben: Array) -> void:
	var breite := b - 2.0
	var oben := minf(3.4, h * 0.38)
	var tiefe := 1.7
	var neigung := 0.32
	var streifen := maxi(4, int(breite / 0.55))
	for i in streifen:
		var x := -breite * 0.5 + (i + 0.5) * breite / streifen
		var mi := w._kiste_mit(n, Vector3(breite / streifen, 0.04, tiefe), Vector3.ZERO, w._mat(farben[i % 2], 0.9))
		mi.transform = Transform3D(Basis(Vector3.RIGHT, -neigung), Vector3(x, oben - sin(neigung) * tiefe * 0.5, vorn - cos(neigung) * tiefe * 0.5))
	w._kiste_mit(n, Vector3(breite, 0.25, 0.03), Vector3(0, oben - sin(neigung) * tiefe - 0.12, vorn - cos(neigung) * tiefe), w._mat(farben[0], 0.9))
	w._kiste_mit(n, Vector3(breite, 0.1, 0.12), Vector3(0, oben + 0.02, vorn - 0.06), w._mat(Color(0.30, 0.31, 0.33), 0.6))


## Werkstatt (Nr. 36): zwei offene Tore mit aufgerolltem Rolltor und gelben Hebebuehnen-Saeulen; bei Kessel dazu ein
## roter Werkzeugwagen und blaue Oelfaesser.
func _werkstatttore(n: Node3D, b: float, vorn: float, kessel: bool) -> void:
	var dunkel := w._mat(Color(0.06, 0.06, 0.07), 0.9)
	var rahmen := w._mat(Color(0.45, 0.47, 0.50), 0.6)
	var gelb := w._mat(Color(0.85, 0.65, 0.12), 0.6)
	for x in [-b * 0.25, b * 0.25]:
		w._kiste_mit(n, Vector3(4.2, 4.0, 0.08), Vector3(x, 2.0, vorn - 0.05), dunkel)
		w._kiste_mit(n, Vector3(4.5, 0.6, 0.3), Vector3(x, 4.3, vorn - 0.15), rahmen)
		for s in [-1.4, 1.4]:
			w._kiste_mit(n, Vector3(0.25, 2.0, 0.2), Vector3(x + s, 1.0, vorn - 0.12), gelb)
	if kessel:
		var wagen := Vector3(b * 0.25 + 3.0, 0, vorn - 1.0)
		var rot := w._mat(Color(0.72, 0.12, 0.10), 0.5)
		w._kiste_mit(n, Vector3(0.8, 0.85, 0.5), wagen + Vector3(0, 0.6, 0), rot)
		for k in 4:
			w._kiste_mit(n, Vector3(0.7, 0.02, 0.01), wagen + Vector3(0, 0.35 + k * 0.2, -0.255), w._mat(Color(0.75, 0.76, 0.78), 0.4))
		w._kiste_mit(n, Vector3(0.84, 0.04, 0.54), wagen + Vector3(0, 1.04, 0), w._mat(Color(0.2, 0.2, 0.21), 0.7))
		for q in [Vector3(-0.3, 0.08, -0.18), Vector3(0.3, 0.08, -0.18), Vector3(-0.3, 0.08, 0.18), Vector3(0.3, 0.08, 0.18)]:
			var rolle := _walze(n, 0.08, 0.06, wagen + q, dunkel, 8)
			rolle.rotation.z = PI * 0.5
		var blau := w._mat(Color(0.12, 0.25, 0.50), 0.5)
		for i in 3:
			_walze(n, 0.3, 0.9, Vector3(-b * 0.5 + 1.0 + i * 0.66, 0.45, vorn - 0.7), blau, 12)


## Firmenschild (Nr. 45): Tafel mit heller Leiste und dem Namen in grosser Schrift (ohne echte Marken).
func _firmenschild(n: Node3D, text: String, b: float, y: float, vorn: float, farbe: Color) -> void:
	var breite := minf(b - 2.0, 0.42 * text.length() + 1.4)
	w._kiste_mit(n, Vector3(breite, 1.1, 0.15), Vector3(0, y, vorn - 0.08), w._mat(farbe, 0.6))
	w._kiste_mit(n, Vector3(breite + 0.1, 0.12, 0.17), Vector3(0, y - 0.6, vorn - 0.09), w._mat(Color(0.85, 0.85, 0.86), 0.5))
	var l := Label3D.new()
	l.text = text
	l.font_size = 72
	l.pixel_size = 0.0085
	l.modulate = Color(0.97, 0.96, 0.92)
	l.outline_size = 0
	l.rotation_degrees = Vector3(0, 180, 0)  # Label3D zeigt nach +Z, die Front nach -Z
	l.position = Vector3(0, y, vorn - 0.17)
	l.visibility_range_end = 160.0
	n.add_child(l)


## Klassikerhalle (Nr. 65): alte Maschinenhalle in Backstein, Satteldach mit Giebel zur Strasse, grosses Rundbogentor
## aus Holz mit Laibung und vier Bogenfenster.
func _klassikerhalle(n: Node3D, id: String, b: float, t: float, h: float, vorn: float) -> void:
	var ziegel := w._shader_mat(WeltBauer.FASSADE, Color(0.55, 0.30, 0.22))
	ziegel.set_shader_parameter("ziegel_anteil", 1.0)
	ziegel.set_shader_parameter("geschoss", 6.0)
	ziegel.set_shader_parameter("achse", 5.0)
	var teile: Array = w.ort_gebaeude.get(id, [])
	if not teile.is_empty() and teile[0] is MeshInstance3D:
		(teile[0] as MeshInstance3D).material_override = ziegel
	w._dach_mit(n, Vector3(b + 0.8, 7.0, t + 0.8), Vector3(0, h + 0.2, 0), Color(0.40, 0.38, 0.37))
	var dach: Node3D = n.get_child(n.get_child_count() - 1)
	dach.transform = Transform3D(Basis(Vector3.UP, PI * 0.5).scaled_local(Vector3(t + 0.8, 7.0, b + 0.8)), Vector3(0, h + 0.2, 0))
	var laibung := w._mat(Color(0.66, 0.40, 0.28), 0.9)
	var holz := w._mat(Color(0.24, 0.16, 0.10), 0.85)
	var leiste := w._mat(Color(0.33, 0.23, 0.15), 0.85)
	var glas := w._mat(Color(0.16, 0.20, 0.24), 0.2)
	var tb := 9.0
	var th := 5.5
	w._kiste_mit(n, Vector3(tb + 1.4, th, 0.12), Vector3(0, th * 0.5, vorn - 0.06), laibung)
	_scheibe(n, tb * 0.5 + 0.7, Vector3(0, th, vorn - 0.06), laibung)
	w._kiste_mit(n, Vector3(tb, th, 0.14), Vector3(0, th * 0.5, vorn - 0.1), holz)
	_scheibe(n, tb * 0.5, Vector3(0, th, vorn - 0.1), holz, 0.14)
	for i in 9:
		w._kiste_mit(n, Vector3(0.08, th, 0.03), Vector3(-tb * 0.5 + 0.5 + i * (tb - 1.0) / 8.0, th * 0.5, vorn - 0.19), leiste)
	w._kiste_mit(n, Vector3(tb, 0.18, 0.04), Vector3(0, 2.6, vorn - 0.2), leiste)
	for x in [-22.0, -14.0, 14.0, 22.0]:
		w._kiste_mit(n, Vector3(3.2, 3.6, 0.1), Vector3(x, 4.3, vorn - 0.05), laibung)
		_scheibe(n, 1.6, Vector3(x, 6.1, vorn - 0.05), laibung, 0.1)
		w._kiste_mit(n, Vector3(2.4, 3.4, 0.12), Vector3(x, 4.4, vorn - 0.09), glas)
		_scheibe(n, 1.2, Vector3(x, 6.1, vorn - 0.09), glas, 0.12)
		w._kiste_mit(n, Vector3(0.08, 4.6, 0.03), Vector3(x, 4.9, vorn - 0.17), leiste)


# ------------------------------------------------------------------ AP87 Walbek
## Gleisreste (Nr. 13) als Rillenschienen im Belag, schraeg ueber die Walbeker Strasse und die Rangiergasse entlang;
## dahinter der Gleisstumpf (Nr. 46) auf Schotter mit Schwellen, einem alten Gueterwagen und Prellbock.
func _gleise() -> void:
	var gasse: Dictionary = {}
	for s in w.karte["strassen"]:
		if s["id"] == "rangiergasse":
			gasse = s
	if gasse.is_empty():
		return
	var a := Vector2(gasse["linie"][0][0], gasse["linie"][0][1])
	var e := Vector2(gasse["linie"][-1][0], gasse["linie"][-1][1])
	var r := (e - a).normalized()
	var n := Vector2(-r.y, r.x)
	var achse := a + n * 1.0
	var linie := [[achse.x + n.x * 16.0 - r.x * 30.0, achse.y + n.y * 16.0 - r.y * 30.0], [achse.x + r.x * 12.0, achse.y + r.y * 12.0],
		[e.x + n.x * 1.0 + r.x * 2.5, e.y + n.y * 1.0 + r.y * 2.5]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for seite in [-1.0, 1.0]:
		_streifen(st, linie, seite * GLEIS_SPUR * 0.5, 0.08, WeltBauer.STRASSE_Y + 0.006, Color(0.58, 0.58, 0.60))
		_streifen(st, linie, seite * (GLEIS_SPUR * 0.5 - 0.07), 0.05, WeltBauer.STRASSE_Y + 0.005, Color(0.08, 0.08, 0.08))
	var mi := MeshInstance3D.new()
	mi.name = "Gleisreste"  # text-ok: Knotenname
	mi.mesh = st.commit()
	mi.material_override = _vertexfarb_mat(0.35, 0.6)
	w.add_child(mi)
	statistik["gleisreste_m"] = int(Vector2(linie[0][0], linie[0][1]).distance_to(Vector2(linie[1][0], linie[1][1])) + Vector2(linie[1][0], linie[1][1]).distance_to(Vector2(linie[2][0], linie[2][1])))
	# Gleisstumpf: 24 m hinter dem Ende der Gasse
	var anfang: Vector2 = e + n * 1.0 + r * 3.0
	var mitte := anfang + r * 12.0
	if not w._frei(mitte, 7.0) or w._im_wasser(mitte, 2.0):
		statistik["gleisstumpf"] = 0
		return
	var knoten := _knoten("Gleisstumpf", Transform3D(Basis(Vector3.UP, atan2(-r.x, -r.y)), Vector3(mitte.x, 0, mitte.y)))  # text-ok: Knotenname
	var schotter := w._mat(Color(0.46, 0.44, 0.41), 1.0)
	var holz := w._mat(Color(0.28, 0.22, 0.17), 0.9)
	var stahl := w._mat(Color(0.40, 0.33, 0.28), 0.6)
	w._kiste_mit(knoten, Vector3(3.4, 0.3, 24.0), Vector3(0, 0.15, 0), schotter)
	for i in 36:
		w._kiste_mit(knoten, Vector3(2.6, 0.14, 0.24), Vector3(0, 0.36, -11.5 + i * 0.66), holz)
	for x in [-GLEIS_SPUR * 0.5, GLEIS_SPUR * 0.5]:
		w._kiste_mit(knoten, Vector3(0.07, 0.15, 24.0), Vector3(x, 0.5, 0), stahl)
	# Prellbock am Ende (-Z): Schienenboecke, rot-weisser Balken, zwei Puffer zum Gleis
	var pb := -11.6
	for x in [-GLEIS_SPUR * 0.5, GLEIS_SPUR * 0.5]:
		var strebe := w._kiste_mit(knoten, Vector3(0.12, 0.12, 1.8), Vector3(x, 0.95, pb - 0.4), stahl)
		strebe.rotation.x = 0.7
		w._kiste_mit(knoten, Vector3(0.14, 1.0, 0.14), Vector3(x, 0.9, pb - 0.1), stahl)
	for i in 5:
		w._kiste_mit(knoten, Vector3(0.6, 0.45, 0.3), Vector3(-1.2 + i * 0.6, 1.15, pb + 0.1), w._mat(Color(0.80, 0.12, 0.10) if i % 2 == 0 else Color(0.92, 0.92, 0.90), 0.7))
	for x in [-0.85, 0.85]:
		var puffer := _walze(knoten, 0.2, 0.4, Vector3(x, 1.15, pb + 0.45), w._mat(Color(0.12, 0.12, 0.12), 0.6), 10)
		puffer.rotation.x = PI * 0.5
	# alter Gueterwagen, rostrot, mit Schiebetuer und zwei Drehgestellen
	var rost := w._mat(Color(0.42, 0.20, 0.15), 0.9)
	w._kiste_mit(knoten, Vector3(2.9, 2.6, 11.0), Vector3(0, 2.45, 2.5), rost)
	w._kiste_mit(knoten, Vector3(3.0, 0.2, 11.2), Vector3(0, 3.85, 2.5), w._mat(Color(0.30, 0.30, 0.30), 0.8))
	w._kiste_mit(knoten, Vector3(3.0, 0.3, 11.4), Vector3(0, 1.05, 2.5), w._mat(Color(0.12, 0.12, 0.12), 0.8))
	for seite in [-1.0, 1.0]:
		w._kiste_mit(knoten, Vector3(0.05, 2.2, 3.0), Vector3(seite * 1.47, 2.4, 2.5), w._mat(Color(0.36, 0.17, 0.13), 0.9))
		for z in [-1.4, 0.0, 5.0, 6.4]:
			var rad := _walze(knoten, 0.45, 0.12, Vector3(seite * 0.72, 0.9, z), w._mat(Color(0.15, 0.13, 0.12), 0.7), 12)
			rad.rotation.z = PI * 0.5
	FahrzeugModell.backe_teil(knoten)
	var basis := Basis(Vector3.UP, atan2(-r.x, -r.y))
	w._box_kollision(Vector3(mitte.x, 2.0, mitte.y) + basis * Vector3(0, 0, 2.5), Vector3(3.0, 4.0, 11.4), atan2(-r.x, -r.y))
	w._box_kollision(Vector3(mitte.x, 0.8, mitte.y) + basis * Vector3(0, 0, pb), Vector3(3.0, 1.6, 1.2), atan2(-r.x, -r.y))
	w.gebaeude_boxen.append([Vector3(mitte.x, 0, mitte.y), Vector2(3.4, 24.0), atan2(-r.x, -r.y)])
	statistik["gleisstumpf"] = 1


## Fahrbahnschaeden (Nr. 19): Schlagloecher und Flickstellen auf den Strassen in Walbek, Pfuetzenmulden im Hohlweg.
func _fahrbahnschaeden() -> void:
	var loecher: Array = []
	var loch_farben: Array = []
	var flicken: Array = []
	var strassen: Array = w.handstrassen(true)
	for s in strassen:
		if s.get("bruecke", false) or s.get("platz", false):
			continue
		var feldweg: bool = s.get("belag", "") == "feldweg"
		var halb := float(s["breite"]) * 0.5
		for sch in w._schritte(s["linie"], 3.0):
			var p: Vector2 = sch[0]
			var r: Vector2 = sch[1]
			if not feldweg and w.region_bei(p) != "walbek":
				continue
			if w._quert_strasse(p, s, strassen):
				continue
			var z := WeltBauer._hash(p, 80.0)
			var q: Vector2 = p + Vector2(-r.y, r.x) * (WeltBauer._hash(p, 81.0) - 0.5) * halb * 1.2
			if z < (0.12 if feldweg else 0.035):
				var gross := Vector3(0.6 + WeltBauer._hash(p, 82.0) * 0.9, 1.0, 0.5 + WeltBauer._hash(p, 83.0) * 0.8)
				loecher.append(Transform3D(Basis(Vector3.UP, WeltBauer._hash(p, 84.0) * TAU).scaled_local(gross), Vector3(q.x, WeltBauer.STRASSE_Y + 0.002, q.y)))
				w.schlagloch_eintragen(q, 0.5 * maxf(gross.x, gross.z), 0.6 if feldweg else 1.0)
				loch_farben.append(Color(1.0, 0.85, 0.7) if feldweg else Color.WHITE)
			elif not feldweg and z > 0.955:
				var gross := Vector3(1.2 + WeltBauer._hash(p, 85.0) * 2.0, 1.0, 2.0 + WeltBauer._hash(p, 86.0) * 3.5)
				flicken.append(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)).scaled_local(gross), Vector3(q.x, WeltBauer.STRASSE_Y + 0.001, q.y)))
	w._kacheln("Strasse_Schlagloch", WeltRequisiten.schlagloch(), loecher, loch_farben, _mat_req, 160.0)  # text-ok: Knotenname
	w._kacheln("Strasse_Flicken", WeltRequisiten.flicken(), flicken, _weiss(flicken.size()), _mat_req, 200.0)  # text-ok: Knotenname
	statistik["schaeden"] = {"loecher": loecher.size(), "flicken": flicken.size()}


# ------------------------------------------------------------------ AP88 Seegrund und Oberdorne
## Einfahrten der Villen in Seegrund (Nr. 49, 50, 52, 56): Doppelgarage neben dem Haus mit Kies davor, Kies unter dem
## Stellplatz, dort ohne Auto oft ein Bootsanhaenger, Briefkasten und Gartenlaterne an der Einfahrt. Gleiche Regel fuer
## den Stellplatz wie in _hausdetails (Hash 21/22).
func einfahrten(details: Array) -> void:
	var garagen: Array = []
	var garagen_farben: Array = []
	var kies: Array = []
	var pfosten: Array = []
	var anhaenger: Array = []
	var anh_farben: Array = []
	for d in details:
		if d["region"] != "seegrund":
			continue
		var m: Vector2 = d["m"]
		var br: float = d["br"]
		var tf: float = d["tf"]
		var zs: Vector2 = d["zur_strasse"]
		var entlang := Vector2(-zs.y, zs.x)
		var auto: bool = WeltBauer._hash(m, 21.0) < 0.45
		var auto_seite := 1.0 if WeltBauer._hash(m, 22.0) < 0.5 else -1.0
		var g_seite := -auto_seite
		var dreh := atan2(-zs.x, -zs.y)  # -Z zur Strasse
		var basis := Basis(Vector3.UP, dreh)
		var g: Vector2 = m + entlang * g_seite * (br * 0.5 + 3.8) + zs * (tf * 0.5 - 3.0)
		if _frei_ohne(g, 3.2, m) and not w._neben_strasse(g, 3.6) and not w._im_wasser(g, 2.0):
			garagen.append(Transform3D(basis, Vector3(g.x, 0, g.y)))
			garagen_farben.append((d["farbe"] as Color).lightened(0.35))
			var k: Vector2 = m + entlang * g_seite * (br * 0.5 + 3.8) + zs * (tf * 0.5 + 1.3)
			kies.append(Transform3D(basis.scaled_local(Vector3(6.6, 0.04, 2.6)), Vector3(k.x, 0.02, k.y)))
			w.gebaeude_boxen.append([Vector3(g.x, 0, g.y), Vector2(6.4, 6.0), dreh])
			w._box_kollision(Vector3(g.x, 1.4, g.y), Vector3(6.4, 2.8, 6.0), dreh)
			var bp: Vector2 = m + entlang * g_seite * (br * 0.5 + 0.4) + zs * (tf * 0.5 + 2.2)
			pfosten.append(Transform3D(Basis(Vector3.UP, dreh + (0.0 if g_seite > 0 else PI)), Vector3(bp.x, 0, bp.y)))
		var s: Vector2 = m + entlang * auto_seite * (br * 0.5 + 1.8) + zs * (tf * 0.5 - 1.4)
		kies.append(Transform3D(basis.scaled_local(Vector3(3.2, 0.04, 8.0)), Vector3(s.x, 0.02, s.y)))
		if not auto and WeltBauer._hash(m, 24.0) < 0.6:
			var q: Vector2 = m + entlang * auto_seite * (br * 0.5 + 1.8) + zs * (tf * 0.5 - 2.4)
			anhaenger.append(Transform3D(basis, Vector3(q.x, 0, q.y)))
			anh_farben.append(Color(0.95, 0.95, 0.95) if WeltBauer._hash(m, 25.0) < 0.6 else Color(0.85, 0.88, 0.95))
			w._box_kollision(Vector3(q.x, 0.8, q.y), Vector3(2.0, 1.6, 6.0), dreh)
	var kies_farben: Array = []
	for i in kies.size():
		kies_farben.append(Color(0.70, 0.66, 0.58).lerp(Color(0.62, 0.60, 0.56), WeltBauer._hash(Vector2(i, 3), 26.0)))
	var wuerfel := WeltRequisiten.einheitswuerfel()
	w._kacheln("Einfahrt_Kies", wuerfel, kies, kies_farben, _mat_req, 400.0)  # text-ok: Knotenname
	w._kacheln("Einfahrt_Garage", WeltRequisiten.doppelgarage(), garagen, garagen_farben, _mat_req, 700.0)  # text-ok: Knotenname
	w._kacheln("Einfahrt_Pfosten", WeltRequisiten.gartenpfosten(), pfosten, _weiss(pfosten.size()), _mat_req, 140.0)  # text-ok: Knotenname
	w._kacheln("Einfahrt_Bootsanhaenger", WeltRequisiten.bootsanhaenger(), anhaenger, anh_farben, _mat_req, 250.0)  # text-ok: Knotenname
	statistik["einfahrten"] = {"garagen": garagen.size(), "kies": kies.size(), "pfosten": pfosten.size(), "bootsanhaenger": anhaenger.size()}


## Uferpromenade (Nr. 53) am Nordufer des Sees vor der Uferschleife: Pflasterweg, Gelaender zum Wasser (an den Stegen
## offen), Baenke mit Blick auf den See und Laternen.
func _uferpromenade() -> void:
	var see: Dictionary = {}
	for wa in w.karte["wasser"]:
		if wa["id"] == "see":
			see = wa
	var schleife: Dictionary = {}
	for s in w.karte["strassen"]:
		if s["id"] == "uferschleife":
			schleife = s
	if see.is_empty() or schleife.is_empty():
		return
	var ufer := INF
	for q in see["polygon"]:
		ufer = minf(ufer, float(q[1]))
	var x0 := INF
	var x1 := -INF
	for q in schleife["linie"]:
		x0 = minf(x0, float(q[0]))
		x1 = maxf(x1, float(q[0]))
	x0 -= 30.0
	x1 += 20.0
	var z := ufer - 8.0
	var weg := MeshInstance3D.new()
	weg.name = "Uferpromenade"  # text-ok: Knotenname
	var pm := PlaneMesh.new()
	pm.size = Vector2(x1 - x0, 3.6)
	weg.mesh = pm
	weg.position = Vector3((x0 + x1) * 0.5, 0.07, z)
	var belag := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.68, 0.64, 0.57))
	belag.set_shader_parameter("pflaster", 1.0)
	belag.set_shader_parameter("stein", Vector2(0.3, 0.15))
	weg.material_override = belag
	w.add_child(weg)
	var stege: Array = []
	for x in range(-380, 1200, 260):  # wie _see_und_rand: Stege alle 260 m
		stege.append(float(x))
	var gel: Array = []
	var baenke: Array = []
	var laternen: Array = []
	var x := x0 + 1.25
	var i := 0
	while x < x1 - 1.0:
		var am_steg := false
		for sx in stege:
			if absf(x - float(sx)) < 2.6:
				am_steg = true
		if not am_steg:
			gel.append(Transform3D(Basis(), Vector3(x, 0.07, z + 2.4)))
		if i % 10 == 4 and not am_steg:
			baenke.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.07, z + 1.2)))
		if i % 8 == 0:
			laternen.append(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.07, z - 2.2)))
		x += 2.5
		i += 1
	w._kacheln("Promenade_Gelaender", WeltRequisiten.gelaender(), gel, _weiss(gel.size()), WeltRequisiten.material(0.6), 300.0)  # text-ok: Knotenname
	w._kacheln("Promenade_Baenke", WeltRequisiten.bank(), baenke, _weiss(baenke.size()), _mat_req, 220.0)  # text-ok: Knotenname
	w.baenke_lagen.append_array(baenke)  # AP105: Sitzende
	w._kacheln("Promenade_Laternen", WeltRequisiten.laterne(), laternen, _weiss(laternen.size()), WeltRequisiten.metallstoff(), 450.0)  # text-ok: Knotenname
	w.laternen_lagen.append_array(laternen)
	statistik["promenade"] = {"laenge_m": int(x1 - x0), "gelaender": gel.size(), "baenke": baenke.size(), "laternen": laternen.size()}


## Hohlweg zum Schartenhof (Nr. 68): lehmige Spurrinnen mit Grasnarbe in der Mitte, beidseits Boeschungen bis 1,9 m
## (an der Einmuendung frei). Ein Mesh fuer die Spuren, eins fuer die Boeschungen (Wiesenshader).
func _hohlweg() -> void:
	var weg: Dictionary = {}
	for s in w.karte["strassen"]:
		if s["id"] == "hohlweg_schartenhof":
			weg = s
	if weg.is_empty():
		return
	var linie: Array = weg["linie"]
	var halb := float(weg["breite"]) * 0.5
	var spuren := SurfaceTool.new()
	spuren.begin(Mesh.PRIMITIVE_TRIANGLES)
	for seite in [-1.0, 1.0]:
		_streifen(spuren, linie, seite * 0.78, 0.45, WeltBauer.STRASSE_Y + 0.004, Color(0.30, 0.24, 0.18))
	_streifen(spuren, linie, 0.0, 0.55, WeltBauer.STRASSE_Y + 0.004, Color(0.36, 0.42, 0.24))
	var sm := MeshInstance3D.new()
	sm.name = "Hohlweg_Spuren"  # text-ok: Knotenname
	sm.mesh = spuren.commit()
	sm.material_override = _vertexfarb_mat(0.95)
	w.add_child(sm)
	var profil := [[halb + 0.1, 0.0], [halb + 1.0, 0.55], [halb + 2.5, 1.5], [halb + 4.5, 1.9], [halb + 6.5, 0.0]]
	var boe := SurfaceTool.new()
	boe.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start := Vector2(linie[0][0], linie[0][1])
	var stuecke := 0
	for sch in w._schritte(linie, 4.0):
		var p: Vector2 = sch[0]
		var r: Vector2 = sch[1]
		if p.distance_to(start) < 18.0:
			continue
		var n := Vector2(-r.y, r.x)
		for seite in [-1.0, 1.0]:
			var mitte_b: Vector2 = p + n * seite * (halb + 3.5)
			if not w._frei(mitte_b, 2.0) or w._im_wasser(mitte_b, 1.0):
				continue
			var a0: Vector2 = p - r * 2.05
			var a1: Vector2 = p + r * 2.05
			for k in profil.size() - 1:
				var u0: float = profil[k][0]
				var h0: float = profil[k][1]
				var u1: float = profil[k + 1][0]
				var h1: float = profil[k + 1][1]
				var v := [Vector3(a0.x + n.x * seite * u0, h0, a0.y + n.y * seite * u0), Vector3(a1.x + n.x * seite * u0, h0, a1.y + n.y * seite * u0),
					Vector3(a1.x + n.x * seite * u1, h1, a1.y + n.y * seite * u1), Vector3(a0.x + n.x * seite * u1, h1, a0.y + n.y * seite * u1)]
				var nrm: Vector3 = ((v[1] as Vector3) - (v[0] as Vector3)).cross((v[3] as Vector3) - (v[0] as Vector3)).normalized()
				if nrm.y < 0.0:
					nrm = -nrm
					v = [v[0], v[3], v[2], v[1]]
				for idx in [0, 2, 1, 0, 3, 2]:
					boe.set_normal(nrm)
					boe.add_vertex(v[idx])
			stuecke += 1
	var bm := MeshInstance3D.new()
	bm.name = "Hohlweg_Boeschung"  # text-ok: Knotenname
	bm.mesh = boe.commit()
	var gras := w._shader_mat(WeltBauer.BODEN_SHADER, Color(0.33, 0.42, 0.26))
	gras.set_shader_parameter("blumen", 1.0)
	bm.material_override = gras
	w.add_child(bm)
	if bm.mesh.get_surface_count() > 0:  # AP93: Boeschungen mit Kollision (vorher fuhr man hindurch)
		var form := CollisionShape3D.new()
		form.shape = bm.mesh.create_trimesh_shape()
		w._kollision.add_child(form)
	statistik["hohlweg_boeschung_stuecke"] = stuecke


## Feldkreuz und Wegweiser (Nr. 67) an den Abzweigen in Oberdorne, dazu eine Bank am Kreuz.
func _wegkreuze() -> void:
	var kreuze: Array = []
	var weiser: Array = []
	var baenke: Array = []
	var punkte: Array = []
	for s in w.karte["strassen"]:
		if w.region_bei(Vector2(s["linie"][0][0], s["linie"][0][1])) != "oberdorne":
			continue
		if s["id"] in ["hohlweg_schartenhof", "bockwiesen"]:
			punkte.append(Vector2(s["linie"][0][0], s["linie"][0][1]))
	for jv in punkte:
		var j: Vector2 = jv
		var kreuz_lage: Variant = null
		for i in 16:
			var wk := TAU * i / 16.0 + 0.2
			for rad in [9.0, 12.0]:
				var q: Vector2 = j + Vector2(cos(wk), sin(wk)) * float(rad)
				if w._neben_strasse(q, 1.8) or not w._frei(q, 1.5) or w._im_wasser(q, 1.0):
					continue
				var zur := (j - q).normalized()
				var lage := Transform3D(Basis(Vector3.UP, atan2(-zur.x, -zur.y)), Vector3(q.x, 0, q.y))
				if kreuz_lage == null:
					kreuz_lage = lage
					kreuze.append(lage)
					baenke.append(lage * Transform3D(Basis(), Vector3(1.6, 0, -0.4)))
					w._box_kollision(Vector3(q.x, 1.0, q.y), Vector3(0.9, 2.0, 0.9), 0.0)
				elif q.distance_to(Vector2((kreuz_lage as Transform3D).origin.x, (kreuz_lage as Transform3D).origin.z)) > 6.0 and weiser.size() < kreuze.size():
					weiser.append(lage)
				break
	var holz := WeltRequisiten.material(0.85)
	w._kacheln("Land_Feldkreuz", WeltRequisiten.feldkreuz(), kreuze, _weiss(kreuze.size()), holz, 400.0)  # text-ok: Knotenname
	w._kacheln("Land_Wegweiser", WeltRequisiten.wegweiser(), weiser, _weiss(weiser.size()), holz, 300.0)  # text-ok: Knotenname
	w._kacheln("Land_Bank", WeltRequisiten.bank(), baenke, _weiss(baenke.size()), holz, 200.0)  # text-ok: Knotenname
	w.baenke_lagen.append_array(baenke)  # AP105: Sitzende
	statistik["wegkreuze"] = {"kreuze": kreuze.size(), "wegweiser": weiser.size()}


## Traktoren (Nr. 66) auf dem Hohlweg: fahren langsam hin und zurueck (Bewegung im Shader, Art 1).
func _traktoren() -> void:
	var lagen: Array = []
	var farben := [Color(0.25, 0.45, 0.20), Color(0.70, 0.16, 0.10), Color(0.20, 0.35, 0.60)]
	var k := 0
	for s in w.karte["strassen"]:
		if s.get("belag", "") != "feldweg":
			continue
		var linie: Array = s["linie"]
		for i in linie.size() - 1:
			var a := Vector2(linie[i][0], linie[i][1])
			var b := Vector2(linie[i + 1][0], linie[i + 1][1])
			var l := a.distance_to(b)
			if l < 60.0:
				continue
			var r := (b - a) / l
			var n := r.orthogonal()
			var start: Vector2 = a + r * 12.0 + n * 0.8
			lagen.append([Transform3D(Basis(Vector3.UP, atan2(-r.x, -r.y)), Vector3(start.x, WeltBauer.STRASSE_Y, start.y)),
				farben[k % farben.size()], Color(l - 24.0, 2.6 + 0.4 * (k % 3), float(k) * 70.0, 1.0)])
			k += 1
	if lagen.is_empty():
		return
	var mn: Array = w.karte["massstab"]["welt_min"]
	var mx: Array = w.karte["massstab"]["welt_max"]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = WeltRequisiten.traktor()
	mm.instance_count = lagen.size()
	for i in lagen.size():
		mm.set_instance_transform(i, lagen[i][0])
		mm.set_instance_color(i, lagen[i][1])
		mm.set_instance_custom_data(i, lagen[i][2])
	mm.custom_aabb = AABB(Vector3(mn[0], -10, mn[1]), Vector3(float(mx[0]) - float(mn[0]), 40, float(mx[1]) - float(mn[1])))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Leben_Traktoren"  # text-ok: Knotenname
	mi.multimesh = mm
	var sm := ShaderMaterial.new()
	sm.shader = WeltBauer.BEWEGT_SHADER
	mi.material_override = sm
	mi.visibility_range_end = 900.0
	w.add_child(mi)
	statistik["traktoren"] = lagen.size()


# ------------------------------------------------------------------ AP89 Lindhafen und Rand
## Hochhaus-Silhouette (Nr. 70) hinter Lindhafen am westlichen Horizont: Bloecke mit Fassadenshader (Fenster leuchten
## abends), Kulisse auf Ebene 10 (nicht in der Kartenansicht), ohne Schatten.
func _skyline() -> void:
	var mn: Array = w.karte["massstab"]["welt_min"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261208
	var gruppen := {}
	var farben := [Color(0.62, 0.64, 0.66), Color(0.55, 0.58, 0.62), Color(0.70, 0.68, 0.64)]
	var zahl := 0
	for i in 34:
		var x := float(mn[0]) - rng.randf_range(450.0, 1400.0)
		var z := rng.randf_range(-1100.0, 900.0)
		var hoehe := rng.randf_range(35.0, 150.0) * (1.4 if absf(z + 100.0) < 450.0 else 0.8)
		var g := Vector3(rng.randf_range(22.0, 45.0), hoehe, rng.randf_range(22.0, 45.0))
		var f := i % farben.size()
		if not gruppen.has(f):
			gruppen[f] = []
		gruppen[f].append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)).scaled_local(g), Vector3(x, hoehe * 0.5, z)))
		zahl += 1
	var wuerfel := BoxMesh.new()
	wuerfel.size = Vector3.ONE
	for f in gruppen:
		var lagen: Array = gruppen[f]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = wuerfel
		mm.instance_count = lagen.size()
		for i in lagen.size():
			mm.set_instance_transform(i, lagen[i])
		var mi := MultiMeshInstance3D.new()
		mi.name = "Kulisse_Skyline_%d" % int(f)  # text-ok: Knotenname
		mi.multimesh = mm
		var fassade := w._shader_mat(WeltBauer.FASSADE, farben[f])
		fassade.set_shader_parameter("geschoss", 3.6)
		fassade.set_shader_parameter("achse", 3.0)
		fassade.set_shader_parameter("ziegel_anteil", 0.0)
		mi.material_override = fassade
		mi.layers = 1 << 9
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(mi)
	statistik["skyline"] = zahl


## Autobahn auf Stelzen (Nr. 73) quer durchs Umland zwischen Walbek und Lindhafen, mit Auffahrt von der Landstrasse
## (Rampe auf einem Erddamm; an der Landstrasse gesperrt, die Autobahn ist Kulisse) und fahrenden Autos (Shader, Art 4).
const AUTOBAHN_X := -2550.0
const AUTOBAHN_Y := 6.8
const AUTOBAHN_BREITE := 24.0


func _autobahn() -> void:
	var mn: Array = w.karte["massstab"]["welt_min"]
	var mx: Array = w.karte["massstab"]["welt_max"]
	var z0 := float(mn[1]) - 300.0
	var z1 := float(mx[1]) + 300.0
	var laenge := z1 - z0
	var land: Dictionary = {}
	for s in w.handstrassen():
		if s.get("belag", "") == "landstrasse":
			land = s
	var n := _knoten("Autobahn", Transform3D(Basis(), Vector3(AUTOBAHN_X, 0, (z0 + z1) * 0.5)))  # text-ok: Knotenname
	var beton := w._mat(Color(0.64, 0.64, 0.62), 0.9)
	w._kiste_mit(n, Vector3(AUTOBAHN_BREITE, 1.2, laenge), Vector3(0, AUTOBAHN_Y + 0.6, 0), beton)
	var belag := w._mat(Color(0.30, 0.31, 0.33), 0.9)
	w._kiste_mit(n, Vector3(AUTOBAHN_BREITE - 1.0, 0.05, laenge), Vector3(0, AUTOBAHN_Y + 1.22, 0), belag)
	for x in [-AUTOBAHN_BREITE * 0.5 + 0.3, -0.3, 0.3, AUTOBAHN_BREITE * 0.5 - 0.3]:  # Schutzwaende und Mittelwand
		w._kiste_mit(n, Vector3(0.5, 0.9, laenge), Vector3(x, AUTOBAHN_Y + 1.65, 0), beton)
	for x in [-11.0, -5.5, 5.5, 11.0]:  # Randlinien hell
		w._kiste_mit(n, Vector3(0.15, 0.02, laenge), Vector3(x, AUTOBAHN_Y + 1.26, 0), w._mat(Color(0.85, 0.85, 0.82), 0.7))
	var pfeiler: Array = []
	var z := z0 + 20.0
	while z < z1:
		var p := Vector2(AUTOBAHN_X, z)
		if land.is_empty() or WeltBauer.abstand_zur_linie(p, land["linie"]) > 16.0:
			if not w._im_wasser(p, 6.0):
				pfeiler.append(Transform3D(Basis(), Vector3(AUTOBAHN_X, 0, z)))
				for sx in [-7.0, 7.0]:
					w._box_kollision(Vector3(AUTOBAHN_X + sx, 3.0, z), Vector3(1.5, 6.0, 1.5), 0.0)
		z += 42.0
	w._kacheln("Autobahn_Pfeiler", WeltRequisiten.autobahnpfeiler(), pfeiler, _weiss(pfeiler.size()), _mat_req, 3000.0)  # text-ok: Knotenname
	# Auffahrt: Rampe neben der Fahrbahn auf einem Erddamm, von der Landstrasse nach Norden ansteigend
	var rampe_z0 := -INF
	if not land.is_empty():
		var best := INF
		for zz in range(-600, 600, 2):
			var d := WeltBauer.abstand_zur_linie(Vector2(AUTOBAHN_X + 15.0, float(zz)), land["linie"])
			if d < best:
				best = d
				rampe_z0 = float(zz)
	if rampe_z0 > -INF:
		var rx := AUTOBAHN_X + AUTOBAHN_BREITE * 0.5 + 3.0
		var za := rampe_z0 - float(land["breite"]) * 0.5 - 3.0
		var ze := za - 300.0
		var r := _knoten("Autobahn_Auffahrt", Transform3D(Basis(), Vector3(rx, 0, (za + ze) * 0.5)))  # text-ok: Knotenname
		var neigung := atan2(AUTOBAHN_Y + 1.2, 300.0)
		var flaeche := w._kiste_mit(r, Vector3(6.0, 0.3, 300.0 / cos(neigung)), Vector3(0, (AUTOBAHN_Y + 1.2) * 0.5, 0), belag)
		flaeche.rotation.x = neigung  # Nordende (-Z) oben
		var damm := MeshInstance3D.new()  # Erddamm: Prisma unter der Rampe, Grasflanken
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var hz := 150.0
		var oben_a := Vector3(-3.0, 0.0, hz)
		var oben_b := Vector3(3.0, 0.0, hz)
		var oben_c := Vector3(3.0, AUTOBAHN_Y + 1.0, -hz)
		var oben_d := Vector3(-3.0, AUTOBAHN_Y + 1.0, -hz)
		var fuss_c := Vector3(3.0 + (AUTOBAHN_Y + 1.0) * 1.5, 0, -hz)
		var fuss_d := Vector3(-3.0 - (AUTOBAHN_Y + 1.0) * 0.2, 0, -hz)
		var damm_mitte := Vector3(0, 1.0, -hz * 0.5)
		for tri in [[oben_b, fuss_c, oben_c], [oben_a, oben_d, fuss_d], [oben_c, fuss_c, fuss_d], [oben_c, fuss_d, oben_d]]:
			var nrm: Vector3 = ((tri[1] as Vector3) - (tri[0] as Vector3)).cross((tri[2] as Vector3) - (tri[0] as Vector3)).normalized()
			var schwer: Vector3 = ((tri[0] as Vector3) + (tri[1] as Vector3) + (tri[2] as Vector3)) / 3.0
			if nrm.dot(schwer - damm_mitte) < 0.0:
				nrm = -nrm
			for v in tri:
				st.set_normal(nrm)
				st.add_vertex(v)
		damm.mesh = st.commit()
		var gras := w._shader_mat(WeltBauer.BODEN_SHADER, Color(0.34, 0.43, 0.27))
		damm.material_override = gras
		r.add_child(damm)
		for seite in [-1.0, 1.0]:  # Schutzplanken an der Rampe
			var pl := w._kiste_mit(r, Vector3(0.12, 0.5, 300.0 / cos(neigung)), Vector3(seite * 3.0, (AUTOBAHN_Y + 1.2) * 0.5 + 0.6, 0), w._mat(Color(0.70, 0.72, 0.74), 0.4))
			pl.rotation.x = neigung
		# Absperrung an der Landstrasse: rot-weisse Baken und Schranke (die Autobahn ist nicht befahrbar)
		for i in 5:
			w._kiste_mit(r, Vector3(1.1, 0.25, 0.1), Vector3(-2.4 + i * 1.2, 1.0, hz - 0.5), w._mat(Color(0.80, 0.12, 0.10) if i % 2 == 0 else Color(0.95, 0.95, 0.93), 0.6))
		for x in [-2.9, 2.9]:
			w._kiste_mit(r, Vector3(0.15, 1.2, 0.15), Vector3(x, 0.6, hz - 0.5), w._mat(Color(0.95, 0.95, 0.93), 0.6))
		var schild := Node3D.new()  # blaues Autobahnzeichen (ohne Schrift)
		schild.position = Vector3(-4.6, 0, hz - 1.0)
		r.add_child(schild)
		w._kiste_mit(schild, Vector3(0.08, 2.6, 0.08), Vector3(0, 1.3, 0.05), w._mat(Color(0.62, 0.63, 0.65), 0.5))
		w._kiste_mit(schild, Vector3(0.7, 0.7, 0.04), Vector3(0, 2.4, 0), w._mat(Color(0.10, 0.30, 0.65), 0.6))
		for k in 2:
			w._kiste_mit(schild, Vector3(0.08, 0.4, 0.045), Vector3(-0.12 + k * 0.24, 2.32, -0.005), w._mat(Color(0.95, 0.95, 0.95), 0.6))
		w._kiste_mit(schild, Vector3(0.36, 0.08, 0.045), Vector3(0, 2.55, -0.005), w._mat(Color(0.95, 0.95, 0.95), 0.6))
		FahrzeugModell.backe_teil(r)
		w._box_kollision(Vector3(rx, 0.75, za - 0.5), Vector3(6.4, 1.5, 0.6), 0.0)
		w._box_kollision(Vector3(rx, 2.5, (za + ze) * 0.5 - 50.0), Vector3(8.0, 5.0, 200.0), 0.0)
	FahrzeugModell.backe_teil(n)
	# Autos: je Richtung zwei Spuren, Abstand gemischt
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261209
	var autos: Array = []
	for spur in [[-8.3, 1.0], [-2.8, 1.0], [2.8, -1.0], [8.3, -1.0]]:
		var x: float = spur[0]
		var richtung: float = spur[1]
		var tempo := rng.randf_range(27.0, 36.0) if absf(x) > 5.0 else rng.randf_range(22.0, 26.0)
		for i in 14:
			var start := Vector3(AUTOBAHN_X + x, AUTOBAHN_Y + 1.25, z1 if richtung > 0 else z0)
			var basis := Basis() if richtung > 0 else Basis(Vector3.UP, PI)
			autos.append([Transform3D(basis, start), Color.from_hsv(rng.randf(), rng.randf_range(0.0, 0.55), rng.randf_range(0.25, 0.9)),
				Color(laenge, tempo, i * laenge / 14.0 + rng.randf_range(0.0, 60.0), 4.0)])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = WeltRequisiten.pkw()
	mm.instance_count = autos.size()
	for i in autos.size():
		mm.set_instance_transform(i, autos[i][0])
		mm.set_instance_color(i, autos[i][1])
		mm.set_instance_custom_data(i, autos[i][2])
	mm.custom_aabb = AABB(Vector3(AUTOBAHN_X - 20.0, 0, z0 - 10.0), Vector3(40.0, 15.0, laenge + 20.0))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Autobahn_Autos"  # text-ok: Knotenname
	mi.multimesh = mm
	var sm := ShaderMaterial.new()
	sm.shader = WeltBauer.BEWEGT_SHADER
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(mi)
	statistik["autobahn"] = {"pfeiler": pfeiler.size(), "autos": autos.size(), "auffahrt": 1 if rampe_z0 > -INF else 0}


## Widerlager der Dornebruecke (Nr. 86): Betonwand am Brueckenende und Grasboeschung, die zum Fluss abfaellt.
func _widerlager() -> void:
	var stuecke := 0
	for s in w.karte["strassen"]:
		if not s.get("bruecke", false):
			continue
		var linie: Array = s["linie"]
		var halb := float(s["breite"]) * 0.5
		var punkte: Array = []
		for sch in w._schritte(linie, 2.0):
			punkte.append([sch[0], sch[1], w._im_wasser(sch[0], 0.0)])
		for i in punkte.size() - 1:
			if bool(punkte[i][2]) == bool(punkte[i + 1][2]):
				continue
			var land: bool = not bool(punkte[i][2])
			var p: Vector2 = punkte[i][0] if land else punkte[i + 1][0]
			var r: Vector2 = punkte[i][1]
			var zum_wasser: Vector2 = r if land else -r
			var winkel := atan2(-zum_wasser.x, -zum_wasser.y)
			var n := _knoten("Widerlager_%d" % stuecke, Transform3D(Basis(Vector3.UP, winkel), Vector3(p.x, 0, p.y)))  # text-ok: Knotenname
			w._kiste_mit(n, Vector3(halb * 2.0 + 3.0, 2.4, 1.2), Vector3(0, -0.6, -0.6), w._mat(Color(0.62, 0.62, 0.60), 0.9))
			for seite in [-1.0, 1.0]:
				var fluegel := w._kiste_mit(n, Vector3(0.6, 1.6, 6.0), Vector3(seite * (halb + 1.8), 0.2, 2.6), w._mat(Color(0.60, 0.60, 0.58), 0.9))
				fluegel.rotation.y = seite * 0.35
				var hang := w._kiste_mit(n, Vector3(5.0, 0.4, 9.0), Vector3(seite * (halb + 4.6), -0.4, 1.0), w._mat(Color(0.32, 0.40, 0.25), 1.0))
				hang.rotation.x = 0.18
			FahrzeugModell.backe_teil(n)
			stuecke += 1
	statistik["widerlager"] = stuecke


## Parkbuchten (Nr. 12): gepflasterte Flaeche unter den Autos am Rand der Walbeker Strasse, mit weissen Trennlinien.
func _parkbuchten() -> void:
	if w.parkbuchten.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var linien := SurfaceTool.new()
	linien.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in w.parkbuchten:
		var q: Vector2 = b[0]
		var r: Vector2 = Vector2(sin(float(b[1])), cos(float(b[1])))
		_rechteck(st, q, r, 6.0, 2.3, WeltBauer.STRASSE_Y + 0.003)
		for ende in [-3.0, 3.0]:
			_rechteck(linien, q + r * float(ende), Vector2(-r.y, r.x), 2.3, 0.12, WeltBauer.STRASSE_Y + 0.005)
	var mi := MeshInstance3D.new()
	mi.name = "Parkbuchten"  # text-ok: Knotenname
	mi.mesh = st.commit()
	var pf := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.46, 0.45, 0.43))
	pf.set_shader_parameter("pflaster", 1.0)
	pf.set_shader_parameter("stein", Vector2(0.2, 0.2))
	mi.material_override = pf
	w.add_child(mi)
	var lm := MeshInstance3D.new()
	lm.name = "Parkbuchten_Linien"  # text-ok: Knotenname
	lm.mesh = linien.commit()
	lm.material_override = w._mat(Color(0.86, 0.86, 0.82), 0.7)
	w.add_child(lm)
	statistik["parkbuchten"] = w.parkbuchten.size()


# ------------------------------------------------------------------ Runde 8 (AP90)
## Stehende Menschen (AP90): Wartende an den Haltestellen, Leute am Brunnen auf dem Rathausplatz, an den Cafes und am
## Gelaender der Uferpromenade. Gleiches Figurenmesh und gleicher Shader wie die Fussgaenger, nur ohne Gehbewegung.
const FIGUR_SHADER := preload("res://shader/figur.gdshader")
const WARTENDE_SICHT := 140.0  # AP140: Menschen weiter weg sind unter 6 Pixel gross


func _menschen() -> void:
	var lagen: Array = []
	var haltung: Array = []  # AP105: 0 steht, 1 geht, 2 sitzt, 3 redet (figur.gdshader)
	var groesse: Array = []
	var anheben: Array = []  # alte Quellen stehen auf y 0 und kommen auf den Gehweg (+0,12 m)
	var dazu := func(l: Transform3D, art: int, g: float, heben: bool) -> void:
		lagen.append(l)
		haltung.append(art)
		groesse.append(g)
		anheben.append(heben)
	for i in w.haltestellen.size():
		var h: Transform3D = w.haltestellen[i]
		for k in 1 + int(WeltBauer._hash(Vector2(h.origin.x, h.origin.z), 90.0) * 2.5):
			dazu.call(h * Transform3D(Basis(Vector3.UP, (WeltBauer._hash(Vector2(i, k), 91.0) - 0.5) * 0.8), Vector3(-0.9 + k * 0.9, 0, -0.35)), 0, 0.0, true)
	var brunnen := w.get_node_or_null("Brunnen")
	if brunnen != null:
		var t: Transform3D = (brunnen as Node3D).transform
		for i in 7:
			var wk := TAU * i / 7.0 + 0.4
			var r := 4.6 + WeltBauer._hash(Vector2(i, 1), 92.0) * 1.6
			var p := Vector3(sin(wk) * r, 0.07, cos(wk) * r)
			var blick := -p.normalized() if i % 3 != 0 else Vector3(cos(wk), 0, -sin(wk))
			dazu.call(t * Transform3D(Basis(Vector3.UP, atan2(-blick.x, -blick.z)), p), 3 if i % 3 == 1 else 0, 0.0, true)
	for gr in w.get_children():
		if str(gr.name).begins_with("Front_cafe") or str(gr.name).begins_with("Front_baeckerei") or str(gr.name).begins_with("Front_imbiss"):  # text-ok: Knotennamen
			var f: Transform3D = (gr as Node3D).transform
			for k in 3:
				dazu.call(f * Transform3D(Basis(Vector3.UP, PI * (0.6 + 0.5 * k)), Vector3(-3.0 + k * 2.2, 0.0, -8.6)), 0, 0.0, true)
	var promenade := w.get_node_or_null("Uferpromenade")
	if promenade != null:
		var pp: Vector3 = (promenade as Node3D).position
		for i in 8:
			var x := pp.x - 160.0 + i * 41.0 + WeltBauer._hash(Vector2(i, 2), 93.0) * 10.0
			dazu.call(Transform3D(Basis(Vector3.UP, PI + (WeltBauer._hash(Vector2(i, 3), 94.0) - 0.5) * 0.6), Vector3(x, 0.07, pp.z + 1.9)), 0, 0.0, true)
	_sitzende(dazu)
	_gruppen(dazu)
	# Runde 14 (AP110-AP112): Markt, Hafenfest, Innungsstand und Baustellen bringen eigene Leute mit eigenem Zeitfenster
	var sonder := {}  # Index -> {zeit, streuung, tage, monat, rufe, warn}
	for pm in w.platz_menschen:
		sonder[lagen.size()] = pm[3]
		dazu.call(pm[0], int(pm[1]), float(pm[2]), false)
	if lagen.is_empty():
		return
	# AP130: Leute in Kacheln von 100 m mit Sichtweite; ein MultiMesh fuer die ganze Welt wurde samt allen Leuten gezeichnet
	# (Hofkamera: 1,1 Mio. Dreiecke inkl. Schattendurchgaenge), jetzt nur die Kacheln in Reichweite
	var figur_mesh := WeltRequisiten.figur()
	var sm := ShaderMaterial.new()
	sm.shader = FIGUR_SHADER
	var daten: Array = []  # fuer Menschen (AP106): [Lage ohne Groesse, Groesse, Haltung, Sonder (Runde 14)]
	var zaehler := {0: 0, 2: 0, 3: 0}
	var kachel := 100.0
	var gruppen := {}
	var groessen: Array = []
	for i in lagen.size():
		var z := Vector2(i, 7)
		var g: float = groesse[i] if float(groesse[i]) > 0.0 else 0.9 + WeltBauer._hash(z, 95.0) * 0.18
		var l: Transform3D = lagen[i]
		if anheben[i] and l.origin.y < 0.05:
			l.origin.y += 0.12
		lagen[i] = l
		groessen.append(g)
		var k := Vector2i(floori(l.origin.x / kachel), floori(l.origin.z / kachel))
		if not gruppen.has(k):
			gruppen[k] = []
		gruppen[k].append(i)
	var ziele: Array = []
	ziele.resize(lagen.size())
	for k in gruppen:
		var idx: Array = gruppen[k]
		var mitte := Vector3((k.x + 0.5) * kachel, 0, (k.y + 0.5) * kachel)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = figur_mesh
		mm.instance_count = idx.size()
		for j in idx.size():
			var i: int = idx[j]
			var l: Transform3D = lagen[i]
			mm.set_instance_transform(j, Transform3D(l.basis.scaled(Vector3.ONE * float(groessen[i])), l.origin - mitte))
			var z := Vector2(i, 7)
			var so: Dictionary = sonder.get(i, {})
			var farbton := WeltBauer._hash(z, 97.0) + (1.0 if so.get("warn", false) else 0.0)  # ab 1: Arbeitskleidung (AP112)
			mm.set_instance_custom_data(j, Color(WeltBauer._hash(z, 96.0) * 3.0, farbton, WeltBauer._hash(z, 98.0), float(haltung[i])))
			ziele[i] = [mm, j, mitte]
		var mi := MultiMeshInstance3D.new()
		mi.name = "Leben_Wartende_%d_%d" % [k.x, k.y]  # text-ok: Knotenname
		mi.multimesh = mm
		mi.position = mitte
		mi.material_override = sm
		mi.visibility_range_end = WARTENDE_SICHT * w._sicht_faktor + kachel * 0.4  # AP140: vorher 260 + 0,7 Kachel
		mi.visibility_range_end_margin = 25.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # AP140: kleine Figuren, Schatten kostet 1,3 % der Dreiecke
		w.add_child(mi)
	for i in lagen.size():
		daten.append([lagen[i], groessen[i], int(haltung[i]), sonder.get(i, {})])
		zaehler[int(haltung[i])] = int(zaehler.get(int(haltung[i]), 0)) + 1
	w.menschen = Menschen.new()  # AP106: umdrehen und gruessen
	w.menschen.name = "Menschen"  # text-ok: Knotenname
	w.add_child(w.menschen)
	w.menschen.einrichten(null, daten, w.karte.get("tagesablauf", {}), ziele)
	if w._sicht_faktor >= 1.0:  # AP160: Figuren in der Naehe ab Grafikstufe Hoch
		var nah: Dictionary = w.karte.get("tagesablauf", {}).get("nah_figuren", {})
		w.menschen.nah.zahl = int(nah.get("zahl", 0))
		w.menschen.nah.radius = float(nah.get("radius_m", 0.0))
	statistik["menschen"] = {"gesamt": lagen.size(), "stehen": zaehler[0], "sitzen": zaehler[2], "reden": zaehler[3], "platz": w.platz_menschen.size()}
	statistik["wartende"] = lagen.size()


## Sitzende (AP105): Gaeste an den Cafetischen (je Tisch ein bis zwei Stuehle besetzt, Blick zum Tisch) und Leute auf
## Baenken (etwa jede dritte Bank, ein oder zwei Personen). Hash der Lage, fest je Welt.
func _sitzende(dazu: Callable) -> void:
	for i in _tische.size():
		var t: Transform3D = _tische[i]
		var o := Vector2(t.origin.x, t.origin.z)
		var z := WeltBauer._hash(o, 100.0)
		if z < 0.25:
			continue  # freier Tisch
		# Stuehle bei z = -0,6 und +0,6 (Sitz 0,46 m): Gast auf dem Stuhl, Blick zur Tischmitte
		dazu.call(t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.66)), 2, 0.0, false)
		if z > 0.55:
			dazu.call(t * Transform3D(Basis(), Vector3(0, 0, 0.66)), 2, 0.0, false)
	for i in w.baenke_lagen.size():
		var b: Transform3D = w.baenke_lagen[i]
		var o := Vector2(b.origin.x, b.origin.z)
		var z := WeltBauer._hash(o, 101.0)
		if z > 0.38:
			continue
		var x := -0.35 if z < 0.19 else 0.0
		dazu.call(b * Transform3D(Basis(Vector3.UP, (WeltBauer._hash(o, 102.0) - 0.5) * 0.3), Vector3(x, 0, 0.04)), 2, 0.0, false)
		if z < 0.19:
			dazu.call(b * Transform3D(Basis(Vector3.UP, 0.25), Vector3(0.45, 0, 0.04)), 2, 0.0, false)


## Gruppen (AP105): Nachbarn im Gespraech auf den Wohnwegen, Kinder am Wendehammer, Leute vor Laeden und auf dem
## Rathausplatz. Redende gestikulieren (Haltung 3), Kinder sind 0,52 bis 0,68 so gross.
func _gruppen(dazu: Callable) -> void:
	var kreis := func(mitte: Vector3, n: int, r: float, saat: Vector2, kind: bool) -> void:
		for k in n:
			var wk := TAU * k / n + WeltBauer._hash(saat, 110.0 + k) * 0.6
			var p := mitte + Vector3(sin(wk), 0, cos(wk)) * r
			var zur := mitte - p
			var g := lerpf(0.52, 0.68, WeltBauer._hash(saat, 120.0 + k)) if kind else 0.0
			var art := 3 if (k % 2 == 0 or kind) else 0
			dazu.call(Transform3D(Basis(Vector3.UP, atan2(-zur.x, -zur.z)), p), art, g, false)
	for ww in w.wohnwege:
		var anfang: Vector2 = ww[0]
		var n: Vector2 = ww[1]
		var laenge: float = ww[2]
		var quer := Vector2(-n.y, n.x)
		var y := WeltBauer.STRASSE_Y + 0.01
		for g in 1 + int(WeltBauer._hash(anfang, 103.0) * 1.8):
			var t := lerpf(16.0, laenge - 12.0, WeltBauer._hash(anfang, 104.0 + g))
			var seite := 1.0 if WeltBauer._hash(anfang, 106.0 + g) < 0.5 else -1.0
			var q := anfang + n * t + quer * seite * (float(ww[4]) * 0.5 - 0.9)
			kreis.call(Vector3(q.x, y, q.y), 2 + int(WeltBauer._hash(anfang, 108.0 + g) * 1.9), 0.62, q, false)
		var spiel: Array = []
		for sp in w.spielplaetze:
			if (sp[1] as Vector2).distance_to(anfang) < 0.1:
				spiel = sp
		if not spiel.is_empty():
			# AP107: Kinder auf der Schaukel (sitzend, Sitz 0,32 m) und im Sandkasten
			var lage: Transform3D = spiel[0]
			for k in WeltRequisiten.SPIELPLATZ_SCHAUKEL.size():
				if WeltBauer._hash(anfang, 115.0 + k) < 0.7:
					var g := lerpf(0.55, 0.66, WeltBauer._hash(anfang, 117.0 + k))
					dazu.call(lage * Transform3D(Basis(), WeltRequisiten.SPIELPLATZ_SCHAUKEL[k] + Vector3(0, 0.06, 0)), 2, g, false)
			var sk: Vector3 = lage * (WeltRequisiten.SPIELPLATZ_SANDKASTEN + Vector3(0, 0.14, 0))
			kreis.call(sk, 2 + int(WeltBauer._hash(anfang, 111.0) * 1.9), 0.7, Vector2(sk.x, sk.z), true)
		elif WeltBauer._hash(anfang, 109.0) < 0.75:
			var e := anfang + n * (laenge + 1.5)
			kreis.call(Vector3(e.x, y, e.y), 2 + int(WeltBauer._hash(anfang, 111.0) * 2.9), 1.3, e, true)
	for o in w.karte["orte"]:
		var id: String = o["id"]
		if o.has("im") or not w.ort_positionen.has(id) or not (o["gebaeude"] in ["laden", "amt"]):
			continue
		var mitte: Vector3 = w.ort_positionen[id]
		var m2 := Vector2(mitte.x, mitte.z)
		if WeltBauer._hash(m2, 112.0) > 0.7 or not (w.region_bei(m2) in WeltBauer.ORTSREGIONEN):
			continue
		var art: Dictionary = w.karte["gebaeudearten"][o["gebaeude"]]
		var basis := Basis(Vector3.UP, float(w.ort_drehung[id]))
		var vorn := basis * Vector3((WeltBauer._hash(m2, 113.0) - 0.5) * float(art["breite"]) * 0.6, 0, -(float(art["tiefe"]) * 0.5 + 2.8))
		kreis.call(Vector3(mitte.x, WeltBauer.GEHWEG_Y, mitte.z) + vorn, 2 + int(WeltBauer._hash(m2, 114.0) * 1.6), 0.6, m2, false)
	var brunnen := w.get_node_or_null("Brunnen")
	if brunnen != null:
		var t: Transform3D = (brunnen as Node3D).transform
		for p in [Vector3(-10.5, 0.07, 6.0), Vector3(11.0, 0.07, 4.5), Vector3(2.0, 0.07, 11.5)]:
			kreis.call(t * (p as Vector3), 3, 0.65, Vector2(p.x, p.z), false)


## Lichtflecken (AP92, Nr. 94): unter jedem Laternenkopf eine additive Scheibe (lichtkegel.gdshader), Durchmesser 13 m.
const LICHTKEGEL_SHADER := preload("res://shader/lichtkegel.gdshader")


func _lichtflecken() -> void:
	var lagen: Array = []
	for l in w.laternen_lagen:
		var t: Transform3D = l
		var unter: Vector3 = t * Vector3(0, 0, -1.3)
		lagen.append(Transform3D(Basis(), Vector3(unter.x, 0.135, unter.z)))
	if lagen.is_empty():
		return
	var scheibe := PlaneMesh.new()
	scheibe.size = Vector2(13.0, 13.0)
	var sm := ShaderMaterial.new()
	sm.shader = LICHTKEGEL_SHADER
	w._kacheln("Licht_Flecken", scheibe, lagen, [], sm, 300.0)  # text-ok: Knotenname
	statistik["lichtflecken"] = lagen.size()


# ------------------------------------------------------------------ Runde 10 (AP97, AP98)
## Schneehaufen (AP97): in den Orten alle 11 m im Wechsel links und rechts am Bordstein auf dem Gehweg, an Kreuzungen
## frei. Nur im Winter sichtbar (Gruppe "winter", welt.gd schaltet mit dem Wetter).
func _schneehaufen() -> void:
	var lagen: Array = []
	var strassen: Array = w.handstrassen()
	for s in strassen:
		if s.get("platz", false) or s.get("bruecke", false) or s.get("belag", "") in ["feldweg", "landstrasse"]:
			continue
		var halb := float(s["breite"]) * 0.5
		var seite := 1.0
		for sch in w._schritte(s["linie"], 11.0):
			var p: Vector2 = sch[0]
			var r: Vector2 = sch[1]
			seite = -seite
			if not w.region_bei(p) in WeltBauer.ORTSREGIONEN or w._quert_strasse(p, s, strassen) or WeltBauer._hash(p, 130.0) < 0.25:
				continue
			var q: Vector2 = p + Vector2(-r.y, r.x) * seite * (halb + 0.5)
			if w._im_wasser(q, 1.0) or not w._frei_von_laternen(q, 1.5):
				continue
			lagen.append(Transform3D(Basis(Vector3.UP, atan2(-r.y, r.x)).scaled_local(Vector3(0.8 + WeltBauer._hash(p, 131.0) * 0.5, 0.8 + WeltBauer._hash(p, 132.0) * 0.5, 1.0)), Vector3(q.x, WeltBauer.GEHWEG_Y, q.y)))
	w._kacheln("Winter_Schneehaufen", WeltRequisiten.schneehaufen(), lagen, _weiss(lagen.size()), _mat_req, 220.0)  # text-ok: Knotenname
	statistik["schneehaufen"] = lagen.size()


## Nebelbaenke (AP98): ueber dem See, an der Dorne und auf dem offenen Land (Oberdorne, Umland), nicht in den Staedten.
const NEBEL_SHADER := preload("res://shader/nebel.gdshader")


func _nebel() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261210
	var lagen: Array = []
	for wa in w.karte["wasser"]:
		if wa.has("polygon") and wa["id"] == "see":
			var a := Vector2(INF, INF)
			var b := -a
			for q in wa["polygon"]:
				a = a.min(Vector2(q[0], q[1]))
				b = b.max(Vector2(q[0], q[1]))
			for i in 34:
				lagen.append(Vector2(rng.randf_range(a.x, b.x), rng.randf_range(a.y, b.y)))
		if wa.has("linie"):
			for sch in w._schritte(wa["linie"], 45.0):
				lagen.append(sch[0])
	var mn: Array = w.karte["massstab"]["welt_min"]
	var mx: Array = w.karte["massstab"]["welt_max"]
	var versuche := 0
	var land := 0
	while land < 70 and versuche < 2000:
		versuche += 1
		var p := Vector2(rng.randf_range(mn[0] + 50, mx[0] - 50), rng.randf_range(mn[1] + 50, mx[1] - 50))
		if not w.region_bei(p) in ["", "oberdorne"] or w._neben_strasse(p, 12.0):
			continue
		lagen.append(p)
		land += 1
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = lagen.size()
	for i in lagen.size():
		var p: Vector2 = lagen[i]
		var g := Vector3(rng.randf_range(45.0, 90.0), rng.randf_range(8.0, 14.0), 1.0)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(g), Vector3(p.x, g.y * 0.5 - 1.5, p.y)))
	mm.custom_aabb = AABB(Vector3(mn[0], -5, mn[1]), Vector3(float(mx[0]) - float(mn[0]), 30, float(mx[1]) - float(mn[1])))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Morgennebel"  # text-ok: Knotenname
	mi.multimesh = mm
	var sm := ShaderMaterial.new()
	sm.shader = NEBEL_SHADER
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(mi)
	statistik["nebelbaenke"] = lagen.size()


## Jahreszeit (AP97): Winterdinge zeigen sich nur im Winter, Boote und Strandschirme nur ohne Schnee.
func _jahreszeit_gruppen() -> void:
	for k in w.get_children():
		var n := str(k.name)
		if n.begins_with("Winter_"):  # text-ok: Knotenname
			k.add_to_group("winter")
			(k as Node3D).visible = Licht.schnee_wert > 0.4
		elif n == "See_Boote":  # text-ok: Knotenname
			k.add_to_group("sommer")
		if k.is_in_group("sommer"):
			(k as Node3D).visible = Licht.schnee_wert < 0.4
