class_name FigurVorschau
extends SubViewportContainer
## AP175: die Spielfigur (und auf Wunsch das Startauto) in 3D. Mit gedrueckter Maustaste oder den Knoepfen drehbar,
## Blick auf das Gesicht oder die ganze Figur. Nur Darstellung.

var _wurzel: Node3D
var _figur: Node3D
var _kamera: Camera3D
var _nah := false
var _mit_auto := false
var _dreh := 0.0
var _hoehe := 1.75


func _init() -> void:
	stretch = true
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	var umgebung := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Farben.GRUND_HELL
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.74)
	env.ambient_light_energy = 0.75
	umgebung.environment = env
	vp.add_child(umgebung)
	# warmes Abendlicht von vorn, kuehles Gegenlicht von hinten
	for licht in [[Vector3(-32, 28, 0), Color(1.0, 0.93, 0.82), 0.85, true], [Vector3(-20, -140, 0), Color(0.68, 0.78, 1.0), 0.5, false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = licht[0]
		l.light_color = licht[1]
		l.light_energy = licht[2]
		l.shadow_enabled = licht[3]
		vp.add_child(l)
	var boden := MeshInstance3D.new()
	var platte := CylinderMesh.new()
	platte.top_radius = 0.75
	platte.bottom_radius = 0.8
	platte.height = 0.06
	platte.radial_segments = 48
	boden.mesh = platte
	boden.position.y = -0.03
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Farben.KNOPF
	boden.material_override = bm
	vp.add_child(boden)
	_kamera = Camera3D.new()
	_kamera.fov = 30
	vp.add_child(_kamera)
	_wurzel = Node3D.new()
	vp.add_child(_wurzel)


## auto_typ: Fahrzeugtyp aus Daten.fahrzeuge["typen"] oder "" fuer die Figur allein.
func zeige(aussehen: Dictionary, anrede: String = "keine", auto_typ: String = "", lack: String = "silber") -> void:
	for k in _wurzel.get_children():
		_wurzel.remove_child(k)
		k.queue_free()
	_figur = Spielfigur.baue(aussehen, anrede)
	_wurzel.add_child(_figur)
	_hoehe = float(Spielfigur.vollstaendig(aussehen, anrede)["groesse"]) / 100.0
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	_mit_auto = typen.has(auto_typ)
	if _mit_auto:
		var auto := FahrzeugModell.baue(typen[auto_typ], Daten.farbe(lack), {"lack": 2, "karosserie": 2})
		auto.position = Vector3(1.3, 0, -3.0)
		auto.rotation_degrees.y = 145  # Modellfront -Z: schraeg zur Kamera
		_wurzel.add_child(auto)
	_richte()


func gesicht(nah: bool) -> void:
	_nah = nah
	_richte()


func drehe(grad: float) -> void:
	_dreh = wrapf(_dreh + grad, -180.0, 180.0)
	_richte()


func _richte() -> void:
	if _figur != null:
		_figur.rotation_degrees.y = _dreh
	var ort := Vector3(0, _hoehe * 0.54, 4.1)
	var ziel := Vector3(0, _hoehe * 0.51, 0)
	if _nah:
		ort = Vector3(0, _hoehe - 0.13, 1.25)
		ziel = Vector3(0, _hoehe - 0.15, 0)
	elif _mit_auto:
		ort = Vector3(0.5, 1.7, 6.6)
		ziel = Vector3(0.45, 0.85, 0)
	_kamera.look_at_from_position(ort, ziel)


func _gui_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseMotion and (ereignis.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		drehe(ereignis.relative.x * 0.6)
