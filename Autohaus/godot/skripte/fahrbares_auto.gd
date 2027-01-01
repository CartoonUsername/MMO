class_name FahrbaresAuto
extends VehicleBody3D
## Ein fahrbares Auto (Inhaberentscheidung F2/F3 vom 2026-11-29: Region Grauthal befahrbar).
## Masse und Geometrie kommen aus dem Fahrzeugtyp (fahrzeuge_graubox.json, Typ-ID = Kanon-Segment), der Zustand
## aus dem Kern (Zustandsstufe 1 bis 5 je Bauteil). Maengel sind spuerbar, nicht nur ablesbar (F3: "Probefahrt als
## Pruefwerkzeug"); die Staerke der Wirkungen ist Vorschlag (Claude):
##   bremsen   Stufe 3/4/5 -> 70/45/25 Prozent Bremskraft
##   motor     Stufe 3/4/5 -> 80/60/40 Prozent Zugkraft
##   getriebe  ab Stufe 3 schaltet die Automatik zaeh: Stufe 3/4/5 -> 0,7/1,1/1,6 s ohne Kraft je Gangwechsel
## Antrieb (AP24): Motor mit Drehmomentkurve, fuenf Gaenge und Rueckwaertsgang, Antriebsart je Segment
## (skripte/antrieb.gd), Motorbremse, Traktionshilfe und ABS ueber das Rutschen der Raeder.
##   fahrwerk  ab Stufe 3 zieht das Auto zur Seite und federt weicher
##   reifen    Stufe 3/4/5 -> 80/65/50 Prozent Haftung
## Das Fahren aendert keinen Spielstand: die Welt ist ein Ort zum Ansehen und Probefahren.
## VehicleBody3D faehrt mit positiver Motorkraft nach +Z; das Modell (Front -Z) wird dafuer gedreht.

signal hinweis(schluessel: String)

const BREMS_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.7, 4: 0.45, 5: 0.25}
const MOTOR_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.8, 4: 0.6, 5: 0.4}
const HAFT_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.8, 4: 0.65, 5: 0.5}
const SCHALTZEIT := {1: 0.25, 2: 0.25, 3: 0.7, 4: 1.1, 5: 1.6}

var typ: Dictionary
var zustand: Dictionary = {}
var optik: Dictionary = {}  # AP114: Zustand fuers Bild (FahrzeugZustand); leer = wie vorher
var titel := ""
var fid := ""
var gas := 0.0
var bremse := 0.0
var lenkung := 0.0
var handbremse := false
var _lenk_ist := 0.0
var _ruck_zeit := 0.0
var _gemeldet := {}
var max_kraft := 0.0
var max_bremse := 0.0
var zug := 0.0
var antrieb: Antrieb
var _raeder_zug: Array = []
var _raeder_lenk: Array = []
var _raeder: Array = []
var netz: Mesh  ## AP147: Karosserie des Meshy-Modells (Front -Z, Boden y = 0); null beim gebauten Modell
var schild_lage := Transform3D()  ## Lage des Preisschilds im Meshy-Modell
const BREMSANTEIL_VORN := 1.2   ## je Rad vorn; hinten 0,8 (Summe wie vorher, Bremsbalance 60/40)
const BREMSANTEIL_HINTEN := 0.8


static func erzeuge(p_typ: Dictionary, lack: Color, p_zustand: Dictionary, p_titel: String, p_fid: String = "",
		p_optik: Dictionary = {}) -> FahrbaresAuto:
	var a := FahrbaresAuto.new()
	a.typ = p_typ
	a.zustand = p_zustand
	a.optik = p_optik
	a.titel = p_titel
	a.fid = p_fid
	a._baue(lack)
	return a


func stufe(bauteil: String) -> int:
	return clampi(int(zustand.get(bauteil, 2)), 1, 5)


