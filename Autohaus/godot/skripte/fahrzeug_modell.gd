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
	# Lack wie in echt: farbige Grundschicht (kaum metallisch) unter Klarlack; vorher spiegelte er fast farblos.
	var mat_lack := lackmaterial(lack, glanz, schmutz)
	var mat_glas := material(GLAS.lerp(Color(0.36, 0.35, 0.31), schmutz * 0.4), 0.04 + schmutz * 0.3, 0.35)  # spiegelt den Himmel
	var mat_dunkel := material(DUNKEL, 0.8, 0.0)
	var mat_chrom := material(CHROM, 0.18, 0.9)

	# Karosserie aus zwei Teilen (2026-12-01, Inhaber: "Autos sehen nicht aus wie Autos"; Vorschlag Claude):
	# Unterbau mit ausgeschnittenen Radlaeufen und Schulterkante, darauf ein eigenes Fensterhaus mit Saeulen und
	# einzelnen Scheiben. Vorher war alles ein runder Schlauch mit aufgeklebtem Fensterband.
	var k := _karosserie(wurzel, typ, bauform, mat_lack, mat_glas, mat_dunkel)
	var w_vorn: float = k["breite_vorn"]
	var w_hinten: float = k["breite_hinten"]

	# Stossfaenger vorn und hinten: in Wagenfarbe (aeltere Kleinwagen dunkel), unten ein dunkler Streifen
	var mat_stoss: Material = mat_dunkel if k["einfach"] else mat_lack
	for s in [-1, 1]:
		var st := kapsel(0.11, 2.0 * (w_vorn if s < 0 else w_hinten) * 0.99, mat_stoss)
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
	# Front: Grill zwischen den Scheinwerfern, Scheinwerfer mit Chromrahmen
	var vorn_unten: float = k["vorn_unten"]
	var vorn_oben: float = k["vorn_oben"]
	var grill_y := lerpf(vorn_unten, vorn_oben, 0.55)
	var gh := clampf((vorn_oben - vorn_unten) * 0.42, 0.10, 0.26)
	var grill := box(Vector3(B * 0.40, gh, 0.04), mat_dunkel)
	grill.position = Vector3(0, grill_y, -L * 0.5 - 0.004)
	wurzel.add_child(grill)
	for i in 3:
		var leiste := box(Vector3(B * 0.38, 0.014, 0.05), mat_chrom)
		leiste.position = Vector3(0, grill_y - gh * 0.3 + i * gh * 0.3, -L * 0.5 - 0.01)
		wurzel.add_child(leiste)
	var licht_y := lerpf(vorn_unten, vorn_oben, 0.62)
	for seite in [-1, 1]:
		var rahmen := box(Vector3(0.34, 0.15, 0.05), mat_chrom)
		rahmen.position = Vector3(seite * (w_vorn - 0.22), licht_y, -L * 0.5 + 0.005)
		wurzel.add_child(rahmen)
		var licht := box(Vector3(0.30, 0.115, 0.06), material(Color(0.88, 0.90, 0.92), 0.05, 0.1, Color(0.30, 0.30, 0.28)))
		licht.position = rahmen.position + Vector3(0, 0, -0.012)
		wurzel.add_child(licht)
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
	# Rueckleuchten: zwei Leuchten mit dunklem Gehaeuse, dezent leuchtend
	var glas_rot := material(Color(0.62, 0.05, 0.05), 0.12, 0.0, Color(0.22, 0.01, 0.01))
	var gehaeuse := material(Color(0.05, 0.05, 0.055), 0.4, 0.2)
	var heck_y := lerpf(float(k["hinten_unten"]), float(k["hinten_oben"]), 0.66)
	for seite in [-1, 1]:
		var hinten := box(Vector3(B * 0.22, 0.15, 0.05), gehaeuse)
		hinten.position = Vector3(seite * (w_hinten - B * 0.13), heck_y, L * 0.5 - 0.005)
		wurzel.add_child(hinten)
		var leuchte := box(Vector3(B * 0.19, 0.11, 0.06), glas_rot)
		leuchte.position = hinten.position + Vector3(0, 0, 0.008)
		wurzel.add_child(leuchte)
	# Kennzeichen vorn und hinten auf dem Stossfaenger
	for s in [-1, 1]:
		var rand := box(Vector3(0.50, 0.13, 0.02), gehaeuse)
		rand.position = Vector3(0, bf + 0.26, s * (L * 0.5 + 0.035))
		wurzel.add_child(rand)
		var schild := box(Vector3(0.46, 0.10, 0.025), material(Color(0.80, 0.80, 0.76), 0.6, 0.0))
		schild.position = rand.position
		wurzel.add_child(schild)

	if mit_raedern:
		for seite in [-1, 1]:
			for achse in [-1, 1]:
				var r := rad(typ)
				r.position = Vector3(seite * (spur * 0.5 + rad_versatz(typ)), rad_d * 0.5, achse * radstand * 0.5)
				r.name = "Rad_%d_%d" % [seite, achse]
				wurzel.add_child(r)
	return wurzel


