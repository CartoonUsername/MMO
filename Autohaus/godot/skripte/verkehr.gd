class_name Verkehr
extends Node3D
## Verkehr in der Region Grauthal (Inhaberwunsch vom 2026-11-30): zeigt die Autos von VerkehrSim als Modelle mit
## Kollision. Die Koerper sind kinematisch (AnimatableBody3D): sie weichen dem Spielerauto nicht aus, bremsen aber
## davor, und wer hineinfaehrt, prallt ab. Der Verkehr bleibt im Umkreis (umkreis_m) um das aktive Auto; was
## dahinter zurueckfaellt, taucht vorn wieder auf. Weit entfernte Autos werden nicht gezeichnet (sichtweite_m).
## Nur Darstellung; der Verkehr aendert keinen Spielstand.
## AP16 (Vorschlag Claude): Ampeln an breiten Kreuzungen, Brems-, Blink- und Warnlichter, Fussgaenger auf den
## Gehwegen der Ortsstrassen und eine Reaktion, wenn das Spielerauto einen Wagen anfaehrt (Signal `angefahren`).
## AP109 (Vorschlag Claude 2026-12-03): Tagesablauf - wie viele Fussgaenger unterwegs sind, folgt der Uhr
## (weltkarte.json tagesablauf.fussgaenger, je Stunde); ein Teil fuehrt einen Hund an der Leine.

signal angefahren

const REMPLER_ABSTAND_M := 3.2   ## Mittelpunktabstand, ab dem ein Wagen als beruehrt gilt
const REMPLER_TEMPO := 2.8       ## Relativtempo (m/s, rund 10 km/h), ab dem ein Wagen anhaelt
const BLINK_TAKT := 0.8          ## Sekunden je Blinkzyklus
const FUSS_TEMPO := 1.3
const FUSS_HALT_M := 1.8  ## AP106: so nah vor dem Spieler bleiben Fussgaenger stehen

var sim: VerkehrSim
var koerper: Array = []
var _raeder: Array = []        ## je Auto: Liste der Rad-Knoten (drehen sich mit)
var _radius: Array = []
var umkreis := INF             ## Verkehr bleibt in diesem Umkreis um das aktive Spielerauto
var _takt := 0.0
var _zeit := 0.0
var _lichter: Array = []       ## je Auto: {brems: [MeshInstance3D], links: [...], rechts: [...]}
var _ampel_lampen: Array = []  ## [{knoten, kante, rot, gelb, gruen: MeshInstance3D}]
var _ampel_form: ArrayMesh = null
var _fuss_mm: MultiMeshInstance3D
var _hund_mm: MultiMeshInstance3D      ## AP109: Hunde an der Leine, Index = Reihenfolge der Halter
var _hunde_bis := PackedInt32Array()   ## Zahl der Hunde unter den ersten n Fussgaengern
var _tagesgang: Array = []             ## Anteil der Fussgaenger je Stunde (0 bis 23 Uhr)
var aktive_fussgaenger := 0
var fuss_angehalten := false           ## Bildlauf: Fussgaenger bleiben stehen, wo sie sind (Hundeaufnahme)
var _nacht_vorher := false
var _lichter_neu := true
static var _kegel_mat: ShaderMaterial
const SCHEINWERFER_SHADER := preload("res://shader/scheinwerfer.gdshader")


static func _kegel_material() -> ShaderMaterial:
	if _kegel_mat == null:
		_kegel_mat = ShaderMaterial.new()
		_kegel_mat.shader = SCHEINWERFER_SHADER
	return _kegel_mat
const FIGUR_SHADER := preload("res://shader/figur.gdshader")
const GEHWEG_Y := 0.12
var nah: NahFiguren = NahFiguren.new(self)  ## AP160: gehende Figuren in der Naehe
var _nah_takt := 0.0
var fussgaenger: Array = []    ## {index (im MultiMesh), kante, s, seite, richtung, weg, farbton, stil, groesse}
var _fuss_kanten: Array = []   ## Kanten-IDs, an denen Gehwege liegen (Ortsstrassen)
var _rng := RandomNumberGenerator.new()
static var _mat: Dictionary = {}


