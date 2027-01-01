extends SceneTree
## AP171 (V89): grobes Netz aus dem feinen Original, fuer tools/baue_meshy_netz.py. Vereinfacht mit Godots eingebautem
## meshoptimizer (ImporterMesh.generate_lods) und wickelt die Textur mit dem eingebauten xatlas (lightmap_unwrap) neu ab.
## Aufruf: godot --headless --path <leerer Projektordner> --script meshy_netz.gd -- <Zielzahl> <Arbeitsordner> [...]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var ziel := int(args[0])
	for i in range(1, args.size()):
		_netz(args[i], ziel)
	quit()


func _netz(d: String, ziel: int) -> void:
	var pos := FileAccess.get_file_as_bytes(d + "/wpos.bin").to_float32_array()
	var nrm := FileAccess.get_file_as_bytes(d + "/wnrm.bin").to_float32_array()
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	p.resize(pos.size() / 3)
	n.resize(p.size())
	for i in p.size():
		p[i] = Vector3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2])
		n[i] = Vector3(nrm[i * 3], nrm[i * 3 + 1], nrm[i * 3 + 2])
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_INDEX] = FileAccess.get_file_as_bytes(d + "/widx.bin").to_int32_array()
	var quelle := ImporterMesh.new()
	quelle.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	quelle.generate_lods(60.0, 60.0, [])
	var felder := quelle.get_surface_arrays(0)
	var wahl := PackedInt32Array()
	for i in quelle.get_surface_lod_count(0):  # die Stufe, deren Dreieckszahl dem Ziel am naechsten liegt
		var stufe := quelle.get_surface_lod_indices(0, i)
		if wahl.is_empty() or absi(stufe.size() / 3 - ziel) < absi(wahl.size() / 3 - ziel):
			wahl = stufe
	var ecken: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = felder[Mesh.ARRAY_NORMAL]
	var neu := {}
	var p2 := PackedVector3Array()
	var n2 := PackedVector3Array()
	var folge := PackedInt32Array()
	for i in wahl:
		if not neu.has(i):
			neu[i] = p2.size()
			p2.append(ecken[i])
			n2.append(normalen[i])
		folge.append(neu[i])
	var b: Array = []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = p2
	b[Mesh.ARRAY_NORMAL] = n2
	b[Mesh.ARRAY_INDEX] = folge
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	var fehler := netz.lightmap_unwrap(Transform3D(), 0.0022)
	if fehler != OK:
		printerr("NETZ-FEHLER ", d, " ", fehler)
		return
	var r := netz.surface_get_arrays(0)
	for eintrag in [["p", r[Mesh.ARRAY_VERTEX]], ["n", r[Mesh.ARRAY_NORMAL]], ["t", r[Mesh.ARRAY_TEX_UV2]], ["i", r[Mesh.ARRAY_INDEX]]]:
		var f := FileAccess.open(d + "/u_%s.bin" % eintrag[0], FileAccess.WRITE)
		f.store_buffer(eintrag[1].to_byte_array())
	print("NETZ %s Dreiecke=%d Ecken=%d Abwicklung=%s" % [d.get_file(), folge.size() / 3, r[Mesh.ARRAY_VERTEX].size(), netz.lightmap_size_hint])