## Wie weit das sichtbare Rad ueber die Spur hinaus nach aussen sitzt, damit die Reifenflanke knapp aus der
## Karosserie schaut (das Loft hat keine Radausschnitte). Nur Optik; die Physik rechnet mit der Spurweite.
static func rad_versatz(typ: Dictionary) -> float:
	return maxf(0.0, float(typ["breite"]) * 0.5 - (float(typ["spurweite"]) * 0.5 + float(typ["radbreite"]) * 0.5) + 0.025)


## Ein Rad: Reifen, Speichenfelge mit fuenf Speichen, Nabe, Bremsscheibe. Achse entlang X.
static func rad(typ: Dictionary) -> Node3D:
	# Schichten von aussen nach innen, jede etwas breiter als die vorige, damit sie seitlich sichtbar bleibt.
	# Felgenstil nach Klasse (Vorschlag Claude 2026-12-01): kleine Einsteigerautos fahren Stahlfelgen mit
	# Radkappe, Mittelklasse fuenf Speichen, grosse und sportliche Wagen zehn schmale Speichen.
	var r := Node3D.new()
	var d := float(typ["raddurchmesser"])
	var b := float(typ["radbreite"])
	var stil := felgenstil(typ)
	var reifen := material(REIFEN, 0.9, 0.0)
	var flanke := zylinder(d * 0.5, b, reifen)
	flanke.rotation_degrees = Vector3(0, 0, 90)
	r.add_child(flanke)
	var lauf := zylinder(d * 0.47, b + 0.016, material(Color(0.075, 0.075, 0.08), 0.85, 0.0))  # Flanke leicht heller abgesetzt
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
	var rs := float(typ["radstand"])
	var rd := float(typ["raddurchmesser"])
	var hu := float(typ["hoehe_unterbau"])
	var kh := float(typ["hoehe"]) - hu
	var bauform := str(typ.get("bauform", "limousine"))
	var a_fuss := -rs * 0.5 + rd * 0.55
	if bauform == "kastenwagen":
		a_fuss = -float(typ["laenge"]) * 0.5 + 0.55
	var lauf := kh * float(FORMEN.get(bauform, FORMEN["limousine"])["scheibe"])
	var phi := atan2(lauf, kh)
	var u := 0.28
	var basis := Basis(Vector3.RIGHT, phi)
	var aussen := basis * Vector3(0, 0, -1)
	mi.transform = Transform3D(basis, Vector3(0.28, hu + kh * (1.0 - pow(1.0 - u, 1.3)), a_fuss + lauf * u) + aussen * 0.02)
	mi.visibility_range_end = 60.0
	return mi


## Laub oder Schnee auf Dach und Haube (AP82): Schnee als flache weisse Platten, Laub als verstreute kleine Blaetter.
## Lage im Modell (Front -Z); dichte 0..1.
static func standzeit_spur(typ: Dictionary, schnee: bool, dichte: float, saat: int) -> MeshInstance3D:
	var rs := float(typ["radstand"])
	var rd := float(typ["raddurchmesser"])
	var hu := float(typ["hoehe_unterbau"])
	var H := float(typ["hoehe"])
	var B := float(typ["breite"])
	var L := float(typ["laenge"])
	var bauform := str(typ.get("bauform", "limousine"))
	var f: Dictionary = FORMEN.get(bauform, FORMEN["limousine"])
	var a_fuss := -rs * 0.5 + rd * 0.55
	if bauform == "kastenwagen":
		a_fuss = -L * 0.5 + 0.55
	var a_kopf := a_fuss + (H - hu) * float(f["scheibe"])
	var dach_ende := a_kopf + maxf(0.6, rs * 0.45)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	if schnee:
		var weiss := Color(0.93, 0.94, 0.96)
		WeltRequisiten.kiste(st, Vector3(B * 0.62, 0.07 * dichte + 0.02, (dach_ende - a_kopf) * 0.9), Vector3(0, H + 0.02, (a_kopf + dach_ende) * 0.5), weiss)
		WeltRequisiten.kiste(st, Vector3(B * 0.7, 0.05 * dichte + 0.015, (a_fuss + L * 0.5) * 0.6), Vector3(0, hu + 0.03, (-L * 0.5 + a_fuss) * 0.5 + 0.1), weiss)
	else:
		var n := int(12 + 40 * dichte)
		for i in n:
			var auf_dach := rng.randf() < 0.6
			var z := rng.randf_range(a_kopf, dach_ende) if auf_dach else rng.randf_range(-L * 0.5 + 0.3, a_fuss)
			var y := H + 0.012 if auf_dach else hu + 0.02
			var x := rng.randf_range(-B * 0.3, B * 0.3)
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


