extends SceneTree
## AP148 (V66, Vorschlag Claude): wandelt ausgewaehlte Figuren der Microsoft Rocketbox Avatar Library (MIT) in kleine GLB
## fuer godot/assets/rocketbox/: Farbtexturen 1024, Normalen und Haar 512 (WebP in der Datei), Clips "parado" (stehen) und
## "andar" (gehen, ohne Vorwaertsbewegung). Die Quelle liegt ausserhalb des Repositorys (Zweig master, teilweise geklont).
##
## godot --headless --path godot --script "$PWD/tools/baue_rocketbox.gd" -- <Ordner microsoft-rocketbox>
## Bei neuen Figuren nach dem ersten Import in der .glb.import gltf/embedded_image_handling=2 setzen, die dabei
## ausgepackten .webp-Dateien loeschen und neu importieren (sonst liegen die Texturen doppelt im Projekt).

const ZIEL := "res://assets/rocketbox/"
const FIGUREN := ["Professions/Business_Male_01", "Adults/Female_Adult_01", "Adults/Female_Adult_09", "Adults/Male_Adult_03",
	"Adults/Male_Adult_04", "Professions/Construction_Male_05"]

var _quelle := ""


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	await process_frame
	_quelle = OS.get_cmdline_user_args()[0].path_join("Assets")
	DirAccess.make_dir_recursive_absolute(ZIEL)
	for figur: String in FIGUREN:
		if not _baue(figur):
			printerr("FEHLER ", figur)
			quit(1)
			return
	DirAccess.copy_absolute(_quelle.get_base_dir().path_join("LICENSE.md"), ProjectSettings.globalize_path(ZIEL + "LICENSE-MIT.txt"))
	quit()


func _lade(pfad: String) -> Node:
	var doc := FBXDocument.new()
	var zustand := FBXState.new()
	if doc.append_from_file(_quelle.path_join(pfad), zustand) != OK:
		return null
	return doc.generate_scene(zustand)


func _textur(figur: String, name: String, groesse: int) -> ImageTexture:
	var img := Image.load_from_file(_quelle.path_join("Avatars/%s/Textures/%s.tga" % [figur, name]))
	if img == null:
		return null
	img.fix_alpha_edges()  # sonst blutet bei Haaren das Schwarz der durchsichtigen Stellen in den Rand
	img.resize(groesse, groesse, Image.INTERPOLATE_LANCZOS)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	t.resource_name = name
	return t


## Clip aus einer Animationsdatei; die Vorwaerts- und Seitenbewegung der Huefte wird festgehalten.
func _clip(datei: String) -> Animation:
	var szene := _lade("Animations/" + datei + ".max.fbx")
	if szene == null:
		return null
	var spieler := szene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clip := spieler.get_animation(spieler.get_animation_list()[0]).duplicate(true) as Animation
	var spur := clip.find_track(NodePath("Skeleton3D:Bip01"), Animation.TYPE_POSITION_3D)
	if spur >= 0:
		var start: Vector3 = clip.track_get_key_value(spur, 0)
		for k in clip.track_get_key_count(spur):
			var v: Vector3 = clip.track_get_key_value(spur, k)
			clip.track_set_key_value(spur, k, Vector3(start.x, v.y, start.z))
	for i in range(clip.get_track_count() - 1, -1, -1):
		if clip.track_get_path(i).get_concatenated_names() != &"Skeleton3D":
			clip.remove_track(i)  # Hilfsknoten aus 3ds Max, die es an der Figur nicht gibt
	szene.free()
	return clip


func _baue(figur: String) -> bool:
	var name := figur.get_file()
	var szene := _lade("Avatars/%s/Export/%s.fbx" % [figur, name])
	if szene == null:
		return false
	szene.name = name
	for anhang in szene.find_children("*", "BoneAttachment3D", true, false):
		anhang.free()
	for mi: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var stoff := mi.mesh.surface_get_material(i).resource_name  # z. B. m005_body, m005_head, m005_opacity
			var haar := stoff.ends_with("opacity")
			var m := StandardMaterial3D.new()
			m.resource_name = stoff
			m.roughness = 0.82
			m.metallic_specular = 0.25
			m.albedo_texture = _textur(figur, stoff + "_color", 512 if haar else 1024)
			if m.albedo_texture == null:
				return false
			if haar:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR  # nur Vorderseiten: Rueckseiten wirken als Striche
			else:
				var normale := _textur(figur, stoff + "_normal", 512)
				if normale != null:
					m.normal_enabled = true
					m.normal_texture = normale
			mi.mesh.surface_set_material(i, m)
	# Die Huefte (Bip01) traegt kein Gewicht und wuerde in glTF zu einem gewoehnlichen Knoten; ihre Spuren liefen dann ins
	# Leere. Als leerer Eintrag in der Haut bleibt sie ein Knochen.
	var skelett := szene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var huefte := skelett.find_bone("Bip01")
	for mi: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		var haut := mi.skin.duplicate() as Skin
		haut.add_bind(huefte, skelett.get_bone_global_rest(huefte).affine_inverse())
		haut.set_bind_name(haut.get_bind_count() - 1, "Bip01")
		mi.skin = haut
	var spieler := szene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	for alt in spieler.get_animation_library_list():
		spieler.remove_animation_library(alt)
	var bibliothek := AnimationLibrary.new()
	var g := "f" if name.begins_with("Female") else "m"
	var stehen := _clip("all_animations_max_motextr_static/%s_idle_neutral_01" % g)
	var gehen := _clip("all_animations_max_motextr_xy/%s_walk_neutral_01" % g)
	if stehen == null or gehen == null:
		return false
	bibliothek.add_animation("parado", stehen)
	bibliothek.add_animation("andar", gehen)
	spieler.add_animation_library("", bibliothek)
	var doc := GLTFDocument.new()
	doc.image_format = "Lossy WebP"
	doc.lossy_quality = 0.9
	var zustand := GLTFState.new()
	if doc.append_from_scene(szene, zustand) != OK:
		return false
	var pfad := ZIEL + name.to_lower() + ".glb"
	var fehler := doc.write_to_filesystem(zustand, pfad)
	szene.free()
	print(pfad, " ", error_string(fehler), " ", FileAccess.get_file_as_bytes(pfad).size() / 1024, " KB")
	return fehler == OK
