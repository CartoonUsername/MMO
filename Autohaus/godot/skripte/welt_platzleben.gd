class_name WeltPlatzleben
extends RefCounted
## Runde 14 (AP110, AP111; Vorschlag Claude 2026-12-03, Inhaber: „mach weiter mit der nächsten Runde“): Leben auf dem
## Kippenfeld nach Kanon (welt.json: „Ehemaliger Schuttplatz, heute Wochenmarkt und Treffpunkt. Hier steht im Juni das
## Hafenfest und im Januar der Innungsstand.“). Das Innere des Platzes bleibt frei von Fuellhaeusern (vorab) und wird
## gepflastert, mit Baenken am Rand. Wochenmarkt, Hafenfest und Innungsstand sind eigene Knoten; Ortsleben zeigt sie je
## nach Wochentag, Monat und Uhrzeit. Die Leute dazu kommen nach w.platz_menschen und von dort in das MultiMesh der
## Menschen (welt_ortsbild._menschen), mit eigenem Zeitfenster und eigenen Rufen. Zahlen in weltkarte.platzleben.
## Nur Darstellung, keine Spielregel.

var w: WeltBauer
var cfg: Dictionary
var statistik := {}
var leben: Ortsleben


func _init(p_w: WeltBauer) -> void:
	w = p_w
	cfg = w.karte.get("platzleben", {})


## Innenflaeche des Platzes aus der Ringstrasse: {mitte, halb} (Vector2), leer, wenn es den Platz nicht gibt.
static func innenflaeche(karte: Dictionary, platz_id: String) -> Dictionary:
	for s in karte["strassen"]:
		if s["id"] == platz_id and s.get("platz", false):
			var mn := Vector2(INF, INF)
			var mx := Vector2(-INF, -INF)
			for p in s["linie"]:
				mn = mn.min(Vector2(p[0], p[1]))
				mx = mx.max(Vector2(p[0], p[1]))
			return {"mitte": (mn + mx) * 0.5, "halb": (mx - mn) * 0.5 - Vector2.ONE * float(s["breite"]) * 0.5}
	return {}


## Vor der Fuellbebauung: das Innere des Platzes freihalten (sonst stuenden dort Haeuser an der Ringstrasse).
static func vorab(p_w: WeltBauer) -> void:
	var c: Dictionary = p_w.karte.get("platzleben", {})
	if c.is_empty():
		return
	var f := innenflaeche(p_w.karte, c["platz"])
	if f.is_empty():
		return
	var m: Vector2 = f["mitte"]
	p_w.gebaeude_boxen.append([Vector3(m.x, 0, m.y), (f["halb"] as Vector2) * 2.0, 0.0])


static func _hat_tag(tage: Array, tag: int) -> bool:
	for t in tage:
		if int(t) == tag:
			return true
	return false


## Stehen die Marktstaende? An den Markttagen eine Stunde vor bis eine Stunde nach der Marktzeit (Auf- und Abbau),
## nicht im Monat des Hafenfests (dann steht das Fest auf dem Platz).
static func markt_steht(c: Dictionary, tag: int, monat: int, minuten: float) -> bool:
	var m: Dictionary = c["markt"]
	var z: Array = m["zeit"]
	return monat != int(c["fest"]["monat"]) and _hat_tag(m["tage"], tag) and minuten >= float(z[0]) - 60.0 and minuten < float(z[1]) + 60.0


static func fest_steht(c: Dictionary, monat: int) -> bool:
	return monat == int(c["fest"]["monat"])


static func innung_steht(c: Dictionary, monat: int, minuten: float) -> bool:
	var z: Array = c["innung"]["zeit"]
	return monat == int(c["innung"]["monat"]) and minuten >= float(z[0]) - 30.0 and minuten < float(z[1]) + 30.0


func baue(p_leben: Ortsleben) -> void:
	leben = p_leben
	if cfg.is_empty():
		return
	var f := innenflaeche(w.karte, cfg["platz"])
	if f.is_empty():
		return
	leben.platz_cfg = cfg
	var mitte: Vector2 = f["mitte"]
	var halb: Vector2 = f["halb"]
	var c := Vector3(mitte.x, 0, mitte.y)
	_pflaster(c, halb)
	_markt(c)
	_fest(c)
	_innung(c)
	w.statistik["platzleben"] = statistik