## Einsteiger (kurz, Schraeg- oder Stufenheck bis 4,3 m): Stahl; Sport und grosse Wagen: viele Speichen; sonst fuenf.
static func felgenstil(typ: Dictionary) -> String:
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
}


## Baut Unterbau, Fensterhaus, Scheiben und Radhaeuser in die Wurzel und gibt Lagen fuer die Anbauteile zurueck.
static func _karosserie(wurzel: Node3D, typ: Dictionary, bauform: String, lack: Material, glas: Material, dunkel: Material) -> Dictionary:
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var H := float(typ["hoehe"])
	var hu := float(typ["hoehe_unterbau"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var rs := float(typ["radstand"])
	var rd := float(typ["raddurchmesser"])
	var f: Dictionary = FORMEN.get(bauform, FORMEN["limousine"])
	var kh := H - hu
	var stufe: bool = f["heck"] == "stufe"
	var r_lauf := rd * 0.5 + 0.055
	# Laengslagen der Kabine
	var a_fuss := -rs * 0.5 + rd * 0.55
	if bauform == "kastenwagen":
		a_fuss = -L * 0.5 + 0.55
	var a_kopf := a_fuss + kh * float(f["scheibe"])
	var ende := L * 0.5 + float(f["ende"])
	if stufe:
		ende = rs * 0.5 + rd * (0.25 if bauform == "limousine" else 0.1)
	var c_kopf := maxf(a_kopf + 0.35, ende - kh * float(f["lauf_hinten"]))
	var h_ende := kh * float(f["h_ende"])
	var vorn_drop := 0.06 if bauform == "kastenwagen" else 0.0
	# Seitenlinie des Unterbaus: Oberkante (Haube, Kofferraum) und Unterkante, je Laengsstelle
	var oben_pkt: Array = [[-L * 0.5, hu - 0.24 + vorn_drop], [-L * 0.5 + 0.10, hu - 0.14 + vorn_drop],
		[-L * 0.5 + 0.40, hu - 0.08 + vorn_drop * 0.5], [a_fuss, hu]]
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
	kabine.material_override = dunkel if bauform == "cabrio" else lack
	kabine.name = "Kabine"
	wurzel.add_child(kabine)
	var b_saeule := a_kopf + (c_kopf - a_kopf) * 0.42
	var scheiben: Array = [[a_fuss + 0.03, a_kopf - 0.02, 0.255, 0.745]]  # Windschutzscheibe
	if ende - c_kopf > 0.12:
		scheiben.append([c_kopf + 0.03, ende - 0.03, 0.255, 0.745])  # Heckscheibe
	var seiten: Array = []
	match bauform:
		"coupe", "cabrio":
			seiten.append([a_fuss + (a_kopf - a_fuss) * 0.3, c_kopf + (ende - c_kopf) * 0.2])
		"kastenwagen":
			seiten.append([a_fuss + (a_kopf - a_fuss) * 0.2, a_kopf + 0.55])
		"kombi", "suv":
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
	else:
		fugen += [b_saeule, rs * 0.5 - r_lauf - 0.03]
	var z_vorn := -L * 0.5 + 0.03
	var z_hinten := L * 0.5 - 0.03
	return {"breite_vorn": _halbe_breite(B, L, z_vorn), "breite_hinten": _halbe_breite(B, L, z_hinten),
		"vorn_unten": _kurve(unten_pkt, z_vorn), "vorn_oben": _kurve(oben_pkt, z_vorn),
		"hinten_unten": _kurve(unten_pkt, z_hinten), "hinten_oben": _kurve(oben_pkt, z_hinten),
		"a_fuss": a_fuss, "fugen": fugen, "kabine_breite": _halbe_breite(B, L, a_fuss + 0.16) * 0.93, "radlauf": r_lauf, "einfach": felgenstil(typ) == "stahl"}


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


static func zylinder(radius: float, hoehe: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = hoehe
	m.radial_segments = 24
	mi.mesh = m
	mi.material_override = mat
	return mi


static func kapsel(radius: float, laenge: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = laenge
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
