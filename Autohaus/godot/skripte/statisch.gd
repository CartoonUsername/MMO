class_name Statisch
extends RefCounted
## AP161 (V80, Vorschlag Claude): unbewegte Kleinteile mit gleichem Material zu einem Netz zusammenfassen, je Gruppe ein
## Zeichenaufruf statt einer je Teil. Gleiches Bild; angefasst werden nur namenlose Netze ohne Kinder, Skript und
## Sichtweite mit deckendem Standardmaterial (alles andere koennte spaeter noch gebraucht oder sortiert werden).


## Fasst die passenden direkten Kinder von eltern zusammen; gibt zurueck, wie viele Netze dabei weggefallen sind.
static func backe(eltern: Node3D) -> int:
	var gruppen := {}
	for k in eltern.get_children():
		if not _passt(k):
			continue
		var mi := k as MeshInstance3D
		var schluessel := "%d %s" % [mi.cast_shadow, kennung(mi.material_override)]
		if not gruppen.has(schluessel):
			gruppen[schluessel] = []
		gruppen[schluessel].append(mi)
	var weg := 0
	for schluessel in gruppen:
		var teile: Array = gruppen[schluessel]
		if teile.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for mi: MeshInstance3D in teile:
			st.append_from(mi.mesh, 0, mi.transform)
		var aus := MeshInstance3D.new()
		aus.mesh = st.commit()
		aus.material_override = (teile[0] as MeshInstance3D).material_override
		aus.cast_shadow = (teile[0] as MeshInstance3D).cast_shadow
		for mi: MeshInstance3D in teile:
			eltern.remove_child(mi)
			mi.free()
		eltern.add_child(aus)
		weg += teile.size() - 1
	return weg


static func _passt(k: Node) -> bool:
	if not (k is MeshInstance3D) or not String(k.name).begins_with("@"):
		return false
	var mi := k as MeshInstance3D
	if mi.mesh == null or mi.mesh.get_surface_count() != 1 or not mi.visible or mi.layers != 1:
		return false
	if mi.get_child_count() > 0 or mi.get_script() != null or not mi.get_groups().is_empty() or not mi.get_meta_list().is_empty():
		return false
	if mi.visibility_range_begin > 0.0 or mi.visibility_range_end > 0.0:
		return false
	var s := mi.transform.basis.get_scale()
	if absf(s.x - s.y) > 0.001 or absf(s.x - s.z) > 0.001 or s.x < 0.0:  # ungleich gestreckt verboege die Normalen
		return false
	var m := mi.material_override as StandardMaterial3D
	return m != null and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED \
		and m.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED and (not m.uv1_triplanar or m.uv1_world_triplanar)


## Alle gespeicherten Werte eines Materials als Text: gleiche Werte, gleiche Kennung.
static func kennung(m: Material) -> String:
	var teile: Array = [m.get_class()]
	for p in m.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_STORAGE) or String(p["name"]).begins_with("resource_"):
			continue
		var w: Variant = m.get(p["name"])
		teile.append("%s=%s" % [p["name"], (w as Object).get_instance_id() if w is Object else w])
	return ";".join(teile)