static func erzeuge(karte: Dictionary, typen: Dictionary, farben: Array, frei_um: Vector2) -> Verkehr:
	var v := Verkehr.new()
	v.name = "Verkehr"
	var cfg: Dictionary = karte.get("verkehr", {})
	v.sim = VerkehrSim.new(Strassennetz.aus_karte(karte), int(cfg.get("startwert", 20261130)))
	v.umkreis = float(cfg.get("umkreis_m", 450))
	kreisel_ohne_ampel(v.sim, cfg.get("kreisel", []))
	v.sim.verteile(int(cfg.get("anzahl", 30)), frei_um, 40.0, v.umkreis)
	v._baue(typen, farben, float(cfg.get("sichtweite_m", 450)))
	v._baue_ampeln()
	var ablauf: Dictionary = karte.get("tagesablauf", {})
	v._tagesgang = ablauf.get("fussgaenger", [])
	v._baue_fussgaenger(int(cfg.get("fussgaenger", 40)), frei_um, float(ablauf.get("hunde_anteil", 0.0)))
	return v


## AP86 (Kap. 05b Nr. 15): an einem Minikreisel (weltkarte verkehr.kreisel) steht keine Ampel.
static func kreisel_ohne_ampel(sim_: VerkehrSim, kreisel: Array) -> void:
	for k in kreisel:
		var kp := Vector2(float(k[0]), float(k[1]))
		for i in sim_.netz.knoten.size():
			if (sim_.netz.knoten[i] as Vector2).distance_to(kp) < 1.0:
				sim_.ampeln.erase(i)


static func _material(name: String) -> StandardMaterial3D:
	if _mat.is_empty():
		var farben := {"rot_an": [Color(1.0, 0.08, 0.05), 3.0], "rot_aus": [Color(0.35, 0.04, 0.03), 0.0],
			"gelb_an": [Color(1.0, 0.62, 0.05), 3.0], "gelb_aus": [Color(0.4, 0.26, 0.05), 0.0],
			"gruen_an": [Color(0.15, 1.0, 0.35), 3.0], "gruen_aus": [Color(0.04, 0.22, 0.08), 0.0],
			"weiss_an": [Color(1.0, 0.95, 0.85), 3.5], "weiss_aus": [Color(0.70, 0.70, 0.68), 0.0],
			"mast": [Color(0.22, 0.23, 0.25), 0.0]}
		for k in farben:
			var m := StandardMaterial3D.new()
			m.albedo_color = farben[k][0]
			if float(farben[k][1]) > 0.0:
				m.emission_enabled = true
				m.emission = farben[k][0]
				m.emission_energy_multiplier = farben[k][1]
			_mat[k] = m
	return _mat[name]


