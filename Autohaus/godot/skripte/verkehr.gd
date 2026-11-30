class_name Verkehr
extends Node3D
## Verkehr in der Region Grauthal (Inhaberwunsch vom 2026-11-30): zeigt die Autos von VerkehrSim als Modelle mit
## Kollision. Die Koerper sind kinematisch (AnimatableBody3D): sie weichen dem Spielerauto nicht aus, bremsen aber
## davor, und wer hineinfaehrt, prallt ab. Der Verkehr bleibt im Umkreis (umkreis_m) um das aktive Auto; was
## dahinter zurueckfaellt, taucht vorn wieder auf. Weit entfernte Autos werden nicht gezeichnet (sichtweite_m).
## Nur Darstellung; der Verkehr aendert keinen Spielstand.

var sim: VerkehrSim
var koerper: Array = []
var _raeder: Array = []        ## je Auto: Liste der Rad-Knoten (drehen sich mit)
var _radius: Array = []
var umkreis := INF             ## Verkehr bleibt in diesem Umkreis um das aktive Spielerauto
var _takt := 0.0


static func erzeuge(karte: Dictionary, typen: Dictionary, farben: Array, frei_um: Vector2) -> Verkehr:
	var v := Verkehr.new()
	v.name = "Verkehr"
	var cfg: Dictionary = karte.get("verkehr", {})
	v.sim = VerkehrSim.new(Strassennetz.aus_karte(karte), int(cfg.get("startwert", 20261130)))
	v.umkreis = float(cfg.get("umkreis_m", 450))
	v.sim.verteile(int(cfg.get("anzahl", 30)), frei_um, 40.0, v.umkreis)
	v._baue(typen, farben, float(cfg.get("sichtweite_m", 450)))
	return v


func _baue(typen: Dictionary, farben: Array, sicht: float) -> void:
	var typ_ids: Array = typen.keys()
	typ_ids.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = sim.rng.seed + 1
	for i in sim.autos.size():
		var typ: Dictionary = typen[typ_ids[rng.randi() % typ_ids.size()]]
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
		var modell := FahrzeugModell.baue(typ, lack, zustand, "", true)
		if not OS.get_cmdline_user_args().has("--ohne-backen"):
			FahrzeugModell.backe(modell)
		modell.rotation_degrees = Vector3(0, 180, 0)  # Modellfront -Z, Fahrtrichtung +Z (wie FahrbaresAuto)
		_sichtweite(modell, sicht)
		k.add_child(modell)
		add_child(k)
		koerper.append(k)
		_raeder.append(modell.get_children().filter(func(n): return n.name.begins_with("Rad_")))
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


## Ein Physikschritt; hindernisse sind die Spielerautos (Node3D), zentrum das aktive.
func schritt(dt: float, hindernisse: Array, zentrum: Node3D = null) -> void:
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


## Wie viele Autos des Verkehrs naeher als radius Meter an p sind (fuer Anzeige und Bildlauf).
func in_der_naehe(p: Vector3, radius: float) -> int:
	var n := 0
	for a in sim.autos:
		if (a["pos"] as Vector2).distance_to(Vector2(p.x, p.z)) < radius:
			n += 1
	return n
