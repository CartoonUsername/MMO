extends SceneTree
# AP121: prueft die Spiel-Schnittstelle der Premium-Limousine (Vorschlag Claude).
#   godot --headless --path . -s res://tests/test_premium_fahrzeug.gd

func _lage(m: Node3D, oben: Node3D) -> Transform3D:
	# Lage relativ zur Wurzel, ohne Szenenbaum (global_transform gilt erst im Baum)
	var t := Transform3D.IDENTITY
	var n: Node = m
	while n != oben and n is Node3D:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _aabb(n: Node3D) -> AABB:
	var a := AABB()
	var erst := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.visibility_range_begin > 0.0:
			continue  # nur LOD0
		var b: AABB = _lage(m, n) * m.get_aabb()
		a = b if erst else a.merge(b)
		erst = false
	return a


func _initialize() -> void:
	var fehler := 0
	var auto := PremiumFahrzeug.baue(Color(0.6, 0.1, 0.1), true)
	var a := _aabb(auto)
	var soll: Dictionary = PremiumFahrzeug.MASSE
	var pruef := {
		"laenge": [a.size.z, soll["laenge"]], "breite_mit_spiegeln": [a.size.x, soll["breite"] + 0.40],
		"hoehe": [a.end.y, soll["hoehe"]], "boden": [a.position.y, 0.0], "mitte_x": [a.get_center().x, 0.0],
	}
	for k in pruef:
		var ok: bool = absf(float(pruef[k][0]) - float(pruef[k][1])) < 0.06
		print("PREMIUM-TEST %s ist=%.3f soll=%.3f %s" % [k, pruef[k][0], pruef[k][1], "ok" if ok else "FEHLER"])
		fehler += 0 if ok else 1
	var raeder := auto.find_children("Rad_*", "Node3D", true, false).size()
	var front_z := 0.0
	for mi in auto.find_children("*", "MeshInstance3D", true, false):
		var mat := (mi as MeshInstance3D).mesh.surface_get_material(0)
		if mat and mat.resource_name == "Licht_Tagfahr":
			front_z = (_lage(mi, auto) * (mi as MeshInstance3D).get_aabb()).get_center().z
	print("PREMIUM-TEST raeder=%d front_z=%.2f" % [raeder, front_z])
	fehler += 0 if raeder >= 4 else 1
	fehler += 0 if front_z < -2.0 else 1  # Vorderseite zeigt nach -Z wie im Spiel
	var ohne := PremiumFahrzeug.baue(Color.WHITE, false)
	var rest := ohne.find_children("Rad_*", "Node3D", true, false).size() + ohne.find_children("Sattel_*", "Node3D", true, false).size()
	print("PREMIUM-TEST ohne_raeder rest=%d" % rest)
	fehler += 0 if rest == 0 else 1
	var rad := PremiumFahrzeug.rad()
	var ra := _aabb(rad)
	print("PREMIUM-TEST rad x=%.3f y=%.3f z=%.3f" % [ra.size.x, ra.size.y, ra.size.z])
	fehler += 0 if ra.size.x < 0.35 and absf(ra.size.y - 0.68) < 0.03 else 1  # Achse entlang X
	ohne.free()
	auto.free()
	rad.free()
	print("PREMIUM-TEST ERGEBNIS fehler=%d" % fehler)
	quit(1 if fehler else 0)
