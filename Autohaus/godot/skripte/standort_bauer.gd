class_name StandortBauer
extends Node3D
## Standorte in der Welt (AP49): zeigt nach dem Spielstand, was auf den Zweigbetrieben aus K10 und auf eigenen
## Grundstuecken steht. Baustelle mit Bauzaun, Turmdrehkran und Schild mit den Resttagen; eigener Verkaufsplatz
## (Container, Lichtmasten, Fahnen); eigenes Autohaus (Bau mit Glasfront zur Strasse); Ausbaustufen als Werbepylon
## und Schauraum; ueber jedem eigenen Standort ein Schild. Nur Darstellung, liest den Kern.

var bauer: WeltBauer


static func _mat(farbe: Color, rauheit: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	if farbe.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _box(groesse: Vector3, wo: Transform3D, farbe: Color) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	mi.mesh = b
	mi.material_override = _mat(farbe)
	mi.transform = wo
	add_child(mi)


func _schild(text: String, wo: Vector3, farbe: Color = Color(0.95, 0.9, 0.75)) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 56
	l.outline_size = 12
	l.modulate = farbe
	l.position = wo
	l.visibility_range_end = 320.0
	add_child(l)


## Baut alles neu nach dem Stand des Spiels.
func zeige(spiel: KernSpiel) -> void:
	for k in get_children():
		k.queue_free()
	if spiel == null or not spiel.konfig.get("zweigbetriebe", false):
		return
	var stufen: Dictionary = spiel.standortbau.get("stufen", {}) if spiel.konfig.get("standortbau", false) else {}
	# K10-Zweigbetriebe: das Haus steht in der Stadt; gebaut wird daran, geoeffnet ist es mit Schild und Pylon
	for sid in KernAusbauDaten.STANDORTE:
		if not bauer.ort_positionen.has(sid):
			continue
		var m: Vector3 = bauer.ort_positionen[sid]
		var basis := Basis(Vector3.UP, float(bauer.ort_drehung.get(sid, 0.0)))
		var bau := _baustelle_von(spiel, sid)
		# Das Haus steht erst, wenn der Zweigbetrieb eroeffnet ist; vorher Bauplatz oder Baustelle
		var steht: bool = sid in spiel.zweig["offen"]
		for n in bauer.ort_gebaeude.get(sid, []):
			if n is CollisionShape3D:
				(n as CollisionShape3D).disabled = not steht
			else:
				(n as Node3D).visible = steht
		if not steht and bau.is_empty():
			_schild(T.t("bau.bauplatz.zeile", {"ort": ZweigFenster.standort_name(sid)}), m + Vector3(0, 4.0, 0))
		if not bau.is_empty():
			_baustelle(m, basis, Vector2(26, 18), T.tn("bau.im_bau.zeile", int(bau["rest_tage"]), {"was": _was(bau),
				"ort": ZweigFenster.standort_name(sid)}))
		if sid in spiel.zweig["offen"]:
			_schild(ZweigFenster.standort_name(sid), m + Vector3(0, 11.0, 0), Farben.AKZENT)
			_stufen(m, basis, Vector2(26, 18), stufen.get(sid, []))
	# Eigene Grundstuecke: Baustelle, Verkaufsplatz oder Autohaus
	for gid in bauer.grundstueck_lagen:
		var lage: Dictionary = bauer.grundstueck_lagen[gid]
		var m: Vector3 = lage["mitte"]
		var basis := Basis(Vector3.UP, float(lage["winkel"]))
		var groesse: Vector2 = lage["groesse"]
		var sid: String = "eigen_" + gid
		var bau := _baustelle_von(spiel, sid)
		if not bau.is_empty() and bau["typ"] != "":
			_baustelle(m, basis, groesse, T.tn("bau.im_bau.zeile", int(bau["rest_tage"]), {"was": _was(bau),
				"ort": ZweigFenster.standort_name(sid)}))
			continue
		var eigen: Dictionary = spiel.standortbau.get("eigen", {}).get(sid, {}) if spiel.konfig.get("standortbau", false) else {}
		if eigen.is_empty():
			continue
		if eigen["typ"] == "autohaus":
			_autohaus(m, basis, groesse)
		else:
			_verkaufsplatz(m, basis, groesse)
		_stufen(m, basis, groesse, stufen.get(sid, []))
		if not bau.is_empty():
			_kran(m, basis, groesse)
		_schild(ZweigFenster.standort_name(sid), m + Vector3(0, 9.5, 0), Farben.AKZENT)


static func _baustelle_von(spiel: KernSpiel, sid: String) -> Dictionary:
	for b in spiel.zweig.get("im_bau", []):
		if b["standort"] == sid:
			return {"typ": "zweig", "stufe": "", "rest_tage": b["rest_tage"]}
	if spiel.konfig.get("standortbau", false):
		for b in spiel.standortbau["im_bau"]:
			if b["standort"] == sid:
				return b
	return {}


static func _was(bau: Dictionary) -> String:
	if bau["typ"] == "zweig":
		return T.t("bau.zweigbetrieb.option")
	if bau["typ"] != "":
		return T.t(BauFenster.typ_schluessel(bau["typ"]))
	return T.t(BauFenster.stufe_schluessel(bau["stufe"]))


func _baustelle(m: Vector3, basis: Basis, groesse: Vector2, text: String) -> void:
	# Bauzaun aus Elementen entlang der Kanten, vorn eine Einfahrt
	var gelb := Color(0.95, 0.76, 0.19)
	for i in 4:
		var a: Vector2 = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)][i] * groesse * 0.5
		var b: Vector2 = [Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)][i] * groesse * 0.5
		var n := maxi(1, int(a.distance_to(b) / 3.5))
		for j in n:
			var q: Vector2 = a.lerp(b, (j + 0.5) / n)
			if i == 0 and absf(q.x) < 4.5:
				continue
			var richtung: Vector2 = (b - a).normalized()
			var dreh := Basis(Vector3.UP, atan2(richtung.x, richtung.y) + PI * 0.5)
			_box(Vector3(3.3, 1.9, 0.06), Transform3D(basis * dreh, m + basis * Vector3(q.x, 0.95, q.y)), Color(0.75, 0.78, 0.8, 0.55))
	_kran(m, basis, groesse)
	# Bodenplatte und wachsende Wand als Zeichen, dass gebaut wird
	_box(Vector3(groesse.x * 0.5, 0.3, groesse.y * 0.35), Transform3D(basis, m + basis * Vector3(0, 0.15, groesse.y * 0.18)), Color(0.62, 0.62, 0.6))
	_box(Vector3(groesse.x * 0.5, 2.2, 0.3), Transform3D(basis, m + basis * Vector3(0, 1.4, groesse.y * 0.35)), Color(0.7, 0.68, 0.64))
	_schild(text, m + Vector3(0, 6.5, 0), gelb)