static func _kasten(groesse: Vector3, pos: Vector3, mat: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	m.mesh = b
	m.position = pos
	m.material_override = _material(mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 50.0  # AP84: Leuchten nur aus der Naehe (je Auto sechs Meshes)
	return m


## Gleichverteilter Wert 0..1 aus einem Schluessel (fest je Schluessel, unabhaengig vom Zufall der Simulation).
static func _anteil(schluessel: Array) -> float:
	return float(absi(hash(schluessel)) % 100000) / 100000.0


func _baue(typen: Dictionary, farben: Array, sicht: float) -> void:
	# AP113: Verkehr aus den Bauplaenen der Katalogmodelle (64 verschiedene Autos); ohne Formdaten die Grundtypen
	var auswahl: Array = FahrzeugFormen.aus_daten().duplicate()  # Kopie: der Rueckfall unten darf den Cache nicht fuellen
	if auswahl.is_empty():
		var typ_ids: Array = typen.keys()
		typ_ids.sort()
		for t in typ_ids:
			auswahl.append(typen[t])
	var rng := RandomNumberGenerator.new()
	rng.seed = sim.rng.seed + 1
	var zd := FahrzeugZustand.daten()
	for i in sim.autos.size():
		var typ: Dictionary = auswahl[rng.randi() % auswahl.size()]
		var lack: Color = Daten.farbe(str(farben[rng.randi() % farben.size()])) if not farben.is_empty() else Color(0.55, 0.57, 0.6)
		var zustand := {"lack": rng.randi_range(1, 3), "karosserie": rng.randi_range(1, 3)}
		var k := AnimatableBody3D.new()
		k.name = "Verkehr_%d" % i
		k.sync_to_physics = false
		var form := CollisionShape3D.new()
		var quader := BoxShape3D.new()
		var bf := float(typ.get("bodenfreiheit", 0.14))
		quader.size = Vector3(float(typ["breite"]) * 0.96, float(typ["hoehe"]) - bf, float(typ["laenge"]) * 0.97)
		form.shape = quader
		form.position = Vector3(0, bf + quader.size.y * 0.5, 0)
		k.add_child(form)
		# AP114: Zustand fuers Bild aus Gewichten in zustand_optik.json (nur Optik, eigener Zufall je Auto)
		var optik := {}
		if not zd.is_empty():
			optik = FahrzeugZustand.zufaellig(zd, "verkehr", _anteil([sim.rng.seed, i, "stufe"]), _anteil([sim.rng.seed, i, "alter"]), i * 37 + 11)
			zustand = FahrzeugZustand.baudaten(optik)
		var meshy_id := MeshyAuto.id_fuer(str(typ.get("basis", "")), _anteil([sim.rng.seed, i, "meshy"]), str(typ.get("marke", "")))  # AP129e
		var modell: Node3D = MeshyAuto.knoten(meshy_id, typ, lack, sicht, MeshyAuto.NAH_M) if meshy_id != "" else null
		if modell != null:
			modell.rotation_degrees = Vector3(0, 180, 0)  # wie das gebaute Modell: Front -Z, Fahrtrichtung +Z
		else:
			modell = FahrzeugModell.baue(typ, lack, zustand, "", true)
			if not OS.get_cmdline_user_args().has("--ohne-backen"):
				FahrzeugModell.backe(modell)
			if not optik.is_empty():
				FahrzeugZustand.anwenden(modell, optik)
			modell.rotation_degrees = Vector3(0, 180, 0)  # Modellfront -Z, Fahrtrichtung +Z (wie FahrbaresAuto)
			_sichtweite(modell, sicht)
			FahrzeugModell.mit_fernmodell(modell, 40.0, sicht)  # AP84: ab 40 m ein Zeichenaufruf je Auto
		k.add_child(modell)
		add_child(k)
		koerper.append(k)
		_raeder.append(modell.get_children().filter(func(n): return n.name.begins_with("Rad_")))
		# Leuchten am Heck (Bremse, Blinker) und vorn (Blinker); Fahrtrichtung +Z
		var hl := float(typ["laenge"]) * 0.5 + 0.02
		var hb := float(typ["breite"]) * 0.5 - 0.15
		var hy := minf(float(typ["hoehe"]) * 0.55, float(typ["hoehe_unterbau"]) - 0.12)  # AP113: nicht auf der Scheibe hoher Wagen
		var l := {"brems": [], "links": [], "rechts": [], "vorn": [], "kegel": null}
		for seite in [-1.0, 1.0]:  # AP101: Scheinwerfer vorn (+Z), abends hell
			var sw := _kasten(Vector3(0.26, 0.12, 0.05), Vector3(seite * (hb - 0.1), hy - 0.05, hl), "weiss_aus")
			k.add_child(sw)
			l["vorn"].append(sw)
		var kegel := MeshInstance3D.new()  # Lichtkegel auf der Fahrbahn, nur abends sichtbar
		var flaeche := PlaneMesh.new()
		flaeche.size = Vector2(5.0, 13.0)
		kegel.mesh = flaeche
		kegel.position = Vector3(0, 0.07, hl + 6.5)
		kegel.rotation.y = PI  # UV.y = 0 am Auto
		kegel.material_override = _kegel_material()
		kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kegel.visibility_range_end = 140.0
		kegel.visible = false
		k.add_child(kegel)
		l["kegel"] = kegel
		for seite in [-1.0, 1.0]:
			var br := _kasten(Vector3(0.28, 0.1, 0.05), Vector3(seite * (hb - 0.12), hy, -hl), "rot_aus")
			k.add_child(br)
			l["brems"].append(br)
			for z in [-hl, hl]:
				var bl := _kasten(Vector3(0.1, 0.08, 0.05), Vector3(seite * hb, hy - 0.12, z), "gelb_aus")
				k.add_child(bl)
				# +X ist bei Blick in +Z die linke Seite
				l["links" if seite > 0.0 else "rechts"].append(bl)
		_lichter.append(l)
		_radius.append(float(typ["raddurchmesser"]) * 0.5)
		_setze(i)


static func _sichtweite(n: Node, weite: float) -> void:
	if n is GeometryInstance3D:
		# Kleinteile (Spiegel, Leuchten, Speichen) nur aus der Naehe: ein Auto hat rund 66 Teile
		var klein := n is MeshInstance3D and (n as MeshInstance3D).get_aabb().get_longest_axis_size() < 0.7
		(n as GeometryInstance3D).visibility_range_end = 90.0 if klein else weite
		(n as GeometryInstance3D).visibility_range_end_margin = 10.0 if klein else 30.0
	for c in n.get_children():
		_sichtweite(c, weite)


func _setze(i: int) -> void:
	var a: Dictionary = sim.autos[i]
	var p: Vector2 = a["pos"]
	var r: Vector2 = a["richtung"]
	(koerper[i] as Node3D).global_transform = Transform3D(Basis.looking_at(-Vector3(r.x, 0, r.y), Vector3.UP), Vector3(p.x, 0.05, p.y))


func _baue_ampeln() -> void:
	var netz := sim.netz
	for e in netz.kanten.size():
		var kante: Dictionary = netz.kanten[e]
		if not sim.ampeln.has(kante["nach"]) or float(kante["laenge"]) < VerkehrSim.HALTELINIE_M + 2.0:
			continue
		var p := netz.spurpunkt(e, float(kante["laenge"]) - VerkehrSim.HALTELINIE_M + 1.0)
		p += (kante["rechts"] as Vector2) * (float(kante["versatz"]) + 1.6)
		var mast := Node3D.new()
		mast.name = "Ampel_%d" % e
		mast.position = Vector3(p.x, 0, p.y)
		var r: Vector2 = kante["richtung"]
		mast.rotation.y = atan2(r.x, r.y)
		# AP86: richtiger Ampelkopf (Mast, Blende, Schuten) als ein Mesh, weit sichtbar; drei runde Lampen nach -Z
		if _ampel_form == null:
			_ampel_form = WeltRequisiten.ampel()
		var koerper_mi := MeshInstance3D.new()
		koerper_mi.mesh = _ampel_form
		koerper_mi.material_override = WeltRequisiten.material(0.6)
		koerper_mi.visibility_range_end = 320.0
		mast.add_child(koerper_mi)
		var lampen := {}
		for l in [["rot", 3.42], ["gelb", 3.10], ["gruen", 2.78]]:
			var lampe := MeshInstance3D.new()
			var scheibe := CylinderMesh.new()
			scheibe.top_radius = 0.105
			scheibe.bottom_radius = 0.105
			scheibe.height = 0.04
			scheibe.radial_segments = 12
			lampe.mesh = scheibe
			lampe.rotation.x = PI * 0.5
			lampe.position = Vector3(0, float(l[1]), -0.24)
			lampe.material_override = _material(str(l[0]) + "_aus")
			lampe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lampe.visibility_range_end = 220.0
			mast.add_child(lampe)
			lampen[l[0]] = lampe
		add_child(mast)
		_ampel_lampen.append({"knoten": kante["nach"], "kante": e, "rot": lampen["rot"], "gelb": lampen["gelb"], "gruen": lampen["gruen"]})


## Anteil der Fussgaenger zur Uhrzeit (Minuten seit Mitternacht), linear zwischen den vollen Stunden; ohne Angabe 1.
static func tagesanteil(tagesgang: Array, minuten: float) -> float:
	if tagesgang.size() != 24:
		return 1.0
	var h := fposmod(minuten / 60.0, 24.0)
	var i := int(floor(h))
	return lerpf(float(tagesgang[i]), float(tagesgang[(i + 1) % 24]), h - i)


## Wie viele Fussgaenger zur Uhrzeit unterwegs sind (mindestens einer, sobald es Gehwege gibt).
func fussgaenger_zur_uhr(minuten: float) -> int:
	if fussgaenger.is_empty():
		return 0
	return clampi(ceili(fussgaenger.size() * tagesanteil(_tagesgang, minuten)), 1, fussgaenger.size())


## Lage eines Hundes, der naeher als radius Meter an p ist (Gehweg, fuer die Bemerkung des Halters); sonst INF.
func hund_nah(p: Vector3, radius: float) -> Vector3:
	if _hund_mm == null:
		return Vector3(INF, 0, 0)
	for i in aktive_fussgaenger:
		var f: Dictionary = fussgaenger[i]
		if int(f["hund"]) < 0:
			continue
		var o: Vector3 = f.get("hund_lage", Vector3(INF, 0, 0))
		if o.x != INF and Vector2(o.x, o.z).distance_to(Vector2(p.x, p.z)) < radius:
			return o
	return Vector3(INF, 0, 0)


## Ist Fussgaenger i gerade unterwegs (Tagesablauf)?
func fussgaenger_unterwegs(i: int) -> bool:
	return i < aktive_fussgaenger


func _baue_fussgaenger(anzahl: int, zentrum: Vector2, hunde_anteil: float = 0.0) -> void:
	var netz := sim.netz
	_rng.seed = sim.rng.seed + 2
	for e in netz.kanten.size():
		# Gehwege an Ortsstrassen (bis 50 km/h), nicht an Landstrassen
		if float(netz.kanten[e]["tempo"]) <= 14.0 and float(netz.kanten[e]["laenge"]) > 20.0:
			_fuss_kanten.append(e)
	if _fuss_kanten.is_empty():
		return
	# AP90: alle Fussgaenger in einem MultiMesh mit Gelenkfigur, Gehbewegung und Kleidung im Shader (figur.gdshader);
	# vorher je Person zwei eigene Meshes (bis 80 Zeichenaufrufe). Die Lage setzt _fuss_schritt je Bild.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = WeltRequisiten.figur()
	mm.instance_count = anzahl
	_fuss_mm = MultiMeshInstance3D.new()
	_fuss_mm.name = "Fussgaenger"
	_fuss_mm.multimesh = mm
	var sm := ShaderMaterial.new()
	sm.shader = FIGUR_SHADER
	_fuss_mm.material_override = sm
	add_child(_fuss_mm)
	var hunde := 0
	_hunde_bis.append(0)
	for n in anzahl:
		var f := {"index": n, "kante": 0, "s": 0.0, "seite": 1.0, "richtung": 1.0, "weg": _rng.randf() * 10.0,
			"farbton": _rng.randf(), "stil": _rng.randf(), "groesse": _rng.randf_range(0.9, 1.08)}
		# AP109: Hundehalter gleichmaessig verteilt (goldener Schnitt), ohne weitere Zufallszahlen zu ziehen
		f["hund"] = hunde if fposmod(n * 0.6180339887 + 0.31, 1.0) < hunde_anteil else -1
		if int(f["hund"]) >= 0:
			hunde += 1
		_hunde_bis.append(hunde)
		_fuss_neu(f, zentrum, 250.0)
		fussgaenger.append(f)
	if hunde > 0:
		var hm := MultiMesh.new()
		hm.transform_format = MultiMesh.TRANSFORM_3D
		hm.use_custom_data = true
		hm.mesh = WeltRequisiten.hund()
		hm.instance_count = hunde
		_hund_mm = MultiMeshInstance3D.new()
		_hund_mm.name = "Hunde"
		_hund_mm.multimesh = hm
		_hund_mm.material_override = sm
		add_child(_hund_mm)
	_fuss_schritt(0.0, zentrum)


## Fussgaenger auf einen Gehweg im Umkreis setzen (ohne Spielerauto: irgendwo).
func _fuss_neu(f: Dictionary, zentrum: Vector2, umkreis_m: float) -> void:
	var netz := sim.netz
	for versuch in 30:
		var e: int = _fuss_kanten[_rng.randi() % _fuss_kanten.size()]
		var s := _rng.randf_range(5.0, float(netz.kanten[e]["laenge"]) - 5.0)
		if zentrum.x != INF and netz.spurpunkt(e, s).distance_to(zentrum) > umkreis_m:
			continue
		f["kante"] = e
		f["s"] = s
		f["seite"] = 1.0 if _rng.randf() < 0.5 else -1.0
		f["richtung"] = 1.0 if _rng.randf() < 0.5 else -1.0
		return


func _fuss_schritt(dt: float, zentrum: Vector2) -> void:
	var netz := sim.netz
	if fuss_angehalten:
		dt = 0.0
	var aktiv := fussgaenger_zur_uhr(Licht.uhr_minuten)
	if aktiv != aktive_fussgaenger:
		if _fuss_mm.multimesh.visible_instance_count >= 0:  # nicht beim Aufbau (da stehen alle schon)
			for i in range(aktive_fussgaenger, aktiv):  # wer neu losgeht, beginnt irgendwo im Umkreis
				_fuss_neu(fussgaenger[i], zentrum, 200.0)
		aktive_fussgaenger = aktiv
		_fuss_mm.multimesh.visible_instance_count = aktiv
		if _hund_mm != null:
			_hund_mm.multimesh.visible_instance_count = _hunde_bis[aktiv]
	for i in aktiv:
		var f: Dictionary = fussgaenger[i]
		var k: Dictionary = netz.kanten[f["kante"]]
		f["s"] = float(f["s"]) + float(f["richtung"]) * FUSS_TEMPO * dt
		if float(f["s"]) < 2.0 or float(f["s"]) > float(k["laenge"]) - 2.0:
			f["richtung"] = -float(f["richtung"])
		var r: Vector2 = k["richtung"]
		# Gehweg: neben der Fahrbahn (Mittellinie + Fahrbahnhaelfte + 1,5 m)
		var p := (netz.knoten[k["von"]] as Vector2) + r * float(f["s"]) \
			+ (k["rechts"] as Vector2) * float(f["seite"]) * (float(k["versatz"]) * 2.0 + 1.5)
		if zentrum.x != INF and p.distance_to(zentrum) > 260.0:
			_fuss_neu(f, zentrum, 200.0)
			continue
		# AP106: steht der Spieler direkt vor jemandem, bleibt der stehen und schaut ihn an, statt hindurchzulaufen
		var steht := zentrum.x != INF and p.distance_to(zentrum) < FUSS_HALT_M
		var blick := r * float(f["richtung"])
		if steht:
			f["s"] = float(f["s"]) - float(f["richtung"]) * FUSS_TEMPO * dt
			blick = (zentrum - p).normalized()
		else:
			f["weg"] = float(f["weg"]) + FUSS_TEMPO * dt
		var lage := Transform3D(Basis(Vector3.UP, atan2(-blick.x, -blick.y)).scaled(Vector3.ONE * float(f["groesse"])), Vector3(p.x, GEHWEG_Y, p.y))
		var mm := _fuss_mm.multimesh
		f["lage"] = lage.origin  # zum Nachlesen (der Dummy-Renderer liefert MultiMesh-Lagen nicht zurueck)
		if nah.hat(i):  # AP160: die Figur geht, die Boxfigur steht so lange unter der Welt
			nah.stelle(i, lage.origin, atan2(-blick.x, -blick.y), float(f["groesse"]), Statist.KLIPP_STEHEN if steht else Statist.KLIPP_GEHEN)
			mm.set_instance_transform(int(f["index"]), Transform3D(lage.basis, lage.origin - Vector3(0, 100.0, 0)))
		else:
			mm.set_instance_transform(int(f["index"]), lage)
		mm.set_instance_custom_data(int(f["index"]), Color(float(f["weg"]), float(f["farbton"]), float(f["stil"]), 0.0 if steht else 1.0))
		if int(f["hund"]) >= 0:
			# der Hund laeuft rechts vor dem Halter und dreht sich mit ihm (auch zum Spieler, wenn der stehen bleibt)
			var hm := _hund_mm.multimesh
			var hl := lage * Transform3D(Basis(), WeltRequisiten.HUND_VERSATZ)
			f["hund_lage"] = hl.origin
			hm.set_instance_transform(int(f["hund"]), hl)
			hm.set_instance_custom_data(int(f["hund"]), Color(float(f["weg"]) * 2.2, 0.0, fposmod(float(f["stil"]) * 7.7, 1.0), 0.0 if steht else 1.0))


## AP160: welche Fussgaenger gerade Figur sind (viermal je Sekunde; gesetzt werden sie in _fuss_schritt).
func _nah_waehlen(dt: float) -> void:
	_nah_takt -= dt
	if nah.zahl <= 0 or _nah_takt > 0.0 or not is_inside_tree():
		return
	_nah_takt = 0.25
	var kamera := get_viewport().get_camera_3d()
	if kamera == null:
		return
	var p := Vector2(kamera.global_position.x, kamera.global_position.z)
	var vorn := -kamera.global_transform.basis.z
	var blick := Vector2(vorn.x, vorn.z).normalized()
	var kandidaten: Array = []
	for i in aktive_fussgaenger:
		var wert := nah.wert(i, fussgaenger[i].get("lage", Vector3(INF, 0, 0)), p, blick)
		if wert < INF:
			kandidaten.append([wert, i, NahFiguren.art_fuer(i)])
	nah.waehle(kandidaten)


func _lichter_setzen() -> void:
	var blink_an := fmod(_zeit, BLINK_TAKT) < BLINK_TAKT * 0.5
	for i in sim.autos.size():
		var a: Dictionary = sim.autos[i]
		var l: Dictionary = _lichter[i]
		var warn := sim.warnblinker(i)
		var brems := bool(a.get("bremst", false))
		var b := int(a.get("blinker", 0))
		for m in l["brems"]:
			(m as MeshInstance3D).material_override = _material("rot_an" if brems else "rot_aus")
		for m in l["links"]:
			(m as MeshInstance3D).material_override = _material("gelb_an" if blink_an and (warn or b == -1) else "gelb_aus")
		for m in l["rechts"]:
			(m as MeshInstance3D).material_override = _material("gelb_an" if blink_an and (warn or b == 1) else "gelb_aus")
	var nacht := Licht.abend_wert > 0.35  # AP101: Scheinwerfer und Lichtkegel ab der Daemmerung
	if nacht != _nacht_vorher or _lichter_neu:
		_nacht_vorher = nacht
		_lichter_neu = false
		for l in _lichter:
			for m in l["vorn"]:
				(m as MeshInstance3D).material_override = _material("weiss_an" if nacht else "weiss_aus")
			(l["kegel"] as MeshInstance3D).visible = nacht
	for lampe in _ampel_lampen:
		var zeigt := sim.ampel_anzeige(lampe["knoten"], lampe["kante"])  # 0 gruen, 1 gelb, 2 rot, 3 rot-gelb
		(lampe["rot"] as MeshInstance3D).material_override = _material("rot_an" if zeigt >= 2 else "rot_aus")
		(lampe["gelb"] as MeshInstance3D).material_override = _material("gelb_an" if zeigt == 1 or zeigt == 3 else "gelb_aus")
		(lampe["gruen"] as MeshInstance3D).material_override = _material("gruen_an" if zeigt == 0 else "gruen_aus")


## Hat das aktive Spielerauto einen Wagen angefahren? Der bleibt dann mit Warnblinker stehen.
func _rempler_pruefen(zentrum: Node3D) -> void:
	if not zentrum is RigidBody3D:
		return
	var v_spieler := (zentrum as RigidBody3D).linear_velocity
	var p := Vector2(zentrum.global_position.x, zentrum.global_position.z)
	for i in sim.autos.size():
		var a: Dictionary = sim.autos[i]
		if (a["pos"] as Vector2).distance_to(p) > REMPLER_ABSTAND_M:
			continue
		var v_auto := (a["richtung"] as Vector2) * float(a["v"])
		if (Vector2(v_spieler.x, v_spieler.z) - v_auto).length() > REMPLER_TEMPO and sim.rempler(i):
			angefahren.emit()


## Ein Physikschritt; hindernisse sind die Spielerautos (Node3D), zentrum das aktive.
func schritt(dt: float, hindernisse: Array, zentrum: Node3D = null) -> void:
	_zeit += dt
	if zentrum:
		_rempler_pruefen(zentrum)
	var mitte := Vector2(zentrum.global_position.x, zentrum.global_position.z) if zentrum else Vector2(INF, INF)
	_nah_waehlen(dt)
	_fuss_schritt(dt, mitte)
	_takt -= dt
	if zentrum and umkreis < INF and _takt <= 0.0:
		_takt = 0.5
		sim.halte_im_umkreis(Vector2(zentrum.global_position.x, zentrum.global_position.z), umkreis)
	var h: Array = []
	for n in hindernisse:
		var t: Transform3D = (n as Node3D).global_transform
		h.append([Vector2(t.origin.x, t.origin.z), Vector2(t.basis.z.x, t.basis.z.z).normalized()])
	sim.schritt(dt, h)
	for i in sim.autos.size():
		_setze(i)
		var dreh := float(sim.autos[i]["v"]) * dt / float(_radius[i])
		for rad in _raeder[i]:
			(rad as Node3D).rotate_object_local(Vector3.RIGHT, dreh)
	_lichter_setzen()


## Wie viele Autos des Verkehrs naeher als radius Meter an p sind (fuer Anzeige und Bildlauf).
func in_der_naehe(p: Vector3, radius: float) -> int:
	var n := 0
	for a in sim.autos:
		if (a["pos"] as Vector2).distance_to(Vector2(p.x, p.z)) < radius:
			n += 1
	return n