func _baue(lack: Color) -> void:
	var L := float(typ["laenge"])
	var B := float(typ["breite"])
	var H := float(typ["hoehe"])
	var bf := float(typ.get("bodenfreiheit", 0.14))
	var rad_d := float(typ["raddurchmesser"])
	mass = float(typ.get("leergewicht_kg", 1300))
	# Keine Pauschal-Daempfung der Physik (Vorgabe 0,1 je Sekunde wirkte wie 3.000 N Bremse bei 85 km/h);
	# Luft- und Rollwiderstand rechnet _physics_process selbst (AP24)
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	# Schwerpunkt tief, sonst kippt der Wagen in Kurven (Fahrtest 2026-11-29)
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, bf + 0.25, 0)
	antrieb = Antrieb.fuer(Antrieb.segment_von(typ), float(typ["raddurchmesser"]))
	antrieb.schaltzeit = float(SCHALTZEIT[stufe("getriebe")])
	# Spitzen-Zugkraft im ersten Gang (fuer Anzeige und Test); die echte Kraft rechnet der Antrieb je Schritt
	max_kraft = antrieb.nm * antrieb.uebersetzung(1) * Antrieb.WIRKUNGSGRAD / antrieb.radius * float(MOTOR_FAKTOR[stufe("motor")])
	max_bremse = mass * 0.042 * float(BREMS_FAKTOR[stufe("bremsen")])  # aus 100 km/h rund 40 m (AP24)
	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = Vector3(B * 0.96, H - bf - 0.05, L * 0.97)
	form.shape = quader
	form.position = Vector3(0, bf + 0.05 + (H - bf - 0.05) * 0.5, 0)
	add_child(form)
	var basis := {"schmutz": 0.15, "glanz": 0.6} if optik.is_empty() else FahrzeugZustand.baudaten(optik)
	# AP147: Meshy-Modell mit eigenen Raedern aus demselben Netz; ohne Modell bleibt das gebaute
	var meshy := MeshyAuto.fahr_knoten(MeshyAuto.id_fuer(Antrieb.segment_von(typ), MeshyAuto.wahl(fid), str(typ.get("marke", ""))), typ, lack, basis,
		float(optik.get("reifen_abnutzung", 0.0)))
	var modell: Node3D
	if meshy.is_empty():
		modell = FahrzeugModell.baue(typ, lack, basis, "", false)
		if not OS.get_cmdline_user_args().has("--ohne-backen"):
			FahrzeugModell.backe(modell)
			FahrzeugModell.mit_fernmodell(modell, 40.0, 600.0)  # AP84
	else:
		modell = meshy["modell"]
		netz = meshy["netz"]
		schild_lage = meshy["schild"]
	if not optik.is_empty():
		FahrzeugZustand.anwenden(modell, optik)  # AP114: Kratzer, Rost, Ausbleichen, Dellen
	modell.rotation_degrees = Vector3(0, 180, 0)
	add_child(modell)
	var weich := stufe("fahrwerk") >= 3
	var haftung := 2.6 * float(HAFT_FAKTOR[stufe("reifen")])
	for seite in [-1, 1]:
		for achse in [-1, 1]:
			var w := VehicleWheel3D.new()
			w.position = Vector3(seite * float(typ["spurweite"]) * 0.5, rad_d * 0.5 + 0.12, achse * float(typ["radstand"]) * 0.5)
			w.wheel_radius = rad_d * 0.5
			w.wheel_rest_length = 0.16
			w.suspension_travel = 0.18
			w.suspension_stiffness = 32.0 if weich else 55.0
			w.suspension_max_force = mass * 12.0
			w.damping_compression = 1.6 if weich else 2.6
			w.damping_relaxation = 2.0 if weich else 3.2
			w.wheel_friction_slip = haftung
			w.wheel_roll_influence = 0.05
			w.use_as_steering = achse > 0
			# Antriebsart aus dem Segment: Front (+Z), Heck oder beide Achsen
			w.use_as_traction = antrieb.antrieb == "allrad" or (antrieb.antrieb == "front") == (achse > 0)
			if w.use_as_traction:
				_raeder_zug.append(w)
			if w.use_as_steering:
				_raeder_lenk.append(w)
			_raeder.append(w)
			if meshy.is_empty():
				var r := FahrzeugModell.rad(typ, float(optik.get("reifen_abnutzung", 0.0)))
				if not OS.get_cmdline_user_args().has("--ohne-backen"):
					FahrzeugModell.backe_teil(r)
				r.position.x = seite * FahrzeugModell.rad_versatz(typ)  # nur Optik, die Radphysik bleibt auf der Spur
				w.add_child(r)
			else:
				var reifen: MeshInstance3D = meshy["raeder"][Vector2i(seite, achse)]
				reifen.position.x -= w.position.x  # nur entlang der Achse versetzt, die Radphysik bleibt auf der Spur
				w.add_child(reifen)
			add_child(w)


func tempo_kmh() -> float:
	return linear_velocity.length() * 3.6


