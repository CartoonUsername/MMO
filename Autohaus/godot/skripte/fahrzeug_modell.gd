class_name FahrzeugModell
extends RefCounted
## Fahrzeugmodell aus den Massen des Fahrzeugtyps (fahrzeuge_graubox.json), schoener als die Graubox:
## geglaettete Karosserie (Profil zwischen den Stuetzstellen interpoliert, weiche Normalen), Fensterband,
## Kuehlergrill, Scheinwerfer mit Rahmen, Rueckleuchten als Band, Stossfaenger, Spiegel, Tuergriffe und -fugen,
## Kennzeichen vorn und hinten, Raeder mit Speichenfelge und Bremsscheibe.
## Front zeigt nach -Z (wie die Graubox); fahrbare Autos drehen das Modell um 180 Grad (VehicleBody3D faehrt nach +Z).
## Keine importierten Modelle: der Fahrzeugkatalog bleibt die einzige Wahrheit.

const GLAS := Color(0.17, 0.21, 0.26)  # 2026-12-01: heller, die Scheiben wirkten wie schwarze Loecher
const REIFEN := Color(0.055, 0.055, 0.06)
const REIFEN_ALT := Color(0.17, 0.16, 0.15)  # AP114: verwittertes Gummi (Gestaltungswert, Vorschlag Claude)
const PLATT_HOEHE := 0.86  # AP114: platter Reifen, Hoehe relativ zum Raddurchmesser
const FELGE := Color(0.74, 0.76, 0.80)
const CHROM := Color(0.82, 0.84, 0.88)
const DUNKEL := Color(0.09, 0.10, 0.11)
const STUETZSTELLEN := 40  # 2026-12-01: mehr Querschnitte, glattere Spiegelungen