# ------------------------------------------------------------------ Platz
func _pflaster(c: Vector3, halb: Vector2) -> void:
	var platte := MeshInstance3D.new()
	platte.name = "Kippenfeld_Pflaster"  # text-ok: Knotenname
	var b := BoxMesh.new()
	b.size = Vector3(halb.x * 2.0 + 0.4, 0.02, halb.y * 2.0 + 0.4)
	platte.mesh = b
	var mat := w._shader_mat(WeltBauer.HOF_BELAG, Color(0.52, 0.50, 0.46))
	mat.set_shader_parameter("pflaster", 1.0)
	mat.set_shader_parameter("stein", Vector2(0.24, 0.12))
	platte.material_override = mat
	platte.position = c + Vector3(0, WeltBauer.STRASSE_Y - 0.012, 0)
	platte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(platte)
	# Baenke am Rand, je Seite zwei, Sitz zur Platzmitte (die Leute darauf setzt welt_ortsbild._sitzende)
	var rand := float(cfg["rand_m"])
	var lagen: Array = []
	for seite in 4:
		var winkel := seite * PI * 0.5
		var basis := Basis(Vector3.UP, winkel)
		for x in [-14.0, 14.0]:
			var lokal := Vector3(x, 0, halb.y - rand * 0.5)
			lagen.append(Transform3D(basis, c + basis * lokal + Vector3(0, WeltBauer.STRASSE_Y, 0)))
	w._mm_global("Kippenfeld_Baenke", WeltRequisiten.bank(), lagen, [], WeltRequisiten.material(0.8))  # text-ok: Knotenname
	w.baenke_lagen.append_array(lagen)
	statistik["baenke"] = lagen.size()


func _knoten(name_: String) -> Node3D:
	var n := Node3D.new()
	n.name = name_
	w.add_child(n)
	return n