func _physics_process(delta: float) -> void:
	var vor := global_transform.basis.z
	var v_vor := linear_velocity.dot(vor)
	# Gas und Rueckwaerts: S bremst erst, rollt der Wagen fast nicht mehr, faehrt er rueckwaerts
	var kraft := 0.0
	var brems := 0.0
	# S bremst, solange der Wagen rollt; steht er fast, legt die Automatik den Rueckwaertsgang ein
	var rueckwaerts := bremse > 0.0 and v_vor < 0.5 and gas <= 0.0  # gleiche Schwelle wie Antrieb.schritt
	var pedal := bremse if rueckwaerts else gas
	var geschaltet := antrieb.schritt(delta, v_vor, pedal, rueckwaerts)
	kraft = antrieb.radkraft(pedal) * float(MOTOR_FAKTOR[stufe("motor")])
	if bremse > 0.0 and not rueckwaerts:
		brems = bremse * max_bremse
	elif pedal <= 0.0 and absf(v_vor) > 2.0:
		brems = max_bremse * 0.05  # Motorbremse
	if geschaltet and stufe("getriebe") >= 3 and gas > 0.3:
		_melde("welt.spuerbar_getriebe.hinweis")
	# Traktionshilfe: drehen die Antriebsraeder durch, nimmt der Motor Kraft zurueck; ABS loest die Bremse
	if absf(kraft) > 0.0 and _rutscht(_raeder_zug, 0.55):
		kraft *= 0.55

	if stufe("motor") >= 3 and gas > 0.9 and tempo_kmh() > 30.0:
		_melde("welt.spuerbar_motor.hinweis")
	if stufe("bremsen") >= 3 and bremse > 0.5 and v_vor > 8.0:
		_melde("welt.spuerbar_bremsen.hinweis")
	if stufe("reifen") >= 3 and absf(lenkung) > 0.5 and tempo_kmh() > 35.0:
		_melde("welt.spuerbar_reifen.hinweis")
	# VehicleBody3D verteilt engine_force auf die Antriebsraeder (Kraft je Rad = engine_force)
	engine_force = kraft / maxf(1.0, float(_raeder_zug.size()))
	# Luftwiderstand (cw*A*rho/2 ~ 0,45) und Rollwiderstand (1,5 Prozent des Gewichts)
	var v := linear_velocity.length()
	if v > 0.3:
		apply_central_force(-linear_velocity.normalized() * (0.45 * v * v + 0.015 * mass * 9.81))
	# Bremse je Rad: Balance 60/40, ABS je Rad (blockiert ein Rad, laesst es nach); Handbremse nur hinten
	for w in _raeder:
		var rad := w as VehicleWheel3D
		var vorn := rad.position.z > 0.0
		var b := brems * (BREMSANTEIL_VORN if vorn else BREMSANTEIL_HINTEN)
		if b > 0.0 and rad.is_in_contact() and rad.get_skidinfo() < 0.45:
			b *= 0.55
		if handbremse and not vorn:
			b += max_bremse * 3.0
		rad.brake = b
	# Lenkung: bei Tempo weniger Einschlag; Fahrwerk zieht ab Stufe 3 zur Seite
	var max_lenk := lerpf(0.55, 0.12, clampf(absf(v_vor) / 30.0, 0.0, 1.0))
	var ziel := lenkung * max_lenk
	if stufe("fahrwerk") >= 3 and absf(v_vor) > 5.0:
		ziel += 0.012 * float(stufe("fahrwerk") - 2)
		if absf(v_vor) > 12.0:
			_melde("welt.spuerbar_fahrwerk.hinweis")
	_lenk_ist = move_toward(_lenk_ist, ziel, delta * 2.2)
	steering = _lenk_ist


func _rutscht(raeder: Array, grenze: float) -> bool:
	for w in raeder:
		if (w as VehicleWheel3D).is_in_contact() and (w as VehicleWheel3D).get_skidinfo() < grenze:
			return true
	return false


func gang_text() -> String:
	return "R" if antrieb.gang < 0 else str(antrieb.gang)  # text-ok: Gangbezeichnung


func _melde(schluessel: String) -> void:
	if _gemeldet.has(schluessel):
		return
	_gemeldet[schluessel] = true
	hinweis.emit(schluessel)


## Zurueck auf die Raeder, falls der Wagen liegt oder steckt.
func aufrichten() -> void:
	var richtung := global_transform.basis.z
	richtung.y = 0
	if richtung.length() < 0.1:
		richtung = Vector3(0, 0, 1)
	setze(Transform3D(Basis.looking_at(-richtung.normalized(), Vector3.UP), global_position + Vector3(0, 1.0, 0)))


## Versetzt den Wagen sofort (auch im laufenden Physikschritt) und haelt ihn an.
func setze(t: Transform3D) -> void:
	global_transform = t
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, t)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