static func baue(typ: Dictionary, lack: Color, zustand: Dictionary = {}, bauform: String = "", mit_raedern: bool = true) -> Node3D:
	var wurzel := Node3D.new()
	wurzel.name = "Modell"
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var radstand := float(typ["radstand"])
	var spur := float(typ["spurweite"])
	var rad_d := float(typ["raddurchmesser"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var hu := float(typ["hoehe_unterbau"])
	if bauform == "":
		bauform = String(typ.get("bauform", "limousine"))
	var schmutz := float(zustand.get("schmutz", 0.2))
	var glanz := float(zustand.get("glanz", 0.6))
	# AP113: Bauplan je Modell (FahrzeugFormen); ohne "form" bleibt alles wie am 2026-12-01.
	var form: Dictionary = typ.get("form", {})
	# Lack wie in echt: farbige Grundschicht (kaum metallisch) unter Klarlack; vorher spiegelte er fast farblos.
	var mat_lack := lackmaterial(lack, glanz, schmutz)
	var mat_glas := material(GLAS.lerp(Color(0.36, 0.35, 0.31), schmutz * 0.4), 0.04 + schmutz * 0.3, 0.35)  # spiegelt den Himmel
	var mat_dunkel := material(DUNKEL, 0.8, 0.0)
	var mat_chrom := material(CHROM, 0.18, 0.9)
	var mat_dach: Material = null
	if "zweifarbig" in form.get("extras", []):
		mat_dach = lackmaterial(Color(0.04, 0.04, 0.045), glanz, schmutz)  # schwarzes Dach

	# Karosserie aus zwei Teilen (2026-12-01, Inhaber: "Autos sehen nicht aus wie Autos"; Vorschlag Claude):
	# Unterbau mit ausgeschnittenen Radlaeufen und Schulterkante, darauf ein eigenes Fensterhaus mit Saeulen und
	# einzelnen Scheiben. Vorher war alles ein runder Schlauch mit aufgeklebtem Fensterband.
	var k := _karosserie(wurzel, typ, bauform, mat_lack, mat_glas, mat_dunkel, mat_dach)
	# AP114: Masse und Achsen fuer die Zustandsschichten des Lacks (Rost an Radlaeufen und Schwellern, Dellen)
	for ml in [mat_lack, mat_dach]:
		if ml != null:
			(ml as ShaderMaterial).set_shader_parameter("masse", Vector4(L, B, hu, bf))
			(ml as ShaderMaterial).set_shader_parameter("achsen", Vector4(radstand, rad_d * 0.5, float(k["radlauf"]), 0.0))
	var w_vorn: float = k["breite_vorn"]
	var w_hinten: float = k["breite_hinten"]

	# Stossfaenger vorn und hinten: in Wagenfarbe (aeltere Kleinwagen dunkel), unten ein dunkler Streifen;
	# AP113: Stil aus dem Bauplan (lack, dunkel, chrom), Chrom schmaler
	var stoss := str(form.get("stoss", ""))
	var mat_stoss: Material = mat_dunkel if k["einfach"] else mat_lack
	match stoss:
		"dunkel":
			mat_stoss = mat_dunkel
		"lack":
			mat_stoss = mat_lack
		"chrom":
			mat_stoss = mat_chrom
	var stoss_r := 0.075 if stoss == "chrom" else 0.11
	for s in [-1, 1]:
		var st := kapsel(stoss_r, 2.0 * (w_vorn if s < 0 else w_hinten) * 0.99, mat_stoss)
		st.rotation_degrees = Vector3(0, 0, 90)
		st.position = Vector3(0, bf + 0.24, s * (L * 0.5 - 0.08))
		wurzel.add_child(st)
		var unten := box(Vector3(B * 0.80, 0.07, 0.16), mat_dunkel)
		unten.position = Vector3(0, bf + 0.10, s * (L * 0.5 - 0.07))
		wurzel.add_child(unten)
	# Schweller nur zwischen den Radlaeufen
	var r_lauf: float = k["radlauf"]
	var schweller := box(Vector3(B * 0.925, 0.09, maxf(0.2, radstand - 2.0 * r_lauf - 0.06)), mat_dunkel)
	schweller.position = Vector3(0, bf + 0.075, 0)
	wurzel.add_child(schweller)
	# Front: Grill zwischen den Scheinwerfern (AP113: Grill und Scheinwerfer nach Bauplan)
	_front(wurzel, form, k, B, L, bf, stoss_r, mat_lack, mat_dunkel, mat_chrom)
	for seite in [-1, 1]:
		# Aussenspiegel am Fuss der A-Saeule, mit kurzem Arm
		var spiegel_x: float = k["kabine_breite"] + 0.05
		var spiegel := box(Vector3(0.09, 0.11, 0.15), mat_lack)
		spiegel.position = Vector3(seite * spiegel_x, hu + 0.09, float(k["a_fuss"]) + 0.16)
		wurzel.add_child(spiegel)
		var arm := box(Vector3(0.09, 0.03, 0.05), mat_dunkel)
		arm.position = Vector3(seite * (spiegel_x - 0.07), hu + 0.06, float(k["a_fuss"]) + 0.16)
		wurzel.add_child(arm)
		# Tuerfugen von Unterkante bis Schulter, Griffe kurz vor der hinteren Fuge jeder Tuer
		var fugen: Array = k["fugen"]
		for i in fugen.size():
			var z: float = fugen[i]
			var fuge := box(Vector3(0.012, hu - bf - 0.16, 0.012), mat_dunkel)
			fuge.position = Vector3(seite * (B * 0.5 + 0.003), bf + 0.07 + (hu - bf - 0.16) * 0.5, z)
			wurzel.add_child(fuge)
			if i > 0:
				var griff := box(Vector3(0.025, 0.035, 0.13), mat_chrom if not k["einfach"] else mat_dunkel)
				griff.position = Vector3(seite * (B * 0.5 + 0.008), hu - 0.11, z - 0.20)
				wurzel.add_child(griff)
	# Rueckleuchten mit dunklem Gehaeuse, dezent leuchtend (AP113: Form nach Bauplan)
	var gehaeuse := material(Color(0.05, 0.05, 0.055), 0.4, 0.2)
	_heck(wurzel, form, k, B, L)
	# Kennzeichen vorn und hinten auf dem Stossfaenger
	for s in [-1, 1]:
		var rand := box(Vector3(0.50, 0.13, 0.02), gehaeuse)
		rand.position = Vector3(0, bf + 0.26, s * (L * 0.5 + 0.035))
		wurzel.add_child(rand)
		var schild := box(Vector3(0.46, 0.10, 0.025), material(Color(0.80, 0.80, 0.76), 0.6, 0.0))
		schild.position = rand.position
		wurzel.add_child(schild)
	_anbauten(wurzel, typ, form, bauform, k, mat_lack, mat_dunkel, mat_chrom)

	if mit_raedern:
		# AP114: Reifen nach Zustand; ein platter Reifen (nur stehende Modelle) an einer Ecke nach Saat
		var abgefahren := float(zustand.get("reifen_abnutzung", 0.0))
		var platt_ecke := int(zustand.get("saat", 0)) % 4 if bool(zustand.get("platt", false)) else -1
		var ecke := 0
		for seite in [-1, 1]:
			for achse in [-1, 1]:
				var r := rad(typ, abgefahren)
				r.position = Vector3(seite * (spur * 0.5 + rad_versatz(typ)), rad_d * 0.5, achse * radstand * 0.5)
				if ecke == platt_ecke:
					r.scale = Vector3(1.0, PLATT_HOEHE, 1.0 + (1.0 - PLATT_HOEHE) * 0.5)
					r.position.y = rad_d * 0.5 * PLATT_HOEHE
				r.name = "Rad_%d_%d" % [seite, achse]
				wurzel.add_child(r)
				ecke += 1
	return wurzel


## Wie weit das sichtbare Rad ueber die Spur hinaus nach aussen sitzt, damit die Reifenflanke knapp aus der
## Karosserie schaut (das Loft hat keine Radausschnitte). Nur Optik; die Physik rechnet mit der Spurweite.
static func rad_versatz(typ: Dictionary) -> float:
	return maxf(0.0, float(typ["breite"]) * 0.5 - (float(typ["spurweite"]) * 0.5 + float(typ["radbreite"]) * 0.5) + 0.025)


## Ein Rad: Reifen, Speichenfelge mit fuenf Speichen, Nabe, Bremsscheibe. Achse entlang X.
static func rad(typ: Dictionary, abgefahren: float = 0.0) -> Node3D:
	# Schichten von aussen nach innen, jede etwas breiter als die vorige, damit sie seitlich sichtbar bleibt.
	# Felgenstil nach Klasse (Vorschlag Claude 2026-12-01): kleine Einsteigerautos fahren Stahlfelgen mit
	# Radkappe, Mittelklasse fuenf Speichen, grosse und sportliche Wagen zehn schmale Speichen.
	var r := Node3D.new()
	var d := float(typ["raddurchmesser"])
	var b := float(typ["radbreite"])
	var stil := felgenstil(typ)
	# AP114: abgefahrene, alte Reifen werden grau und stumpf
	var reifen := material(REIFEN.lerp(REIFEN_ALT, abgefahren), 0.9 + abgefahren * 0.1, 0.0)
	var flanke := zylinder(d * 0.5, b, reifen, 36)  # AP126: Reifenrund bleibt rund, Rest weniger
	flanke.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(flanke)
	var lauf := zylinder(d * 0.47, b + 0.016, material(Color(0.075, 0.075, 0.08).lerp(REIFEN_ALT * 1.15, abgefahren), 0.85 + abgefahren * 0.15, 0.0), 36)  # Flanke leicht heller abgesetzt
	lauf.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(lauf)
	if stil == "stahl":
		var stahl := material(Color(0.36, 0.37, 0.39), 0.55, 0.4)
		var felge := zylinder(d * 0.31, b + 0.024, stahl)
		felge.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(felge)
		var kappe := zylinder(d * 0.28, b + 0.04, material(Color(0.68, 0.69, 0.71), 0.35, 0.6))
		kappe.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(kappe)
		for i in 8:  # Luftschlitze der Radkappe
			var halter := Node3D.new()
			halter.rotation = Vector3(TAU / 8.0 * i, 0, 0)
			var schlitz := box(Vector3(b + 0.046, d * 0.03, d * 0.07), material(Color(0.12, 0.12, 0.13), 0.7, 0.0))
			schlitz.position = Vector3(0, 0, d * 0.19)
			halter.add_child(schlitz)
			r.add_child(halter)
		var mitte := zylinder(d * 0.06, b + 0.05, stahl)
		mitte.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(mitte)
		return r
	if stil == "aero":  # AP113: glatte Scheibe mit fuenf kurzen Schlitzen (Elektro und Hybrid)
		var scheibe := zylinder(d * 0.33, b + 0.026, material(Color(0.30, 0.31, 0.33), 0.35, 0.65))
		scheibe.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(scheibe)
		for i in 5:
			var halter := Node3D.new()
			halter.rotation = Vector3(TAU / 5.0 * i, 0, 0)
			var schlitz := box(Vector3(b + 0.034, d * 0.05, d * 0.10), material(Color(0.10, 0.10, 0.11), 0.6, 0.3))
			schlitz.position = Vector3(0, 0, d * 0.22)
			halter.add_child(schlitz)
			r.add_child(halter)
		var deckel := zylinder(d * 0.07, b + 0.05, material(CHROM, 0.2, 0.9))
		deckel.rotation_degrees = Vector3(0, 0, 90)
		r.add_child(deckel)
		return r
	var felge_mat := material(FELGE, 0.25, 0.8)
	var ring := zylinder(d * 0.33, b + 0.024, felge_mat)
	ring.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(ring)
	var innen := zylinder(d * 0.29, b + 0.032, material(Color(0.10, 0.10, 0.11), 0.6, 0.3))
	innen.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(innen)
	var anzahl := 10 if stil == "sport" else 5
	for i in anzahl:
		var halter := Node3D.new()
		halter.rotation = Vector3(TAU / anzahl * i, 0, 0)
		var sp := box(Vector3(b + 0.04, d * (0.03 if stil == "sport" else 0.05), d * 0.27), felge_mat)
		sp.position = Vector3(0, 0, d * 0.14)
		halter.add_child(sp)
		r.add_child(halter)
	var nabe := zylinder(d * 0.07, b + 0.05, material(CHROM, 0.2, 0.9))
	nabe.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(nabe)
	return r


## Preisschild hinter der Windschutzscheibe (Kap. 05b Nr. 34, AP68): weisse Karte mit grosser roter Preiszeile
## (ohne Ziffern, 05 §3: kein kleiner Text im 3D-Raum), liegt schraeg auf dem Armaturenbrett. Lage im Modell (Front -Z).
static func preisschild(typ: Dictionary) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	WeltRequisiten.kiste(st, Vector3(0.36, 0.26, 0.01), Vector3.ZERO, Color(0.96, 0.96, 0.93))
	WeltRequisiten.kiste(st, Vector3(0.26, 0.08, 0.012), Vector3(0, 0.03, -0.001), Color(0.82, 0.12, 0.10))
	WeltRequisiten.kiste(st, Vector3(0.24, 0.02, 0.012), Vector3(0, -0.05, -0.001), Color(0.25, 0.25, 0.27))
	WeltRequisiten.kiste(st, Vector3(0.18, 0.02, 0.012), Vector3(0, -0.085, -0.001), Color(0.25, 0.25, 0.27))
	var mi := MeshInstance3D.new()
	mi.name = "Preisschild"  # text-ok: Knotenname
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.6
	m.emission_enabled = true  # leicht hell, damit die Karte hinter dem getoenten Glas lesbar bleibt
	m.emission = Color(0.25, 0.25, 0.24)
	mi.material_override = m
	# Auf der Windschutzscheibe, Beifahrerseite (+X), in deren Neigung; die Scheibe ist undurchsichtig getoent
	var hu := float(typ["hoehe_unterbau"])
	var kh := float(typ["hoehe"]) - hu
	var bauform := str(typ.get("bauform", "limousine"))
	var a_fuss := _a_fuss(typ, bauform)
	var lauf := kh * float(_formwerte(typ, bauform)["scheibe"])
	var phi := atan2(lauf, kh)
	var u := 0.28
	var basis := Basis(Vector3.RIGHT, phi)
	var aussen := basis * Vector3(0, 0, -1)
	mi.transform = Transform3D(basis, Vector3(0.28, hu + kh * (1.0 - pow(1.0 - u, 1.3)), a_fuss + lauf * u) + aussen * 0.02)
	mi.visibility_range_end = 60.0
	return mi


## Laub oder Schnee auf Dach und Haube (AP82): Schnee als flache weisse Platten, Laub als verstreute kleine Blaetter.
## Lage im Modell (Front -Z); dichte 0..1.
static func standzeit_spur(typ: Dictionary, schnee: bool, dichte: float, saat: int, auf: Callable = Callable()) -> MeshInstance3D:
	var rs := float(typ["radstand"])
	var hu := float(typ["hoehe_unterbau"])
	var H := float(typ["hoehe"])
	var B := float(typ["breite"])
	var L := float(typ["laenge"])
	var bauform := str(typ.get("bauform", "limousine"))
	var f := _formwerte(typ, bauform)
	var a_fuss := _a_fuss(typ, bauform)
	var a_kopf := a_fuss + (H - hu) * float(f["scheibe"])
	var dach_ende := a_kopf + maxf(0.6, rs * 0.45)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	if schnee:
		var weiss := Color(0.93, 0.94, 0.96)
		var dach_z := (a_kopf + dach_ende) * 0.5
		var haube_z := (-L * 0.5 + a_fuss) * 0.5 + 0.1
		WeltRequisiten.kiste(st, Vector3(B * 0.62, 0.07 * dichte + 0.02, (dach_ende - a_kopf) * 0.9), Vector3(0, _auflage(auf, 0.0, dach_z, H) + 0.02, dach_z), weiss)
		WeltRequisiten.kiste(st, Vector3(B * 0.7, 0.05 * dichte + 0.015, (a_fuss + L * 0.5) * 0.6), Vector3(0, _auflage(auf, 0.0, haube_z, hu) + 0.03, haube_z), weiss)
	else:
		var n := int(12 + 40 * dichte)
		for i in n:
			var auf_dach := rng.randf() < 0.6
			var z := rng.randf_range(a_kopf, dach_ende) if auf_dach else rng.randf_range(-L * 0.5 + 0.3, a_fuss)
			var y := H + 0.012 if auf_dach else hu + 0.02
			var x := rng.randf_range(-B * 0.3, B * 0.3)
			y = _auflage(auf, x, z, y - 0.012) + 0.012
			var farbe := Color(0.72, 0.40, 0.16).lerp(Color(0.80, 0.62, 0.22), rng.randf())
			var lage := Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, y, z))
			var blatt := BoxMesh.new()
			blatt.size = Vector3(0.09, 0.008, 0.06)
			WeltRequisiten.teil(st, blatt, lage, farbe)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.9
	mi.material_override = m
	mi.visibility_range_end = 120.0
	return mi


