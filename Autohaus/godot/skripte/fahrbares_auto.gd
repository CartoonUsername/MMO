class_name FahrbaresAuto
extends VehicleBody3D
## Ein fahrbares Auto (Inhaberentscheidung F2/F3 vom 2026-11-29: Region Grauthal befahrbar).
## Masse und Geometrie kommen aus dem Fahrzeugtyp (fahrzeuge_graubox.json, Typ-ID = Kanon-Segment), der Zustand
## aus dem Kern (Zustandsstufe 1 bis 5 je Bauteil). Maengel sind spuerbar, nicht nur ablesbar (F3: "Probefahrt als
## Pruefwerkzeug"); die Staerke der Wirkungen ist Vorschlag (Claude):
##   bremsen   Stufe 3/4/5 -> 70/45/25 Prozent Bremskraft
##   motor     Stufe 3/4/5 -> 80/60/40 Prozent Zugkraft
##   getriebe  ab Stufe 3 setzt die Kraft beim Beschleunigen kurz aus (Ruckeln), haeufiger je Stufe
##   fahrwerk  ab Stufe 3 zieht das Auto zur Seite und federt weicher
##   reifen    Stufe 3/4/5 -> 80/65/50 Prozent Haftung
## Das Fahren aendert keinen Spielstand: die Welt ist ein Ort zum Ansehen und Probefahren.
## VehicleBody3D faehrt mit positiver Motorkraft nach +Z; das Modell (Front -Z) wird dafuer gedreht.

signal hinweis(schluessel: String)

const BREMS_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.7, 4: 0.45, 5: 0.25}
const MOTOR_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.8, 4: 0.6, 5: 0.4}
const HAFT_FAKTOR := {1: 1.0, 2: 1.0, 3: 0.8, 4: 0.65, 5: 0.5}

var typ: Dictionary
var zustand: Dictionary = {}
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


static func erzeuge(p_typ: Dictionary, lack: Color, p_zustand: Dictionary, p_titel: String, p_fid: String = "") -> FahrbaresAuto:
	var a := FahrbaresAuto.new()
	a.typ = p_typ
	a.zustand = p_zustand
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
	# Schwerpunkt tief, sonst kippt der Wagen in Kurven (Fahrtest 2026-11-29)
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, bf + 0.25, 0)
	max_kraft = mass * 3.2 * float(MOTOR_FAKTOR[stufe("motor")])
	max_bremse = mass * 0.018 * float(BREMS_FAKTOR[stufe("bremsen")])
	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = Vector3(B * 0.96, H - bf - 0.05, L * 0.97)
	form.shape = quader
	form.position = Vector3(0, bf + 0.05 + (H - bf - 0.05) * 0.5, 0)
	add_child(form)
	var modell := FahrzeugModell.baue(typ, lack, {"schmutz": 0.15, "glanz": 0.6}, "", false)
	if not OS.get_cmdline_user_args().has("--ohne-backen"):
		FahrzeugModell.backe(modell)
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
			w.use_as_traction = achse < 0  # Hinterradantrieb: ruhiger beim Anfahren
			var r := FahrzeugModell.rad(typ)
			if not OS.get_cmdline_user_args().has("--ohne-backen"):
				FahrzeugModell.backe_teil(r)
			w.add_child(r)
			add_child(w)


func tempo_kmh() -> float:
	return linear_velocity.length() * 3.6


func _physics_process(delta: float) -> void:
	var vor := global_transform.basis.z
	var v_vor := linear_velocity.dot(vor)
	# Gas und Rueckwaerts: S bremst erst, rollt der Wagen fast nicht mehr, faehrt er rueckwaerts
	var kraft := 0.0
	var brems := 0.0
	if gas > 0.0:
		kraft = gas * max_kraft
	if bremse > 0.0:
		if v_vor > 1.0:
			brems = bremse * max_bremse
		else:
			kraft = -bremse * max_kraft * 0.5
	# Getriebe: kurze Aussetzer beim Beschleunigen
	if stufe("getriebe") >= 3 and kraft > 0.0:
		_ruck_zeit += delta
		var takt := 3.5 - float(stufe("getriebe") - 3) * 1.0
		if fmod(_ruck_zeit, takt) < 0.22:
			kraft = 0.0
			_melde("welt.spuerbar_getriebe.hinweis")
	if stufe("motor") >= 3 and gas > 0.9 and tempo_kmh() > 30.0:
		_melde("welt.spuerbar_motor.hinweis")
	if stufe("bremsen") >= 3 and bremse > 0.5 and v_vor > 8.0:
		_melde("welt.spuerbar_bremsen.hinweis")
	if stufe("reifen") >= 3 and absf(lenkung) > 0.5 and tempo_kmh() > 35.0:
		_melde("welt.spuerbar_reifen.hinweis")
	# Hoechstgeschwindigkeit: die Zugkraft nimmt zum Maximum hin ab (schwacher Motor: niedriger)
	var vmax := 48.0 * sqrt(float(MOTOR_FAKTOR[stufe("motor")]))
	if kraft > 0.0:
		kraft *= clampf(1.0 - maxf(0.0, v_vor) / vmax, 0.0, 1.0)
	engine_force = kraft
	# Luftwiderstand (cw*A*rho/2 ~ 0,45) und Rollwiderstand (1,5 Prozent des Gewichts)
	var v := linear_velocity.length()
	if v > 0.3:
		apply_central_force(-linear_velocity.normalized() * (0.45 * v * v + 0.015 * mass * 9.81))
	brake = brems + (max_bremse * 1.5 if handbremse else 0.0)
	# Lenkung: bei Tempo weniger Einschlag; Fahrwerk zieht ab Stufe 3 zur Seite
	var max_lenk := lerpf(0.55, 0.12, clampf(absf(v_vor) / 30.0, 0.0, 1.0))
	var ziel := lenkung * max_lenk
	if stufe("fahrwerk") >= 3 and absf(v_vor) > 5.0:
		ziel += 0.012 * float(stufe("fahrwerk") - 2)
		if absf(v_vor) > 12.0:
			_melde("welt.spuerbar_fahrwerk.hinweis")
	_lenk_ist = move_toward(_lenk_ist, ziel, delta * 2.2)
	steering = _lenk_ist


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