## MultiMesh mit Schatten und Sichtweite unter einem Knoten (wenige Lagen auf dem Platz).
func _mm(eltern: Node3D, name_: String, form: Mesh, lagen: Array, sicht: float, schatten: bool = true, ab: float = 0.0) -> void:
	if lagen.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = form
	mm.instance_count = lagen.size()
	for i in lagen.size():
		mm.set_instance_transform(i, lagen[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = name_
	mi.multimesh = mm
	mi.material_override = WeltRequisiten.material(0.8)
	mi.visibility_range_end = sicht
	mi.visibility_range_begin = ab
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if schatten else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eltern.add_child(mi)


func _mensch(l: Transform3D, haltung: int, groesse: float, sonder: Dictionary) -> void:
	l.origin.y = WeltBauer.STRASSE_Y - 0.002
	w.platz_menschen.append([l, haltung, groesse, sonder])


# ------------------------------------------------------------------ AP110 Wochenmarkt
## Zwei Reihen Staende einander gegenueber (Gang 6 m breit, Kundschaft im Gang), hinter jedem Stand ein oder zwei
## Haendler, die rufen; Kunden stehen vor den Auslagen, manche reden miteinander, ein paar Kinder sind dabei.
func _markt(c: Vector3) -> void:
	var m: Dictionary = cfg["markt"]
	var knoten := _knoten("Markt")  # text-ok: Knotenname
	leben.markt = knoten
	var n := int(m["staende"])
	var je_reihe := int(ceil(n / 2.0))
	var staende: Array = []
	var je_art := [[], [], [], [], []]
	for i in n:
		var reihe := i % 2
		var k := i / 2
		var x := (k - (je_reihe - 1) * 0.5) * 3.6
		var basis := Basis(Vector3.UP, PI) if reihe == 0 else Basis()
		var lage := Transform3D(basis, c + Vector3(x, WeltBauer.STRASSE_Y, -4.6 if reihe == 0 else 4.6))
		staende.append(lage)
		je_art[(i * 3 + reihe) % 5].append(lage)
	for v in 5:
		_mm(knoten, "Marktstand_%d" % v, WeltRequisiten.marktstand(v), je_art[v], 380.0)  # text-ok: Knotenname
		var nah := float(m["ware_nah_m"])  # AP162: feine Ware nur in der Naehe, ohne Schatten
		_mm(knoten, "Marktware_%d" % v, WeltMarktware.ware(v), je_art[v], nah, false)  # text-ok: Knotenname
		_mm(knoten, "Marktware_fern_%d" % v, WeltMarktware.ware_fern(v), je_art[v], 380.0, false, nah)  # text-ok: Knotenname
	var z: Array = m["zeit"]
	var tage := Menschen.tage_maske(m["tage"])
	var nicht_fest := -int(cfg["fest"]["monat"])
	var haendler := {"zeit": [float(z[0]) - 20.0, float(z[1]) + 20.0], "tage": tage, "monat": nicht_fest, "rufe": "markt", "streuung": 15}
	var kunde := {"zeit": [float(z[0]) + 20.0, float(z[1]) - 10.0], "tage": tage, "monat": nicht_fest, "streuung": 40}
	var zahl := 0
	for i in staende.size():
		var s: Transform3D = staende[i]
		var o := Vector2(s.origin.x, s.origin.z)
		_mensch(s * Transform3D(Basis(), Vector3((WeltBauer._hash(o, 180.0) - 0.5) * 1.6, 0, 0.7)), 3 if i % 3 == 0 else 0, 0.0, haendler)
		zahl += 1
		if WeltBauer._hash(o, 181.0) < 0.35:
			_mensch(s * Transform3D(Basis(Vector3.UP, 0.4), Vector3(1.0, 0, 0.8)), 0, 0.0, haendler)
			zahl += 1
	for k in int(m["kunden"]):
		var s: Transform3D = staende[k % staende.size()]
		var o := Vector2(k, 3)
		var x := (WeltBauer._hash(o, 182.0) - 0.5) * 2.4
		var t := 1.35 + WeltBauer._hash(o, 183.0) * 0.9
		var drehen := (WeltBauer._hash(o, 184.0) - 0.5) * 0.9
		var kind := WeltBauer._hash(o, 185.0) < 0.12
		var g := lerpf(0.55, 0.68, WeltBauer._hash(o, 186.0)) if kind else 0.0
		var haltung := 3 if WeltBauer._hash(o, 187.0) < 0.4 else 0
		_mensch(s * Transform3D(Basis(Vector3.UP, PI + drehen), Vector3(x, 0, -t)), haltung, g, kunde)
		zahl += 1
	statistik["staende"] = n
	statistik["markt_menschen"] = zahl


# ------------------------------------------------------------------ AP111 Hafenfest und Innungsstand
## Hafenfest im Juni: Festzelt mit Biertischen im Norden des Platzes, Buden an Ost- und Westseite, Kinderkarussell,
## acht Masten mit Lichter- und Wimpelketten rundum und ueber Kreuz, Schriftzug ueber dem Zelt.
func _fest(c: Vector3) -> void:
	var fc: Dictionary = cfg["fest"]
	var knoten := _knoten("Hafenfest")  # text-ok: Knotenname
	leben.fest = knoten
	var y := Vector3(0, WeltBauer.STRASSE_Y, 0)
	var zelt := Transform3D(Basis(), c + Vector3(0, 0, 16) + y)
	_mm(knoten, "Festzelt", WeltRequisiten.festzelt(), [zelt], 420.0)  # text-ok: Knotenname
	var buden := [[Vector3(-20, 0, -10), -PI * 0.5], [Vector3(-20, 0, -4), -PI * 0.5], [Vector3(-20, 0, 2), -PI * 0.5],
		[Vector3(20, 0, -8), PI * 0.5], [Vector3(20, 0, -2), PI * 0.5], [Vector3(20, 0, 4), PI * 0.5]]
	var je_art := [[], [], [], []]
	var buden_lagen: Array = []
	for i in buden.size():
		var l := Transform3D(Basis(Vector3.UP, float(buden[i][1])), c + (buden[i][0] as Vector3) + y)
		je_art[i % 4].append(l)
		buden_lagen.append(l)
	for v in 4:
		_mm(knoten, "Festbude_%d" % v, WeltRequisiten.bude(v), je_art[v], 380.0)  # text-ok: Knotenname
	var karussell := MeshInstance3D.new()
	karussell.name = "Karussell"  # text-ok: Knotenname
	karussell.mesh = WeltRequisiten.karussell()
	karussell.material_override = WeltRequisiten.material(0.7)
	karussell.position = c + Vector3(-4, 0, -14) + y
	karussell.visibility_range_end = 380.0
	knoten.add_child(karussell)
	leben.karussell = karussell
	# Masten im Achteck (Halbmesser 25 m), Ketten rundum und zweimal ueber Kreuz
	var masten: Array = []
	var spitzen: Array = []
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := c + Vector3(sin(a) * 25.0, 0, cos(a) * 25.0) + y
		masten.append(Transform3D(Basis(), p))
		spitzen.append(p + Vector3(0, 5.8, 0) - c)
	_mm(knoten, "Festmasten", WeltRequisiten.festmast(), masten, 420.0)  # text-ok: Knotenname
	var ketten := MeshInstance3D.new()
	ketten.name = "Lichterketten"  # text-ok: Knotenname
	var rundum := spitzen.duplicate()
	rundum.append(spitzen[0])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for teil in [WeltRequisiten.lichterkette(rundum, 0.9), WeltRequisiten.lichterkette([spitzen[0], spitzen[4]], 1.4),
			WeltRequisiten.lichterkette([spitzen[2], spitzen[6]], 1.4)]:
		st.append_from(teil, 0, Transform3D())
	ketten.mesh = st.commit()
	ketten.material_override = WeltRequisiten.material(0.6)
	ketten.position = c
	ketten.visibility_range_end = 420.0
	ketten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	knoten.add_child(ketten)
	var schild := _schrift(T.t("welt.hafenfest_banner.zeile"), 0.012, Color(0.95, 0.20, 0.15))
	schild.transform = zelt * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 3.35, -5.3))  # Label3D liest sich von +Z: zur Front (-Z) drehen
	knoten.add_child(schild)
	# Leute: Gaeste an den Biertischen, Gruppen vor den Buden, Eltern und Kinder am Karussell, Verkaeufer in den Buden
	var z: Array = fc["zeit"]
	var gast := {"zeit": z, "monat": int(fc["monat"]), "streuung": 40}
	var kind := {"zeit": [float(z[0]), minf(float(z[1]), 1200.0)], "monat": int(fc["monat"]), "streuung": 30, "rufe": "fest"}
	var verkauf := {"zeit": [float(z[0]) - 30.0, float(z[1])], "monat": int(fc["monat"]), "streuung": 10, "rufe": "fest"}
	var zahl := 0
	var ziel := int(fc["besucher"])
	for i in WeltRequisiten.FESTZELT_TISCHE.size():
		var t: Vector3 = WeltRequisiten.FESTZELT_TISCHE[i]
		for k in 4:
			if WeltBauer._hash(Vector2(i, k), 190.0) > 0.7 or zahl >= ziel:
				continue
			var vorn := k % 2 == 0
			var x := -0.6 + (k / 2) * 1.1
			var l := zelt * Transform3D(Basis(Vector3.UP, PI) if vorn else Basis(), t + Vector3(x, 0, -0.62 if vorn else 0.62))
			_mensch(l, 2, 0.0, {"zeit": z, "monat": int(fc["monat"]), "streuung": 40, "rufe": "fest" if k == 0 else ""})
			zahl += 1
	for i in buden_lagen.size():
		var b: Transform3D = buden_lagen[i]
		_mensch(b * Transform3D(Basis(), Vector3(0, 0, 0.3)), 0, 0.0, verkauf)  # in der Bude hinter der Theke, Blick nach -Z
		zahl += 1
		for k in 2 + int(WeltBauer._hash(Vector2(i, 9), 191.0) * 1.9):
			if zahl >= ziel:
				break
			var x := -1.0 + k * 0.9
			_mensch(b * Transform3D(Basis(Vector3.UP, PI + (k - 1) * 0.35), Vector3(x, 0, -2.0 - (k % 2) * 0.5)), 3 if k % 2 == 0 else 0, 0.0, gast)
			zahl += 1
	var k_mitte := karussell.position
	for k in 8:
		if zahl >= ziel:
			break
		var a := TAU * k / 8.0 + 0.3
		var p := k_mitte + Vector3(sin(a), 0, cos(a)) * 6.2
		var zur := k_mitte - p
		var ist_kind := k % 2 == 1
		_mensch(Transform3D(Basis(Vector3.UP, atan2(-zur.x, -zur.z)), p), 0 if ist_kind else 3, lerpf(0.55, 0.66, WeltBauer._hash(Vector2(k, 1), 192.0)) if ist_kind else 0.0, kind if ist_kind else gast)
		zahl += 1
	var g := 0
	while zahl < ziel:  # uebrige in Gruppen auf dem Platz zwischen Zelt und Karussell
		var gm := c + Vector3(-10.0 + (g % 4) * 7.0, 0, -2.0 + (g / 4) * 6.0)
		for k in 3:
			if zahl >= ziel:
				break
			var a := TAU * k / 3.0 + g
			var p := gm + Vector3(sin(a), 0, cos(a)) * 0.65
			var zur := gm - p
			_mensch(Transform3D(Basis(Vector3.UP, atan2(-zur.x, -zur.z)), p), 3 if k != 1 else 0, 0.0, gast)
			zahl += 1
		g += 1
	statistik["buden"] = buden.size()
	statistik["fest_menschen"] = zahl


