class_name ZuFuss
extends CharacterBody3D
## Die Spielfigur zu Fuss (AP25, Vorschlag Claude): WASD gehen relativ zur Kamera, Shift rennen, Schwerkraft,
## Geh-Animation; das Modell kommt aus Spielfigur. Ein- und Aussteigen regelt die Welt (Taste F).

const GEHEN := 1.6        ## m/s
const RENNEN := 5.2
const BESCHLEUNIGUNG := 12.0

var modell: Node3D
var eingabe := Vector2.ZERO   ## x rechts, y vor (relativ zur Blickrichtung)
var blick_yaw := 0.0          ## Blickrichtung der Kamera um die Hochachse
var rennen := false
var _phase := 0.0


static func erzeuge(aussehen: Dictionary) -> ZuFuss:
	var z := ZuFuss.new()
	z.name = "ZuFuss"
	var form := CollisionShape3D.new()
	var kapsel := CapsuleShape3D.new()
	kapsel.radius = 0.28
	kapsel.height = 1.76
	form.shape = kapsel
	form.position.y = 0.88
	z.add_child(form)
	z.modell = Spielfigur.baue(aussehen)
	z.add_child(z.modell)
	z.floor_snap_length = 0.4
	return z


func tempo_kmh() -> float:
	return Vector2(velocity.x, velocity.z).length() * 3.6


func _physics_process(dt: float) -> void:
	var vor := Vector3(sin(blick_yaw), 0, cos(blick_yaw))
	var rechts := Vector3(-vor.z, 0, vor.x)
	var wunsch := (vor * eingabe.y + rechts * eingabe.x)
	if wunsch.length() > 1.0:
		wunsch = wunsch.normalized()
	var ziel := wunsch * (RENNEN if rennen else GEHEN)
	var flach := Vector3(velocity.x, 0, velocity.z).move_toward(ziel, BESCHLEUNIGUNG * dt)
	velocity.x = flach.x
	velocity.z = flach.z
	if not is_on_floor():
		velocity.y -= 9.81 * dt
	else:
		velocity.y = minf(velocity.y, 0.0)
	move_and_slide()
	var tempo := flach.length()
	if tempo > 0.2:
		modell.rotation.y = lerp_angle(modell.rotation.y, atan2(flach.x, flach.z), clampf(dt * 10.0, 0.0, 1.0))
		_phase += dt * (5.0 + tempo * 1.6)
	Spielfigur.bewege(modell, _phase, clampf(tempo / 2.0, 0.0, 1.0))


## Blickrichtung des Modells (fuer Kamera und Verkehr).
func richtung() -> Vector3:
	return Vector3(sin(modell.rotation.y), 0, cos(modell.rotation.y))