## Hoehe der Karosserie unter Laub oder Schnee; ohne Netz oder Treffer die Hoehe aus dem Bauplan.
static func _auflage(auf: Callable, x: float, z: float, sonst: float) -> float:
	if not auf.is_valid():
		return sonst
	var y: float = auf.call(x, z)
	return y if y > 0.0 else sonst


## Einsteiger (kurz, Schraeg- oder Stufenheck bis 4,3 m): Stahl; Sport und grosse Wagen: viele Speichen; sonst fuenf.
## AP113: ein Bauplan kann den Stil vorgeben (stahl, speiche, sport, aero).
static func felgenstil(typ: Dictionary) -> String:
	var vorgabe := str(typ.get("form", {}).get("felge", ""))
	if vorgabe != "":
		return vorgabe
	var L := float(typ["laenge"])
	var bf_ := String(typ.get("bauform", ""))
	if bf_ in ["coupe", "cabrio"] or L >= 4.9:
		return "sport"
	if L <= 4.3 and bf_ in ["schraegheck", "limousine"]:
		return "stahl"
	return "speiche"


## Profil zwischen den Stuetzstellen weich interpolieren (Catmull-Rom je Wert), damit die Silhouette fliesst.
static func glaetten(profil: Array, anzahl: int = STUETZSTELLEN) -> Array:
	if profil.size() < 3:
		return profil
	var aus: Array = []
	var schluessel := ["unten", "oben", "breite_unten", "breite_oben", "kante"]
	for i in anzahl:
		var t := float(i) / float(anzahl - 1) * float(profil.size() - 1)
		var k := mini(int(floor(t)), profil.size() - 2)
		var u := t - k
		var p0: Dictionary = profil[maxi(0, k - 1)]
		var p1: Dictionary = profil[k]
		var p2: Dictionary = profil[k + 1]
		var p3: Dictionary = profil[mini(profil.size() - 1, k + 2)]
		var s := {"z": lerpf(float(p1["z"]), float(p2["z"]), u)}
		for key in schluessel:
			var v := _catmull(float(p0.get(key, 0.3)), float(p1.get(key, 0.3)), float(p2.get(key, 0.3)), float(p3.get(key, 0.3)), u)
			s[key] = v
		s["oben"] = maxf(float(s["oben"]), float(s["unten"]) + 0.02)
		aus.append(s)
	return aus


static func _catmull(a: float, b: float, c: float, d: float, t: float) -> float:
	return 0.5 * ((2.0 * b) + (-a + c) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (-a + 3.0 * b - 3.0 * c + d) * t * t * t)