## Innungsstand im Januar: Faltpavillon der Kfz-Innung Grauthal mit Schriftzug, daneben ein Ausstellungswagen; zwei
## Leute der Innung hinter dem Tisch, Besucher schauen sich den Wagen an.
func _innung(c: Vector3) -> void:
	var ic: Dictionary = cfg["innung"]
	var knoten := _knoten("Innungsstand")  # text-ok: Knotenname
	leben.innung = knoten
	var y := Vector3(0, WeltBauer.STRASSE_Y, 0)
	var stand := Transform3D(Basis(), c + Vector3(0, 0, -22) + y)
	_mm(knoten, "Pavillon", WeltRequisiten.pavillon(), [stand], 380.0)  # text-ok: Knotenname
	var schild := _schrift(T.t("welt.innung_banner.zeile"), 0.006, Color(1, 1, 1))
	schild.transform = stand * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 2.05, -2.08))
	knoten.add_child(schild)
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var wagen_lage := Transform3D(Basis(Vector3.UP, 0.6), c + Vector3(6.5, 0, -23) + y)
	if typen.has("mittelklasse"):
		var auto := FahrzeugModell.baue(typen["mittelklasse"], Daten.farbe("dunkelblau"), {"schmutz": 0.0, "glanz": 0.9}, "", true)
		FahrzeugModell.backe(auto)
		FahrzeugModell.mit_fernmodell(auto, 35.0, 160.0)
		auto.name = "Innung_Wagen"  # text-ok: Knotenname
		auto.transform = wagen_lage
		knoten.add_child(auto)
	var z: Array = ic["zeit"]
	var innung := {"zeit": z, "monat": int(ic["monat"]), "streuung": 10, "rufe": "innung"}
	var gast := {"zeit": [float(z[0]) + 30.0, float(z[1]) - 30.0], "monat": int(ic["monat"]), "streuung": 60}
	_mensch(stand * Transform3D(Basis(), Vector3(-0.5, 0, -0.5)), 3, 0.0, innung)
	_mensch(stand * Transform3D(Basis(Vector3.UP, -0.3), Vector3(0.6, 0, -0.4)), 0, 0.0, innung)
	var zahl := 2
	for k in int(ic["besucher"]):
		var a := TAU * k / maxf(1.0, float(ic["besucher"])) + 0.4
		var p := wagen_lage.origin + Vector3(sin(a) * 3.1, 0, cos(a) * 2.6)
		var zur := wagen_lage.origin - p
		_mensch(Transform3D(Basis(Vector3.UP, atan2(-zur.x, -zur.z)), p), 3 if k % 3 == 0 else 0, 0.0, gast)
		zahl += 1
	statistik["innung_menschen"] = zahl


func _schrift(text: String, pixel: float, farbe: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.pixel_size = pixel
	l.font_size = 64
	l.outline_size = 10
	l.modulate = farbe
	l.double_sided = true
	l.visibility_range_end = 200.0
	return l
