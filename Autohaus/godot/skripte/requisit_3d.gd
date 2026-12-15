class_name Requisit3D
extends RefCounted
## AP129 (Vorschlag Claude, autorisiert): Einzelteile aus Meshy (godot/assets/meshy/, jedes in daten/assets.json mit
## steam_ki_offenlegung). Meshy liefert Teile mit beliebigem Mass und dem Ursprung in der Mitte; hier wird auf die
## gewuenschte Hoehe skaliert, die Unterkante auf y = 0 gelegt und die Mitte auf x = z = 0 gesetzt (wie die Weltrequisiten).


## Teil laden und normieren; hoehe in Metern.
static func baue(pfad: String, hoehe: float) -> Node3D:
	var wurzel := Node3D.new()
	wurzel.name = "Requisit"  # text-ok: Knotenname
	var teil: Node3D = (load(pfad) as PackedScene).instantiate()
	wurzel.add_child(teil)
	var box := AABB()
	var erste := true
	for n in teil.find_children("*", "MeshInstance3D", true, false):  # text-ok: Klassenname
		var mi := n as MeshInstance3D
		var b := teil.transform * _lokal(teil, mi) * mi.get_aabb()
		box = b if erste else box.merge(b)
		erste = false
	if erste or box.size.y <= 0.0001:
		return wurzel
	var faktor := hoehe / box.size.y
	var mitte := box.position + box.size * 0.5
	teil.scale = Vector3.ONE * faktor
	teil.position = Vector3(-mitte.x, -box.position.y, -mitte.z) * faktor
	return wurzel


static func _lokal(wurzel: Node3D, n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var k: Node = n
	while k != null and k != wurzel:
		t = (k as Node3D).transform * t
		k = k.get_parent()
	return t
