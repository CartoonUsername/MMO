class_name PremiumFahrzeug
extends RefCounted
# AP121 Adapter (Vorschlag Claude): stellt die Premium-Limousine L1 mit derselben Schnittstelle bereit wie
# FahrzeugModell im Spiel (baue / rad / rad_versatz). Liegt nur im Prototyp; das Spiel wird NICHT geaendert.
# Konventionen wie im Spiel: Vorderseite zeigt nach -Z, Ursprung am Boden in Fahrzeugmitte, 1 Einheit = 1 m,
# Rad-Achse entlang X. FahrbaresAuto kann baue(..., false) als Karosserie und rad() je VehicleWheel3D nutzen.

const MODELL := "res://assets/premium/limousine_l1.glb"
const RAD := "res://assets/premium/limousine_l1_rad.glb"
const MASSE := {"laenge": 5.0, "breite": 1.9, "hoehe": 1.47, "radstand": 3.0, "spur": 1.62, "rad_r": 0.34, "achse_v": -1.48, "achse_h": 1.52}


## Karosserie mit oder ohne Raeder; lack ersetzt nur die Farbe des Materials "Lack".
static func baue(lack: Color, mit_raedern: bool = true) -> Node3D:
	var wurzel: Node3D = (load(MODELL) as PackedScene).instantiate()
	wurzel.name = "PremiumL1"
	if not mit_raedern:
		for n in wurzel.find_children("*", "Node3D", true, false):
			if is_instance_valid(n) and (n.name.begins_with("Rad_") or n.name.begins_with("Sattel_")):
				n.get_parent().remove_child(n)
				n.free()
	for mi in wurzel.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).mesh.surface_get_material(0)
		if m and m.resource_name.begins_with("Lack") and m is BaseMaterial3D:
			var neu := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
			neu.albedo_color = lack
			(mi as MeshInstance3D).set_surface_override_material(0, neu)
	return wurzel


## Einzelrad mit Bremse, Achse entlang X, Mitte im Ursprung (wie FahrzeugModell.rad).
static func rad() -> Node3D:
	return (load(RAD) as PackedScene).instantiate()


## Seitlicher Versatz der Radmitte zur Physikspur; L1 sitzt genau auf der Spur.
static func rad_versatz() -> float:
	return 0.0