func _kran(m: Vector3, basis: Basis, groesse: Vector2) -> void:
	var gelb := Color(0.95, 0.76, 0.19)
	var fuss := m + basis * Vector3(groesse.x * 0.35, 0, groesse.y * 0.35)
	_box(Vector3(0.9, 20.0, 0.9), Transform3D(basis, fuss + Vector3(0, 10.0, 0)), gelb)
	_box(Vector3(16.0, 0.7, 0.7), Transform3D(basis, fuss + basis * Vector3(-6.0, 19.6, 0)), gelb)
	_box(Vector3(3.0, 0.9, 0.9), Transform3D(basis, fuss + basis * Vector3(3.0, 19.6, 0)), Color(0.4, 0.4, 0.42))


func _verkaufsplatz(m: Vector3, basis: Basis, groesse: Vector2) -> void:
	_box(Vector3(6.0, 2.6, 2.4), Transform3D(basis, m + basis * Vector3(-groesse.x * 0.3, 1.3, groesse.y * 0.35)), Color(0.92, 0.92, 0.9))
	_box(Vector3(1.0, 0.9, 0.05), Transform3D(basis, m + basis * Vector3(-groesse.x * 0.3 + 1.5, 1.4, groesse.y * 0.35 - 1.23)), Color(0.55, 0.7, 0.85, 0.7))
	for x in [-0.4, 0.4]:
		for z in [-0.35, 0.35]:
			var fuss := m + basis * Vector3(groesse.x * x, 0, groesse.y * z)
			_box(Vector3(0.15, 6.0, 0.15), Transform3D(basis, fuss + Vector3(0, 3.0, 0)), Color(0.55, 0.57, 0.58))
			_box(Vector3(0.8, 0.2, 0.4), Transform3D(basis, fuss + Vector3(0, 6.0, 0)), Color(1.0, 0.97, 0.85))
	for i in 5:  # Wimpelkette zur Strasse
		_box(Vector3(0.5, 0.5, 0.02), Transform3D(basis, m + basis * Vector3(-groesse.x * 0.4 + i * groesse.x * 0.2, 4.5, -groesse.y * 0.48)),
			[Farben.AKZENT, Color(0.85, 0.2, 0.2), Color(0.2, 0.45, 0.85)][i % 3])


func _autohaus(m: Vector3, basis: Basis, groesse: Vector2) -> void:
	var breite := minf(groesse.x * 0.7, 24.0)
	var tiefe := minf(groesse.y * 0.38, 12.0)
	var z := groesse.y * 0.5 - tiefe * 0.5 - 1.0
	_box(Vector3(breite, 5.2, tiefe), Transform3D(basis, m + basis * Vector3(0, 2.6, z)), Color(0.86, 0.86, 0.84))
	_box(Vector3(breite * 0.8, 3.6, 0.08), Transform3D(basis, m + basis * Vector3(0, 2.0, z - tiefe * 0.5 - 0.05)), Color(0.55, 0.72, 0.85, 0.6))
	_box(Vector3(breite, 0.5, tiefe + 0.6), Transform3D(basis, m + basis * Vector3(0, 5.45, z)), Color(0.25, 0.27, 0.29))
	_box(Vector3(breite * 0.5, 0.9, 0.12), Transform3D(basis, m + basis * Vector3(0, 6.2, z - tiefe * 0.5 - 0.1)), Farben.AKZENT)


func _stufen(m: Vector3, basis: Basis, groesse: Vector2, fertig: Array) -> void:
	if "werbepylon" in fertig:
		var fuss := m + basis * Vector3(groesse.x * 0.45, 0, -groesse.y * 0.48)
		_box(Vector3(1.2, 8.0, 0.5), Transform3D(basis, fuss + Vector3(0, 4.0, 0)), Color(0.25, 0.27, 0.29))
		_box(Vector3(1.4, 1.6, 0.6), Transform3D(basis, fuss + Vector3(0, 7.4, 0)), Farben.AKZENT)
	if "schauraum" in fertig:
		_box(Vector3(groesse.x * 0.35, 3.4, 6.0), Transform3D(basis, m + basis * Vector3(-groesse.x * 0.2, 1.7, -groesse.y * 0.05)),
			Color(0.6, 0.76, 0.88, 0.45))