## Loft mit gerundetem Querschnitt (zehn Punkte) und weichen Normalen.
static func loft(profil: Array, laenge: float, mat: Material, aufblasen: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var ringe: Array = []
	for s in profil:
		ringe.append(_ring(s, laenge, aufblasen))
	for i in range(ringe.size() - 1):
		var a: Array = ringe[i]
		var b: Array = ringe[i + 1]
		for k in a.size():
			var k2 := (k + 1) % a.size()
			st.add_vertex(a[k]); st.add_vertex(a[k2]); st.add_vertex(b[k2])
			st.add_vertex(a[k]); st.add_vertex(b[k2]); st.add_vertex(b[k])
	for ende in [0, ringe.size() - 1]:
		var ring: Array = ringe[ende]
		var mitte := Vector3.ZERO
		for p in ring:
			mitte += p
		mitte /= ring.size()
		for k in ring.size():
			var k2 := (k + 1) % ring.size()
			if ende == 0:
				st.add_vertex(mitte); st.add_vertex(ring[k2]); st.add_vertex(ring[k])
			else:
				st.add_vertex(mitte); st.add_vertex(ring[k]); st.add_vertex(ring[k2])
	st.generate_normals()
	st.index()  # wie Box und Kapsel indiziert, sonst verliert das Backen (gleiches Material) die Karosserie
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


static func _ring(s: Dictionary, laenge: float, auf: float) -> Array:
	var z := float(s["z"]) * laenge
	var u := float(s["unten"]) - auf
	var o := float(s["oben"]) + auf
	var bu := float(s["breite_unten"]) * 0.5 + auf
	var bo := float(s["breite_oben"]) * 0.5 + auf
	var kante := clampf(float(s.get("kante", 0.3)), 0.05, 0.9)
	var h := maxf(o - u, 0.02)
	var punkte: Array = [Vector3(-bu, u, z)]
	# linke Flanke mit leichter Bauchung, gerundete Schulter, Dach, rechte Seite gespiegelt
	var bauch := maxf(bu, bo) + 0.015
	punkte.append(Vector3(-bauch, u + h * 0.35, z))
	for i in 7:
		var w := PI * 0.5 * float(i) / 6.0
		var rx := bo * kante * 0.55
		var ry := h * kante * 0.55
		punkte.append(Vector3(-bo + rx - rx * cos(w), o - ry + ry * sin(w), z))
	var rechts: Array = []
	for i in range(punkte.size() - 1, -1, -1):
		var p: Vector3 = punkte[i]
		rechts.append(Vector3(-p.x, p.y, p.z))
	return punkte + rechts


# ------------------------------------------------------------------ Karosserie (2026-12-01)
## Form je Bauform: Windschutzscheibe (Lauf in Hoehen der Kabine), Heck (stufe oder steil), Ende und Hoehe der
## Kabine hinten, Dachbreite. Gestaltungswerte (Vorschlag Claude), keine Spielzahlen.
const FORMEN := {
	"schraegheck": {"scheibe": 1.35, "heck": "steil", "ende": -0.10, "lauf_hinten": 0.85, "h_ende": 0.22, "dach": 0.80},
	"limousine": {"scheibe": 1.45, "heck": "stufe", "ende": 0.0, "lauf_hinten": 1.55, "h_ende": 0.0, "dach": 0.80},
	"kombi": {"scheibe": 1.40, "heck": "steil", "ende": -0.08, "lauf_hinten": 0.35, "h_ende": 0.70, "dach": 0.82},
	"suv": {"scheibe": 1.10, "heck": "steil", "ende": -0.10, "lauf_hinten": 0.40, "h_ende": 0.68, "dach": 0.85},
	"kastenwagen": {"scheibe": 0.55, "heck": "steil", "ende": -0.04, "lauf_hinten": 0.06, "h_ende": 0.95, "dach": 0.93},
	"coupe": {"scheibe": 1.90, "heck": "stufe", "ende": 0.0, "lauf_hinten": 2.0, "h_ende": 0.0, "dach": 0.78},
	"cabrio": {"scheibe": 1.90, "heck": "stufe", "ende": 0.0, "lauf_hinten": 1.8, "h_ende": 0.0, "dach": 0.78},
	# AP113 (Vorschlag Claude): Pritsche mit Einzelkabine, Hochdachkombi, kastenfoermiger Gelaendewagen mit flacher Haube
	"pritsche": {"scheibe": 0.55, "heck": "pritsche", "ende": 0.0, "lauf_hinten": 0.05, "h_ende": 0.95, "dach": 0.93},
	"hochdach": {"scheibe": 0.95, "heck": "steil", "ende": -0.05, "lauf_hinten": 0.10, "h_ende": 0.90, "dach": 0.90},
	"gelaende": {"scheibe": 0.55, "heck": "steil", "ende": -0.12, "lauf_hinten": 0.10, "h_ende": 0.88, "dach": 0.90, "nase": 0.45},
	# AP115 (Vorschlag Claude): Pick-up mit Haube, Doppelkabine ("kabine" m statt PRITSCHE_KABINE) und Ladeflaeche
	"pickup": {"scheibe": 1.0, "heck": "pritsche", "ende": 0.0, "lauf_hinten": 0.08, "h_ende": 0.92, "dach": 0.90, "nase": 0.5, "kabine": 1.6},
}
const PRITSCHE_KABINE := 1.05  ## m vom oberen Ende der Windschutzscheibe bis zur Rueckwand


## Formwerte der Bauform, mit den Faktoren des Bauplans (scheibe, heck, dachbreite, nase); ohne Bauplan unveraendert.
static func _formwerte(typ: Dictionary, bauform: String) -> Dictionary:
	var f: Dictionary = FORMEN.get(bauform, FORMEN["limousine"]).duplicate()
	var form: Dictionary = typ.get("form", {})
	f["scheibe"] = float(f["scheibe"]) * float(form.get("scheibe", 1.0))
	f["lauf_hinten"] = float(f["lauf_hinten"]) * float(form.get("heck", 1.0))
	f["dach"] = minf(0.97, float(f["dach"]) * float(form.get("dachbreite", 1.0)))
	f["nase"] = float(f.get("nase", 1.0)) * float(form.get("nase", 1.0))
	return f


## Frontlenker: Kabine ueber der Vorderachse (Kastenwagen, Pritsche).
static func _frontlenker(bauform: String) -> bool:
	return bauform in ["kastenwagen", "pritsche"]


## Fuss der A-Saeule (Beginn der Windschutzscheibe) entlang der Laenge.
static func _a_fuss(typ: Dictionary, bauform: String) -> float:
	if _frontlenker(bauform):
		return -float(typ["laenge"]) * 0.5 + 0.55
	return -float(typ["radstand"]) * 0.5 + float(typ["raddurchmesser"]) * 0.55


## Baut Unterbau, Fensterhaus, Scheiben und Radhaeuser in die Wurzel und gibt Lagen fuer die Anbauteile zurueck.
static func _karosserie(wurzel: Node3D, typ: Dictionary, bauform: String, lack: Material, glas: Material, dunkel: Material, dach: Material = null) -> Dictionary:
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var H := float(typ["hoehe"])
	var hu := float(typ["hoehe_unterbau"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var rs := float(typ["radstand"])
	var rd := float(typ["raddurchmesser"])
	var f := _formwerte(typ, bauform)
	var kh := H - hu
	var stufe: bool = f["heck"] == "stufe"
	var r_lauf := rd * 0.5 + 0.055
	# Laengslagen der Kabine
	var a_fuss := _a_fuss(typ, bauform)
	var a_kopf := a_fuss + kh * float(f["scheibe"])
	var ende := L * 0.5 + float(f["ende"])
	if stufe:
		ende = rs * 0.5 + rd * (0.25 if bauform == "limousine" else 0.1)
	elif f["heck"] == "pritsche":
		ende = a_kopf + float(f.get("kabine", PRITSCHE_KABINE))
	var c_kopf := maxf(a_kopf + 0.35, ende - kh * float(f["lauf_hinten"]))
	var h_ende := kh * float(f["h_ende"])
	var vorn_drop := 0.06 if _frontlenker(bauform) else 0.0
	var nase := float(f["nase"])
	# Seitenlinie des Unterbaus: Oberkante (Haube, Kofferraum) und Unterkante, je Laengsstelle
	var oben_pkt: Array = [[-L * 0.5, hu - 0.24 * nase + vorn_drop], [-L * 0.5 + 0.10, hu - 0.14 * nase + vorn_drop],
		[-L * 0.5 + 0.40, hu - 0.08 * nase + vorn_drop * 0.5], [a_fuss, hu]]
	if stufe:
		oben_pkt += [[ende, hu + 0.03], [L * 0.5 - 0.12, hu + 0.04], [L * 0.5, hu - 0.12]]
	else:
		oben_pkt += [[L * 0.5 - 0.10, hu], [L * 0.5, hu - 0.16]]
	var unten_pkt: Array = [[-L * 0.5, bf + 0.20], [-L * 0.5 + 0.30, bf + 0.04], [L * 0.5 - 0.30, bf + 0.04], [L * 0.5, bf + 0.22]]
	var ringe: Array = []
	var n := 72
	for i in n + 1:
		var z := -L * 0.5 + L * float(i) / n
		var o := _kurve(oben_pkt, z)
		var u := _kurve(unten_pkt, z)
		for achse in [-1.0, 1.0]:
			var d := absf(z - achse * rs * 0.5)
			if d < r_lauf:
				u = maxf(u, rd * 0.5 + sqrt(r_lauf * r_lauf - d * d))  # Radlauf ausgeschnitten
		ringe.append(_unterbau_ring(z, u, maxf(o, u + 0.05), _halbe_breite(B, L, z)))
	wurzel.add_child(_loft_ringe(ringe, lack, "Karosserie"))  # text-ok: Knotenname
	# Fensterhaus: Kabine in Wagenfarbe (Cabrio: dunkles Verdeck), Saeulen bleiben stehen, wo keine Scheibe liegt
	var form := {"a_fuss": a_fuss, "a_kopf": a_kopf, "c_kopf": c_kopf, "ende": ende, "hu": hu, "H": H, "h_ende": h_ende,
		"B": B, "L": L, "dach": float(f["dach"])}
	var kabine := _kabine_mesh(form, 0.0, a_fuss, ende, 0.0, 1.0, 34, 26, true)
	kabine.material_override = dunkel if bauform == "cabrio" else (dach if dach != null else lack)
	kabine.name = "Kabine"
	wurzel.add_child(kabine)
	if f["heck"] == "pritsche":
		_pritsche(wurzel, ende + 0.06, L, B, hu, dunkel)
	var b_saeule := a_kopf + (c_kopf - a_kopf) * 0.42
	var scheiben: Array = [[a_fuss + 0.03, a_kopf - 0.02, 0.255, 0.745]]  # Windschutzscheibe
	if ende - c_kopf > 0.12:
		scheiben.append([c_kopf + 0.03, ende - 0.03, 0.255, 0.745])  # Heckscheibe
	var seiten: Array = []
	match bauform:
		"coupe", "cabrio":
			seiten.append([a_fuss + (a_kopf - a_fuss) * 0.3, c_kopf + (ende - c_kopf) * 0.2])
		"kastenwagen", "pritsche":
			seiten.append([a_fuss + (a_kopf - a_fuss) * 0.2, a_kopf + 0.55])
		"kombi", "suv", "hochdach", "gelaende":
			seiten += [[a_fuss + (a_kopf - a_fuss) * 0.25, b_saeule - 0.05], [b_saeule + 0.05, c_kopf - 0.04], [c_kopf + 0.06, ende - 0.14]]
		"schraegheck":
			seiten += [[a_fuss + (a_kopf - a_fuss) * 0.25, b_saeule - 0.05], [b_saeule + 0.05, c_kopf - 0.03]]
		_:
			seiten += [[a_fuss + (a_kopf - a_fuss) * 0.25, b_saeule - 0.05], [b_saeule + 0.05, c_kopf + (ende - c_kopf) * 0.3]]
	for s in seiten:
		if s[1] - s[0] > 0.1:
			scheiben.append([s[0], s[1], 0.035, 0.195])
			scheiben.append([s[0], s[1], 0.805, 0.965])
	var glas_mat: Material = glas.duplicate()
	(glas_mat as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in scheiben.size():
		var sch: Array = scheiben[i]
		var g := _kabine_mesh(form, 0.007, sch[0], sch[1], sch[2], sch[3], 8, 8, false)
		g.name = "Fenster" if i == 0 else "Fenster%d" % i  # text-ok: Knotenname
		g.material_override = glas_mat
		wurzel.add_child(g)
	# Radhaeuser: dunkle Scheibe hinter jedem Rad, fuellt den Ausschnitt
	for achse in [-1.0, 1.0]:
		var haus := zylinder(r_lauf - 0.006, B * 0.90, dunkel)
		haus.rotation_degrees = Vector3(0, 0, 90)
		haus.position = Vector3(0, rd * 0.5, achse * rs * 0.5)
		wurzel.add_child(haus)
	# Tuerfugen: vorn an der A-Saeule, an der B-Saeule, hinten vor dem Radlauf (zweitueriger: eine Tuer)
	var fugen: Array = [a_fuss + 0.02]
	if bauform in ["coupe", "cabrio"]:
		fugen.append(a_kopf + (c_kopf - a_kopf) * 0.75)
	elif bauform == "kastenwagen":
		fugen += [a_kopf + 0.55, a_kopf + 1.75]
	elif bauform == "pritsche":
		fugen.append(a_kopf + 0.55)
	else:
		fugen += [b_saeule, rs * 0.5 - r_lauf - 0.03]
	var z_vorn := -L * 0.5 + 0.03
	var z_hinten := L * 0.5 - 0.03
	return {"breite_vorn": _halbe_breite(B, L, z_vorn), "breite_hinten": _halbe_breite(B, L, z_hinten),
		"vorn_unten": _kurve(unten_pkt, z_vorn), "vorn_oben": _kurve(oben_pkt, z_vorn),
		"hinten_unten": _kurve(unten_pkt, z_hinten), "hinten_oben": _kurve(oben_pkt, z_hinten),
		"a_fuss": a_fuss, "fugen": fugen, "kabine_breite": _halbe_breite(B, L, a_fuss + 0.16) * 0.93, "radlauf": r_lauf, "einfach": felgenstil(typ) == "stahl",
		"a_kopf": a_kopf, "c_kopf": c_kopf, "ende": ende, "stufe": stufe, "heck": str(f["heck"]), "nase": nase, "kabine": form}


## Ladeflaeche hinter der Kabine (AP113): dunkler Boden, Bordwaende aus Aluminium.
static func _pritsche(w: Node3D, z0: float, L: float, B: float, hu: float, dunkel: Material) -> void:
	var z1 := L * 0.5 - 0.04
	var mitte := (z0 + z1) * 0.5
	var laenge := z1 - z0
	if laenge < 0.4:
		return
	var alu := material(Color(0.60, 0.62, 0.64), 0.35, 0.7)
	var hw := _halbe_breite(B, L, mitte) * 0.98
	_teil(w, box(Vector3(hw * 2.0, 0.04, laenge), dunkel), Vector3(0, hu + 0.03, mitte))
	for seite in [-1, 1]:
		_teil(w, box(Vector3(0.04, 0.40, laenge), alu), Vector3(seite * (hw - 0.02), hu + 0.24, mitte))
	_teil(w, box(Vector3(hw * 2.0, 0.46, 0.05), alu), Vector3(0, hu + 0.27, z0 + 0.025))
	_teil(w, box(Vector3(hw * 2.0, 0.40, 0.04), alu), Vector3(0, hu + 0.24, z1 - 0.02))


static func _teil(w: Node3D, mi: Node3D, lage: Vector3, drehung := Vector3.ZERO) -> Node3D:
	mi.position = lage
	mi.rotation = drehung
	w.add_child(mi)
	return mi


## Runde Leuchte: Ring und Glas als Zylinder entlang Z; richtung -1 zeigt nach vorn (-Z), +1 nach hinten.
static func _rund(w: Node3D, lage: Vector3, r: float, ring: Material, glas: Material, richtung: float = -1.0) -> void:
	_teil(w, zylinder(r + 0.012, 0.05, ring, 16), lage, Vector3(PI * 0.5, 0, 0))
	_teil(w, zylinder(r, 0.06, glas, 16), lage + Vector3(0, 0, 0.012 * richtung), Vector3(PI * 0.5, 0, 0))


# ------------------------------------------------------------------ Gesicht, Heck, Anbauten (AP113)
## Grill und Scheinwerfer nach Bauplan. Ohne Bauplan: Leistengrill und Rechteckscheinwerfer mit Chromrahmen (Stand
## 2026-12-01). Gestaltungswerte (Vorschlag Claude), keine Spielzahlen.
static func _front(w: Node3D, form: Dictionary, k: Dictionary, B: float, L: float, bf: float, stoss_r: float, lack: Material, dunkel: Material, chrom: Material) -> void:
	var vu: float = k["vorn_unten"]
	var vo: float = k["vorn_oben"]
	var wv: float = k["breite_vorn"]
	var z := -L * 0.5
	var grill_y := lerpf(vu, vo, 0.55)
	var gh := clampf((vo - vu) * 0.42, 0.10, 0.26)
	var gb := B * 0.40 * float(form.get("grill_breite", 1.0))
	var kennzeichen_oben := bf + 0.335
	match str(form.get("grill", "leisten")):
		"gitter":  # grobes Gitter mit Streben
			var grau := material(Color(0.28, 0.29, 0.30), 0.6, 0.2)
			_teil(w, box(Vector3(gb * 1.12, gh * 1.2, 0.04), dunkel), Vector3(0, grill_y, z - 0.004))
			for i in 6:
				_teil(w, box(Vector3(0.022, gh * 1.15, 0.05), grau), Vector3(gb * 1.03 * (float(i) / 5.0 - 0.5), grill_y, z - 0.008))
			for j in [-1, 1]:
				_teil(w, box(Vector3(gb * 1.08, 0.022, 0.05), grau), Vector3(0, grill_y + j * gh * 0.2, z - 0.008))
		"schlitz":  # schmaler Schlitz, seitliche Einlaesse in der Schuerze
			_teil(w, box(Vector3(gb * 0.85, 0.045, 0.04), dunkel), Vector3(0, grill_y + gh * 0.25, z - 0.004))
			for seite in [-1, 1]:
				_teil(w, box(Vector3(B * 0.16, 0.07, 0.03), dunkel), Vector3(seite * B * 0.27, bf + 0.20, z - 0.03))
		"rahmen":  # Chromrahmen mit Mittelstrebe
			_teil(w, box(Vector3(gb, gh, 0.04), dunkel), Vector3(0, grill_y, z - 0.004))
			for s in [-1, 1]:
				_teil(w, box(Vector3(gb + 0.04, 0.022, 0.05), chrom), Vector3(0, grill_y + s * (gh * 0.5 + 0.005), z - 0.008))
				_teil(w, box(Vector3(0.022, gh + 0.04, 0.05), chrom), Vector3(s * (gb * 0.5 + 0.005), grill_y, z - 0.008))
			_teil(w, box(Vector3(gb * 0.95, 0.014, 0.05), chrom), Vector3(0, grill_y, z - 0.01))
		"trapez":  # Chromspange oben, breite Oeffnung darunter
			_teil(w, box(Vector3(gb * 0.8, 0.028, 0.05), chrom), Vector3(0, grill_y + gh * 0.38, z - 0.008))
			_teil(w, box(Vector3(gb * 1.2, gh * 0.75, 0.04), dunkel), Vector3(0, grill_y - gh * 0.08, z - 0.004))
		"hochrahmen":  # hoher Rahmengrill bis in den Stossfaenger, senkrechte Streben
			var hh := minf(gh * 1.5, vo - kennzeichen_oben + 0.01)
			var hy := kennzeichen_oben + hh * 0.5
			var hb := gb * 0.7
			_teil(w, box(Vector3(hb, hh, 0.04), dunkel), Vector3(0, hy, z - 0.035))
			for s in [-1, 1]:
				_teil(w, box(Vector3(hb + 0.04, 0.022, 0.05), chrom), Vector3(0, hy + s * (hh * 0.5 + 0.005), z - 0.04))
				_teil(w, box(Vector3(0.022, hh + 0.04, 0.05), chrom), Vector3(s * (hb * 0.5 + 0.005), hy, z - 0.04))
			for i in 5:
				_teil(w, box(Vector3(0.012, hh * 0.92, 0.05), chrom), Vector3(hb * (float(i + 1) / 6.0 - 0.5), hy, z - 0.042))
		"mund":  # breiter, tiefer Lufteinlass im Stossfaenger
			_teil(w, box(Vector3(B * 0.60, 0.12, 0.03), dunkel), Vector3(0, bf + 0.24, z - 0.027))
			_teil(w, box(Vector3(B * 0.62, 0.016, 0.035), chrom), Vector3(0, bf + 0.31, z - 0.028))
		"geschlossen":  # glatte Front in Wagenfarbe, kleiner Einlass unten
			_teil(w, box(Vector3(gb * 1.1, gh * 0.9, 0.03), lack), Vector3(0, grill_y, z - 0.002))
			_teil(w, box(Vector3(gb * 0.9, 0.012, 0.035), dunkel), Vector3(0, grill_y + gh * 0.2, z - 0.005))
			_teil(w, box(Vector3(B * 0.42, 0.06, 0.03), dunkel), Vector3(0, bf + 0.17, z - 0.04))
		_:  # leisten: drei Chromleisten (Stand 2026-12-01)
			_teil(w, box(Vector3(gb, gh, 0.04), dunkel), Vector3(0, grill_y, z - 0.004))
			for i in 3:
				_teil(w, box(Vector3(gb * 0.95, 0.014, 0.05), chrom), Vector3(0, grill_y - gh * 0.3 + i * gh * 0.3, z - 0.01))
	var art := str(form.get("licht", "rechteck"))
	var lg := float(form.get("licht_groesse", 1.0))
	var lampe := material(Color(0.88, 0.90, 0.92), 0.05, 0.1, Color(0.30, 0.30, 0.28))
	var licht_y := lerpf(vu, vo, 0.62)
	var lz := z + 0.005
	if art != "rechteck":
		# ueber dem Stossfaenger; bei tiefer Nase rueckt die Leuchte auf die Haube
		licht_y = maxf(licht_y, bf + 0.24 + stoss_r + 0.06)
		lz = z + 0.10 * clampf((licht_y - vo) / maxf(0.01, 0.10 * float(k["nase"])), 0.0, 1.0)
	var gehaeuse := material(Color(0.05, 0.05, 0.055), 0.4, 0.2)
	var led := material(Color(0.95, 0.96, 1.0), 0.05, 0.0, Color(0.70, 0.72, 0.75))
	for seite in [-1, 1]:
		var x: float = seite * (wv - 0.22)
		match art:
			"rund":
				_rund(w, Vector3(x, licht_y, lz), 0.085 * lg, chrom, lampe)
			"doppelrund":
				for d in [-1, 1]:
					_rund(w, Vector3(x + d * 0.075 * lg, licht_y, lz), 0.06 * lg, chrom, lampe)
			"tropfen":  # liegende, flache Kapsel
				var g := _teil(w, kapsel(0.07 * lg, 0.36 * lg, gehaeuse, 16), Vector3(x, licht_y, lz + 0.01), Vector3(0, 0, PI * 0.5))
				g.scale = Vector3(1.0, 1.0, 0.35)
				var l := _teil(w, kapsel(0.058 * lg, 0.32 * lg, lampe, 16), Vector3(x, licht_y, lz - 0.004), Vector3(0, 0, PI * 0.5))
				l.scale = Vector3(1.0, 1.0, 0.35)
			"schraeg":  # gepfeilt, aussen hoeher
				var neig := Vector3(0, 0, seite * deg_to_rad(9.0))
				_teil(w, box(Vector3(0.36 * lg, 0.11, 0.05), gehaeuse), Vector3(x, licht_y, lz), neig)
				_teil(w, box(Vector3(0.32 * lg, 0.075, 0.06), lampe), Vector3(x, licht_y, lz - 0.012), neig)
			"schmal", "band":  # flaches Gehaeuse mit Lichtleiste und kleinem Projektor
				_teil(w, box(Vector3(0.40 * lg, 0.07, 0.05), gehaeuse), Vector3(x - seite * 0.02, licht_y + 0.03, lz))
				_teil(w, box(Vector3(0.36 * lg, 0.022, 0.06), led), Vector3(x - seite * 0.02, licht_y + 0.045, lz - 0.01))
				_rund(w, Vector3(x + seite * 0.06, licht_y + 0.015, lz - 0.006), 0.028, gehaeuse, lampe)
			_:  # rechteck mit Chromrahmen (Stand 2026-12-01)
				var rahmen := _teil(w, box(Vector3(0.34 * lg, 0.15 * lg, 0.05), chrom), Vector3(x, licht_y, lz))
				_teil(w, box(Vector3(0.30 * lg, 0.115 * lg, 0.06), lampe), rahmen.position + Vector3(0, 0, -0.012))
	if art == "band":  # Lichtband zwischen den Scheinwerfern
		var bw := 2.0 * (wv - 0.22 - 0.22 * lg)
		if bw > 0.1:
			_teil(w, box(Vector3(bw, 0.018, 0.05), led), Vector3(0, licht_y + 0.075, lz - 0.004))


## Rueckleuchten nach Bauplan; ohne Bauplan eckig mit dunklem Gehaeuse (Stand 2026-12-01).
static func _heck(w: Node3D, form: Dictionary, k: Dictionary, B: float, L: float) -> void:
	var glas_rot := material(Color(0.62, 0.05, 0.05), 0.12, 0.0, Color(0.22, 0.01, 0.01))
	var gehaeuse := material(Color(0.05, 0.05, 0.055), 0.4, 0.2)
	var ho: float = k["hinten_oben"]
	var heck_y := lerpf(float(k["hinten_unten"]), ho, 0.66)
	var wh: float = k["breite_hinten"]
	var z := L * 0.5
	match str(form.get("rueck", "eckig")):
		"hoch":  # schmal und hoch an den Ecken
			var y := minf(heck_y + 0.06, ho - 0.13)
			for seite in [-1, 1]:
				_teil(w, box(Vector3(0.13, 0.30, 0.05), gehaeuse), Vector3(seite * (wh - 0.09), y, z - 0.005))
				_teil(w, box(Vector3(0.10, 0.26, 0.06), glas_rot), Vector3(seite * (wh - 0.09), y, z + 0.003))
		"band":  # Leuchten an den Ecken, verbunden durch ein rotes Band
			for seite in [-1, 1]:
				_teil(w, box(Vector3(B * 0.17, 0.11, 0.05), gehaeuse), Vector3(seite * (wh - B * 0.11), heck_y, z - 0.005))
				_teil(w, box(Vector3(B * 0.14, 0.08, 0.06), glas_rot), Vector3(seite * (wh - B * 0.11), heck_y, z + 0.003))
			_teil(w, box(Vector3(maxf(0.1, 2.0 * (wh - B * 0.195)), 0.04, 0.06), glas_rot), Vector3(0, heck_y + 0.01, z + 0.003))
		"rund":  # je Seite zwei runde Leuchten
			for seite in [-1, 1]:
				for d in 2:
					_rund(w, Vector3(seite * (wh - 0.12 - d * 0.15), heck_y, z + 0.005), 0.055, gehaeuse, glas_rot, 1.0)
		"klein":  # kleine Leuchten der Billig- und Altwagen
			for seite in [-1, 1]:
				_teil(w, box(Vector3(0.16, 0.11, 0.05), gehaeuse), Vector3(seite * (wh - 0.16), heck_y, z - 0.005))
				_teil(w, box(Vector3(0.13, 0.08, 0.06), glas_rot), Vector3(seite * (wh - 0.16), heck_y, z + 0.003))
		_:  # eckig (Stand 2026-12-01)
			for seite in [-1, 1]:
				var hinten := _teil(w, box(Vector3(B * 0.22, 0.15, 0.05), gehaeuse), Vector3(seite * (wh - B * 0.13), heck_y, z - 0.005))
				_teil(w, box(Vector3(B * 0.19, 0.11, 0.06), glas_rot), hinten.position + Vector3(0, 0, 0.008))


## Spoiler und Anbauten nach Bauplan (dachreling, beplankung, ersatzrad, zierleiste, nebel, endrohre).
static func _anbauten(w: Node3D, typ: Dictionary, form: Dictionary, bauform: String, k: Dictionary, lack: Material, dunkel: Material, chrom: Material) -> void:
	var extras: Array = form.get("extras", [])
	var spoiler := str(form.get("spoiler", "keiner"))
	if extras.is_empty() and spoiler == "keiner":
		return
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var hu := float(typ["hoehe_unterbau"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var rs := float(typ["radstand"])
	var rd := float(typ["raddurchmesser"])
	var kf: Dictionary = k["kabine"]
	var c_kopf: float = k["c_kopf"]
	var r_lauf: float = k["radlauf"]
	if spoiler != "keiner" and k["heck"] != "pritsche":
		if k["stufe"]:
			if spoiler == "fluegel":
				_teil(w, box(Vector3(B * 0.78, 0.025, 0.24), lack), Vector3(0, hu + 0.24, L * 0.5 - 0.17))
				for seite in [-1, 1]:
					_teil(w, box(Vector3(0.035, 0.18, 0.07), dunkel), Vector3(seite * B * 0.26, hu + 0.135, L * 0.5 - 0.17))
			else:  # Abrisskante auf dem Kofferraumdeckel
				_teil(w, box(Vector3(B * 0.66, 0.03, 0.07), lack), Vector3(0, hu + 0.065, L * 0.5 - 0.10))
		else:  # Dachspoiler an der Hinterkante des Dachs
			var tiefe := 0.26 if spoiler == "fluegel" else 0.20
			var oben := _kabine_punkt(kf, c_kopf, 0.5).y
			_teil(w, box(Vector3(B * (0.66 if spoiler == "fluegel" else 0.58), 0.03, tiefe), lack), Vector3(0, oben + 0.012, c_kopf + tiefe * 0.4))
	if "dachreling" in extras and bauform in ["kombi", "suv", "gelaende", "hochdach"]:
		var za := float(k["a_kopf"]) + 0.12
		var zc := c_kopf - 0.06
		if zc - za > 0.4:
			var zm := (za + zc) * 0.5
			var p := _kabine_punkt(kf, zm, 0.30)
			for seite in [-1, 1]:
				_teil(w, box(Vector3(0.03, 0.03, zc - za), dunkel), Vector3(seite * absf(p.x), p.y + 0.07, zm))
				for zz in [za + 0.05, zc - 0.05]:
					_teil(w, box(Vector3(0.04, 0.07, 0.06), dunkel), Vector3(seite * absf(p.x), p.y + 0.035, zz))
	if "beplankung" in extras:
		for seite in [-1, 1]:
			var x: float = seite * (B * 0.5 + 0.004)
			for a in [[-rs * 0.5 + r_lauf + 0.02, rs * 0.5 - r_lauf - 0.02], [-L * 0.5 + 0.35, -rs * 0.5 - r_lauf - 0.02],
					[rs * 0.5 + r_lauf + 0.02, L * 0.5 - 0.30]]:
				if a[1] - a[0] > 0.08:
					_teil(w, box(Vector3(0.03, 0.17, a[1] - a[0]), dunkel), Vector3(x, bf + 0.15, (a[0] + a[1]) * 0.5))
			for achse in [-1.0, 1.0]:  # Radlaufverbreiterung als Bogen
				for i in 9:
					var wnk := PI * float(i) / 8.0
					var lage := Vector3(x, rd * 0.5 + sin(wnk) * (r_lauf + 0.02), achse * rs * 0.5 - cos(wnk) * (r_lauf + 0.02))
					_teil(w, box(Vector3(0.045, 0.06, r_lauf * PI / 8.0 + 0.02), dunkel), lage, Vector3(wnk - PI * 0.5, 0, 0))
	if "ersatzrad" in extras and not k["stufe"] and k["heck"] != "pritsche":
		var ry := maxf(lerpf(float(k["hinten_unten"]), float(k["hinten_oben"]), 0.5) + rd * 0.18, bf + 0.35 + rd * 0.44 + 0.02)
		_teil(w, zylinder(rd * 0.44, 0.20, material(REIFEN, 0.9, 0.0)), Vector3(0, ry, L * 0.5 + 0.10), Vector3(PI * 0.5, 0, 0))
		_teil(w, zylinder(rd * 0.40, 0.205, lack), Vector3(0, ry, L * 0.5 + 0.10), Vector3(PI * 0.5, 0, 0))
	if "zierleiste" in extras:
		var y := minf(maxf(rd * 0.5 + r_lauf + 0.04, hu - 0.22), hu - 0.06)
		for seite in [-1, 1]:
			_teil(w, box(Vector3(0.012, 0.022, L * 0.70), chrom), Vector3(seite * (B * 0.5 + 0.006), y, 0))
	if "nebel" in extras:
		var lampe := material(Color(0.88, 0.90, 0.92), 0.05, 0.1, Color(0.30, 0.30, 0.28))
		for seite in [-1, 1]:
			_rund(w, Vector3(seite * B * 0.32, bf + 0.17, -L * 0.5 - 0.03), 0.04, dunkel, lampe)
	if "endrohre" in extras:
		for seite in [-1, 1]:
			_teil(w, zylinder(0.035, 0.14, chrom, 12), Vector3(seite * B * 0.24, bf + 0.08, L * 0.5 + 0.02), Vector3(PI * 0.5, 0, 0))


## Weiche Kurve durch Stuetzpunkte [z, wert] (je Abschnitt S-foermig, ohne Ueberschwinger).
static func _kurve(punkte: Array, z: float) -> float:
	if z <= float(punkte[0][0]):
		return float(punkte[0][1])
	for i in punkte.size() - 1:
		var a: Array = punkte[i]
		var b: Array = punkte[i + 1]
		if z <= float(b[0]):
			var u := (z - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0]))
			return lerpf(float(a[1]), float(b[1]), u * u * (3.0 - 2.0 * u))
	return float(punkte[-1][1])


## Halbe Breite: volle Breite in der Mitte, Front und Heck rund eingezogen.
static func _halbe_breite(B: float, L: float, z: float) -> float:
	var vorn := clampf((z + L * 0.5) / 0.45, 0.0, 1.0)
	var hinten := clampf((L * 0.5 - z) / 0.35, 0.0, 1.0)
	return B * 0.5 * (0.84 + 0.16 * sin(vorn * PI * 0.5)) * (0.88 + 0.12 * sin(hinten * PI * 0.5))


## Querschnitt des Unterbaus: fast senkrechte Flanke, Schulterkante kurz unter der Oberkante, leicht gewoelbte Haube.
static func _unterbau_ring(z: float, u: float, o: float, w: float) -> Array:
	var h := o - u
	var y_bauch := u + h * 0.45
	var y_schulter := maxf(y_bauch + 0.01, o - 0.10)
	var links: Array = [Vector2(-w * 0.90, u), Vector2(-w * 0.975, u + minf(0.035, h * 0.2)), Vector2(-w, y_bauch),
		Vector2(-w * 0.997, y_schulter), Vector2(-w * 0.985, o - 0.045), Vector2(-w * 0.95, o - 0.012),
		Vector2(-w * 0.72, o + 0.015), Vector2(-w * 0.36, o + 0.024)]
	var ring: Array = []
	for p: Vector2 in links:
		ring.append(Vector3(p.x, p.y, z))
	ring.append(Vector3(0, o + 0.027, z))
	for i in range(links.size() - 1, -1, -1):
		ring.append(Vector3(-links[i].x, links[i].y, z))
	return ring


## Ringe zu einem geschlossenen Koerper verbinden (Mantel und Deckel), weiche Normalen, indiziert (fuers Backen).
static func _loft_ringe(ringe: Array, mat: Material, name_: String) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in range(ringe.size() - 1):
		var a: Array = ringe[i]
		var b: Array = ringe[i + 1]
		for k in a.size():
			var k2 := (k + 1) % a.size()
			st.add_vertex(a[k]); st.add_vertex(a[k2]); st.add_vertex(b[k2])
			st.add_vertex(a[k]); st.add_vertex(b[k2]); st.add_vertex(b[k])
	for ende in [0, ringe.size() - 1]:
		var ring: Array = ringe[ende]
		var mitte := Vector3.ZERO
		for p in ring:
			mitte += p
		mitte /= ring.size()
		for k in ring.size():
			var k2 := (k + 1) % ring.size()
			if ende == 0:
				st.add_vertex(mitte); st.add_vertex(ring[k2]); st.add_vertex(ring[k])
			else:
				st.add_vertex(mitte); st.add_vertex(ring[k]); st.add_vertex(ring[k2])
	st.generate_normals()
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.name = name_
	return mi


## Punkt auf dem Fensterhaus: z entlang der Laenge, s rund um den Querschnitt (0 linke Guertellinie,
## 0,22 linke Dachkante, 0,78 rechte Dachkante, 1 rechte Guertellinie).
static func _kabine_punkt(f: Dictionary, z: float, s: float) -> Vector3:
	var hu: float = f["hu"]
	var H: float = f["H"]
	var kh := H - hu
	var yt := H
	if z < f["a_kopf"]:
		var u := clampf((z - float(f["a_fuss"])) / maxf(0.01, float(f["a_kopf"]) - float(f["a_fuss"])), 0.0, 1.0)
		yt = hu + kh * (1.0 - pow(1.0 - u, 1.3))
	elif z <= f["c_kopf"]:
		var m := (z - float(f["a_kopf"])) / maxf(0.01, float(f["c_kopf"]) - float(f["a_kopf"])) * 2.0 - 1.0
		yt = H - 0.025 * m * m
	else:
		var u := clampf((z - float(f["c_kopf"])) / maxf(0.01, float(f["ende"]) - float(f["c_kopf"])), 0.0, 1.0)
		yt = H - (kh - float(f["h_ende"])) * pow(u, 1.15) - 0.025
	yt = maxf(yt, hu + 0.004)
	var yb := hu - 0.01
	var wb := _halbe_breite(float(f["B"]), float(f["L"]), z) * 0.93
	var wt := wb * float(f["dach"])
	var e := minf(0.05, (yt - yb) * 0.4)
	if s < 0.22 or s > 0.78:
		var u := (s if s < 0.22 else 1.0 - s) / 0.22
		var x := lerpf(-wb, -wt, u)
		return Vector3(x if s < 0.5 else -x, lerpf(yb, yt - e, u), z)
	var v := (s - 0.22) / 0.56
	var bogen := pow(sin(PI * v), 0.4)
	return Vector3(lerpf(-wt, wt, v), yt - e + e * bogen + 0.02 * sin(PI * v) * minf(1.0, (yt - yb) * 4.0), z)


## Gitter auf dem Fensterhaus zwischen z0..z1 und s0..s1; mit Abstand nach aussen fuer Scheiben.
static func _kabine_mesh(f: Dictionary, abstand: float, z0: float, z1: float, s0: float, s1: float, nz: int, ns: int, deckel: bool) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var gitter: Array = []
	var mitte_y := float(f["hu"]) - 0.4
	for i in nz + 1:
		var z := lerpf(z0, z1, float(i) / nz)
		var reihe: Array = []
		for j in ns + 1:
			var p := _kabine_punkt(f, z, lerpf(s0, s1, float(j) / ns))
			if abstand > 0.0:
				p += (p - Vector3(0, mitte_y, p.z)).normalized() * abstand
			reihe.append(p)
		gitter.append(reihe)
	for i in nz:
		for j in ns:
			var a: Vector3 = gitter[i][j]
			var b: Vector3 = gitter[i][j + 1]
			var c: Vector3 = gitter[i + 1][j + 1]
			var d: Vector3 = gitter[i + 1][j]
			st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
			st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)
	if deckel and float(f["h_ende"]) > 0.02:
		var ring: Array = gitter[nz]
		var mitte := Vector3.ZERO
		for p in ring:
			mitte += p
		mitte /= ring.size()
		for j in ns:
			st.add_vertex(mitte); st.add_vertex(ring[j]); st.add_vertex(ring[j + 1])
	st.generate_normals()
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	return mi


const LACK_SHADER := preload("res://shader/autolack.gdshader")


## Lack als Shader (AP69): unbunte Farben (Silber, Grau, Schwarz) bekommen mehr Flakes wie Metalliclack.
static func lackmaterial(lack: Color, glanz: float, schmutz: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LACK_SHADER
	m.set_shader_parameter("farbe", lack)
	m.set_shader_parameter("rauheit", clampf(0.46 - glanz * 0.24, 0.16, 0.9))
	m.set_shader_parameter("metall", 0.10 + glanz * 0.12)
	m.set_shader_parameter("klarlack", clampf(glanz, 0.0, 1.0))
	m.set_shader_parameter("klarlack_rauheit", clampf(0.30 - glanz * 0.27, 0.03, 0.5))
	m.set_shader_parameter("flakes", 0.55 if lack.s < 0.2 else 0.25)
	m.set_shader_parameter("schmutz", schmutz)
	return m


static func material(farbe: Color, rauheit: float, metall: float, leuchten: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = rauheit
	m.metallic = metall
	if leuchten != Color.BLACK:
		m.emission_enabled = true
		m.emission = leuchten
	return m


static func box(groesse: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = groesse
	mi.mesh = m
	mi.material_override = mat
	return mi


static func zylinder(radius: float, hoehe: float, mat: Material, segmente: int = 0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = hoehe
	m.radial_segments = 24
	m.rings = 0  # AP126: glatte Mantelflaeche braucht keine Ringe (Standard waeren 4)
	if segmente > 0:  # AP113: kleine Teile mit wenigen Dreiecken
		m.radial_segments = segmente
	mi.mesh = m
	mi.material_override = mat
	return mi


static func kapsel(radius: float, laenge: float, mat: Material, segmente: int = 0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = laenge
	m.radial_segments = 24  # AP126: Standard waeren 64 x 8, unsichtbare Unterteilung
	m.rings = 3
	if segmente > 0:  # AP113: kleine Teile mit wenigen Dreiecken (Standard sind 64 x 8)
		m.radial_segments = segmente
		m.rings = 2
	mi.mesh = m
	mi.material_override = mat
	return mi


# ------------------------------------------------------------------ Backen (ap_fahrzeug_backen, M2)
static var _geteilte_materialien := {}


## Gleiche Materialien (Farbe, Rauheit, Metall, Leuchten, Klarlack) werden ueber alle Autos geteilt.
static func geteiltes_material(m: Material) -> Material:
	if not m is StandardMaterial3D:
		return m
	var s := m as StandardMaterial3D
	var schluessel := "%s|%.3f|%.3f|%s|%s|%.2f|%d" % [s.albedo_color.to_html(), s.roughness, s.metallic,
		s.emission_enabled, s.emission.to_html(), s.clearcoat if s.clearcoat_enabled else -1.0, s.transparency]
	if not _geteilte_materialien.has(schluessel):
		_geteilte_materialien[schluessel] = s
	return _geteilte_materialien[schluessel]


static func _relativ(knoten: Node3D, wurzel: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = knoten
	while n != null and n != wurzel:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


static func _sammle(knoten: Node, wurzel: Node3D, ziel: Array) -> void:
	for k in knoten.get_children():
		if k.name.begins_with("Rad_"):
			continue
		if k is MeshInstance3D and (k as MeshInstance3D).mesh != null:
			ziel.append(k)
		_sammle(k, wurzel, ziel)


## Fasst alle Meshes unter wurzel zu einem MeshInstance3D "Gebacken" zusammen: je Material eine Flaeche.
static func _backe_knoten(wurzel: Node3D) -> MeshInstance3D:
	var teile: Array = []
	_sammle(wurzel, wurzel, teile)
	var werkzeuge := {}
	var reihenfolge: Array = []
	for mi in teile:
		var m: MeshInstance3D = mi
		var t := _relativ(m, wurzel)
		for s in m.mesh.get_surface_count():
			var mat: Material = m.material_override
			if mat == null:
				mat = m.get_surface_override_material(s)
			if mat == null:
				mat = m.mesh.surface_get_material(s)
			mat = geteiltes_material(mat)
			var eimer := _sammelmaterial(mat)
			if eimer != null:
				# Matte und metallische Kleinteile in eine Flaeche, Farbe als Vertexfarbe (AP67: 34 -> ~14 Flaechen)
				if not werkzeuge.has(eimer):
					var st_neu := SurfaceTool.new()
					st_neu.begin(Mesh.PRIMITIVE_TRIANGLES)
					werkzeuge[eimer] = st_neu
					reihenfolge.append(eimer)
				_anhaengen(werkzeuge[eimer], m.mesh, s, t, (mat as StandardMaterial3D).albedo_color)
				continue
			if not werkzeuge.has(mat):
				werkzeuge[mat] = SurfaceTool.new()
				reihenfolge.append(mat)
			(werkzeuge[mat] as SurfaceTool).append_from(m.mesh, s, t)
	var netz := ArrayMesh.new()
	for mat in reihenfolge:
		netz = (werkzeuge[mat] as SurfaceTool).commit(netz)
		netz.surface_set_material(netz.get_surface_count() - 1, mat)
	for mi in teile:
		mi.get_parent().remove_child(mi)
		mi.free()
	var aus := MeshInstance3D.new()
	aus.name = "Gebacken"
	aus.mesh = netz
	wurzel.add_child(aus)
	return aus


static var _eimer := {}


## Sammelmaterial fuer matte (Reifen, Kunststoff) und blanke Metallteile (Felgen, Chrom); null = eigenes Material
## behalten (Lack, Glas, Leuchten, Gehaeuse).
static func _sammelmaterial(mat: Material) -> Material:
	if not mat is StandardMaterial3D:
		return null
	var s := mat as StandardMaterial3D
	if s.emission_enabled or s.clearcoat_enabled or s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return null
	var art := ""
	if s.metallic < 0.5 and s.roughness >= 0.5:
		art = "matt"
	elif s.metallic >= 0.6 and s.roughness <= 0.4:
		art = "metall"
	if art == "":
		return null
	if not _eimer.has(art):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.8 if art == "matt" else 0.25
		m.metallic = 0.05 if art == "matt" else 0.8
		_eimer[art] = m
	return _eimer[art]


## Flaeche eines Meshes mit Lage und einheitlicher Vertexfarbe anhaengen (Dreiecke, Normalen mitgedreht).
static func _anhaengen(st: SurfaceTool, netz: Mesh, flaeche: int, lage: Transform3D, farbe: Color) -> void:
	var a := netz.surface_get_arrays(flaeche)
	var ecken: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var indizes: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var folge: Array = Array(indizes) if indizes.size() > 0 else range(ecken.size())
	for i in folge:
		st.set_color(farbe)
		if normalen.size() > i:
			st.set_normal((lage.basis * normalen[i]).normalized())
		st.add_vertex(lage * ecken[i])


## Fernmodell (AP84): das ganze Auto (auch die Raeder) in EIN Mesh mit Vertexfarben, ein Material, ein Zeichenaufruf.
## Ab `ab` Metern ersetzt es die Einzelteile; die Detailteile enden dort. Lack-Shader liefert seine Farbe ueber "farbe".
static var _fern_material: StandardMaterial3D


static func mit_fernmodell(modell: Node3D, ab: float, bis: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var teile: Array = []
	_alle_meshes(modell, teile)
	for mi in teile:
		var m: MeshInstance3D = mi
		var t := _relativ(m, modell)
		for s in m.mesh.get_surface_count():
			var mat: Material = m.material_override if m.material_override != null else m.mesh.surface_get_material(s)
			var farbe := Color(0.5, 0.5, 0.5)
			if mat is StandardMaterial3D:
				farbe = (mat as StandardMaterial3D).albedo_color
				if (mat as StandardMaterial3D).vertex_color_use_as_albedo:
					farbe = Color(0.4, 0.4, 0.42)  # Sammelflaeche: mittleres Grau statt Einzelfarben
			elif mat is ShaderMaterial and (mat as ShaderMaterial).get_shader_parameter("farbe") != null:
				farbe = (mat as ShaderMaterial).get_shader_parameter("farbe")
				# AP114: Schmutz bleibt auch von weitem sichtbar (Kap. 05 Abschnitt 6.3 Regel 1)
				var sm: Variant = (mat as ShaderMaterial).get_shader_parameter("schmutz")
				if sm != null:
					farbe = farbe.lerp(Color(0.34, 0.33, 0.30), clampf(float(sm) * 0.5, 0.0, 0.45))
			_anhaengen(st, m.mesh, s, t, farbe)
		m.visibility_range_end = ab
		m.visibility_range_end_margin = 4.0
	if _fern_material == null:
		_fern_material = StandardMaterial3D.new()
		_fern_material.vertex_color_use_as_albedo = true
		_fern_material.vertex_color_is_srgb = true
		_fern_material.roughness = 0.35
		_fern_material.metallic = 0.15
	var fern := MeshInstance3D.new()
	fern.name = "Fern"  # text-ok: Knotenname
	fern.mesh = st.commit()
	fern.material_override = _fern_material
	fern.visibility_range_begin = ab
	fern.visibility_range_begin_margin = 4.0
	fern.visibility_range_end = bis
	modell.add_child(fern)


static func _alle_meshes(knoten: Node, ziel: Array) -> void:
	for k in knoten.get_children():
		if k is MeshInstance3D and (k as MeshInstance3D).mesh != null and k.name != "Fern":  # text-ok: Knotenname
			ziel.append(k)
		_alle_meshes(k, ziel)


## Backt ein Modell aus baue(): Aufbau in ein Mesh, jedes Rad in ein eigenes (Raeder drehen sich weiter).
static func backe(modell: Node3D) -> Node3D:
	for k in modell.get_children():
		if k.name.begins_with("Rad_"):
			_backe_knoten(k)
	_backe_knoten(modell)
	return modell


## Backt einen einzelnen Teilbaum (etwa ein Rad aus rad()).
static func backe_teil(knoten: Node3D) -> Node3D:
	_backe_knoten(knoten)
	return knoten


## Zahl der Flaechen (= Draw-Calls) eines Modells, fuer den Messmodus.
static func flaechen(knoten: Node) -> int:
	var n := 0
	if knoten is MeshInstance3D and (knoten as MeshInstance3D).mesh != null:
		n += (knoten as MeshInstance3D).mesh.get_surface_count()
	for k in knoten.get_children():
		n += flaechen(k)
	return n
