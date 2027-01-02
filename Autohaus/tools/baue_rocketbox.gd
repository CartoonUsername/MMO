extends SceneTree
## AP148 (V66, Vorschlag Claude): wandelt ausgewaehlte Figuren der Microsoft Rocketbox Avatar Library (MIT) in kleine GLB
## fuer godot/assets/rocketbox/: Farbtexturen 1024, Normalen und Haar 512 (WebP in der Datei), Clips "parado" (stehen) und
## "andar" (gehen, ohne Vorwaertsbewegung). Die Quelle liegt ausserhalb des Repositorys (Zweig master, teilweise geklont).
##
## godot --headless --path godot --script "$PWD/tools/baue_rocketbox.gd" -- <Ordner microsoft-rocketbox>
## Bei neuen Figuren nach dem ersten Import in der .glb.import gltf/embedded_image_handling=2 setzen, die dabei
## ausgepackten .webp-Dateien loeschen und neu importieren (sonst liegen die Texturen doppelt im Projekt).
##
## AP175 (V93): mit "spieler" als zweitem Wort entstehen die waehlbaren Figuren des Spielers in assets/rocketbox/spieler/:
## je Figur GLB mit dem Laufclip "correr", zwei Masken (Koerper: R Oberteil, G Hose, B Schuhe, A Haut; Kopf: R Haar,
## A Haut) zum Umfaerben, ein Vorschaubild und figuren.json mit den mittleren Helligkeiten je Bereich.

const ZIEL := "res://assets/rocketbox/"
const FIGUREN := ["Professions/Business_Male_01", "Adults/Female_Adult_01", "Adults/Female_Adult_09", "Adults/Male_Adult_03",
	"Adults/Male_Adult_04", "Professions/Construction_Male_05"]

const ZIEL_SPIELER := "res://assets/rocketbox/spieler/"
const SPIELER := ["Adults/Female_Adult_01", "Adults/Female_Adult_02", "Adults/Female_Adult_03", "Adults/Female_Adult_08",
	"Adults/Female_Adult_09", "Adults/Female_Adult_12", "Adults/Female_Adult_15", "Professions/Business_Female_01",
	"Adults/Male_Adult_01", "Adults/Male_Adult_03", "Adults/Male_Adult_04", "Adults/Male_Adult_08", "Adults/Male_Adult_12",
	"Adults/Male_Adult_17", "Professions/Business_Male_01", "Professions/Business_Male_07"]
const MASKE := 512
## Vorlagen mit blossen Armen bzw. Beinen; nur bei ihnen darf dort Haut erkannt werden (sonst wird ein brauner
## Aermel zu Haut). Haende sind immer Haut.
const NACKTE_ARME := ["Female_Adult_01", "Female_Adult_03", "Female_Adult_08", "Male_Adult_01", "Male_Adult_08"]
const NACKTE_BEINE := ["Female_Adult_02", "Female_Adult_12", "Male_Adult_01"]
const OHNE_KOPFHAAR := ["Male_Adult_03", "Male_Adult_17", "Business_Male_07"]  ## graues Haar, Muetze, Glatze: nicht faerbbar
const OHNE_STRAEHNEN := ["Male_Adult_01", "Male_Adult_04", "Male_Adult_08", "Business_Female_01", "Female_Adult_15", "Business_Male_01"]  ## umgefaerbt sehen ihre Straehnen wie Flicken aus
const HAUT_WEIT := {"Female_Adult_01": 0.042}  ## engere Hauterkennung: rosa Bluse liegt nahe an der Haut
## Wo das Oberteil endet, in Metern ueber (+) oder unter (-) dem Beckenknochen; an den Vorlagen abgelesen.
const SAUM := {"Female_Adult_01": 0.0, "Female_Adult_02": 0.02, "Female_Adult_03": -0.10, "Female_Adult_08": 0.045,
	"Female_Adult_09": -0.175, "Female_Adult_12": 0.0, "Female_Adult_15": -0.015, "Business_Female_01": -0.095,
	"Male_Adult_01": 0.01, "Male_Adult_03": -0.085, "Male_Adult_04": 0.0, "Male_Adult_08": 0.0, "Male_Adult_12": 0.02,
	"Male_Adult_17": -0.015, "Business_Male_01": -0.085, "Business_Male_07": 0.07}

var _quelle := ""
var _spieler := false
var _ziel := ZIEL
var _eintraege: Array = []


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	await process_frame
	_quelle = OS.get_cmdline_user_args()[0].path_join("Assets")
	_spieler = OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] == "spieler"
	_ziel = ZIEL_SPIELER if _spieler else ZIEL
	DirAccess.make_dir_recursive_absolute(_ziel)
	for figur: String in (SPIELER if _spieler else FIGUREN):
		if not _baue(figur):
			printerr("FEHLER ", figur)
			quit(1)
			return
	DirAccess.copy_absolute(_quelle.get_base_dir().path_join("LICENSE.md"), ProjectSettings.globalize_path(ZIEL + "LICENSE-MIT.txt"))
	if _spieler:
		var f := FileAccess.open(_ziel + "figuren.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"_quelle": "erzeugt von tools/baue_rocketbox.gd aus der Microsoft Rocketbox Avatar Library (MIT)",
			"figuren": _eintraege}, " ") + "\n")
		f.close()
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
				m.cull_mode = BaseMaterial3D.CULL_DISABLED if _spieler else BaseMaterial3D.CULL_BACK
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
	if _spieler:
		var rennen := _clip("all_animations_max_motextr_xy/%s_run_neutral_01" % g)
		if rennen == null:
			return false
		bibliothek.add_animation("correr", rennen)
	spieler.add_animation_library("", bibliothek)
	if _spieler and not _masken(figur, szene):
		return false
	var doc := GLTFDocument.new()
	doc.image_format = "Lossy WebP"
	doc.lossy_quality = 0.9
	var zustand := GLTFState.new()
	if doc.append_from_scene(szene, zustand) != OK:
		return false
	var pfad := _ziel + name.to_lower() + ".glb"
	var fehler := doc.write_to_filesystem(zustand, pfad)
	szene.free()
	print(pfad, " ", error_string(fehler), " ", FileAccess.get_file_as_bytes(pfad).size() / 1024, " KB")
	return fehler == OK


## Bereich eines Knochens: 0 Haut oder Kopf, 1 Oberteil, 2 Hose, 3 Schuhe.
func _bereich(knochen: String) -> int:
	if knochen.contains("Hand") or knochen.contains("Finger"):
		return 0
	for teil in ["Foot", "Toe"]:
		if knochen.contains(teil):
			return 3
	for teil in ["Pelvis", "Thigh", "Calf"]:
		if knochen.contains(teil):
			return 2
	for teil in ["Spine", "Clavicle", "UpperArm", "Forearm"]:
		if knochen.contains(teil):
			return 1
	return 0


## Dreieck in UV-Lage abtasten; ruft je Bildpunkt f(x, y, gewichte) auf, gewichte = Anteile der drei Ecken.
func _fuelle(a: Vector2, b: Vector2, c: Vector2, f: Callable) -> void:
	var lo := a.min(b).min(c)
	var hi := a.max(b).max(c)
	var flaeche := (b - a).cross(c - a)
	if absf(flaeche) < 0.0001:
		return
	var rand := 0.02 if absf(flaeche) > 4.0 else 0.4  # Nahtstellen mitnehmen
	for y in range(floori(lo.y) - 1, ceili(hi.y) + 1):
		for x in range(floori(lo.x) - 1, ceili(hi.x) + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var u := (b - p).cross(c - p) / flaeche
			var v := (c - p).cross(a - p) / flaeche
			if u >= -rand and v >= -rand and 1.0 - u - v >= -rand:
				f.call(posmod(x, MASKE), posmod(y, MASKE), Vector3(u, v, 1.0 - u - v))


static func _median(farben: Array) -> Color:
	var aus := Color()
	for k in 3:  # je Farbkanal, damit einzelne Lippen- oder Schattenpunkte die Farbe nicht verschieben
		var werte := farben.map(func(c: Color) -> float: return c[k])
		werte.sort()
		aus[k] = werte[werte.size() / 2]
	return aus


static func _abstand(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


static func _aehnlich(c: Color, haut: Color, weit: float = 0.035) -> bool:
	var s := maxf(c.r + c.g + c.b, 0.01)
	var h := maxf(haut.r + haut.g + haut.b, 0.01)
	var farbart := Vector2(c.r / s - haut.r / h, c.g / s - haut.g / h).length()
	var hell := c.get_luminance() / maxf(haut.get_luminance(), 0.01)
	return farbart < weit and hell > 0.4 and hell < 1.8


func _masken(figur: String, szene: Node) -> bool:
	var skelett := szene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var kopf_knochen := skelett.find_bone("Bip01 Head")
	var kopf := skelett.get_bone_global_rest(kopf_knochen).origin
	var dreiecke := {"body": [], "head": [], "opacity": []}  # je Eintrag [uv0, uv1, uv2, Bereich, Haar]
	var bilder := {}
	for mi: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			var art := mat.resource_name.get_slice("_", mat.resource_name.get_slice_count("_") - 1)
			if not dreiecke.has(art):
				continue
			var img := mat.albedo_texture.get_image()
			img.resize(MASKE, MASKE, Image.INTERPOLATE_BILINEAR)
			bilder[art] = img
			var a: Array = mi.mesh.surface_get_arrays(i)
			var punkte: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
			var knochen: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var gewicht: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var je := knochen.size() / punkte.size()
			var bereich := PackedInt32Array()
			var haar := PackedByteArray()
			var gesicht := PackedByteArray()
			var hoch := PackedFloat32Array()
			var rumpf := PackedByteArray()
			var ort := PackedVector3Array()
			var auge := PackedByteArray()
			var hinten := PackedByteArray()
			var seite := PackedByteArray()  # neben dem Gesicht haengendes Haar
			var vorn := PackedByteArray()  # Stirn und Augen: dort ist helle Haut, und die Haarteile sind Wimpern
			var hand := PackedByteArray()
			var frei := PackedByteArray()  # hier darf Haut sein: Hals und Ausschnitt, blosse Arme und Beine
			var arme := NACKTE_ARME.has(figur.get_file())
			var beine := NACKTE_BEINE.has(figur.get_file())
			var hals := skelett.get_bone_global_rest(skelett.find_bone("Bip01 Neck")).origin
			for v in punkte.size():
				var best := 0
				for k in je:
					if gewicht[v * je + k] > gewicht[v * je + best]:
						best = k
				var bind := knochen[v * je + best]
				var bn := String(mi.skin.get_bind_name(bind))
				var nr := skelett.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(bind)
				var knochenname := skelett.get_bone_name(nr)
				bereich.append(_bereich(knochenname))
				var p := skelett.get_bone_global_rest(nr) * (mi.skin.get_bind_pose(bind) * punkte[v])
				var torso := knochenname.contains("Spine") or knochenname.contains("Clavicle") or knochenname.contains("Pelvis") or knochenname.contains("Thigh")
				hand.append(1 if knochenname.contains("Hand") or knochenname.contains("Finger") else 0)
				var arm := knochenname.contains("UpperArm") or knochenname.contains("Forearm")
				var bein := knochenname.contains("Calf")
				var oben := p.y > hals.y - (0.18 if arme else 0.08)  # Hals und Ausschnitt
				frei.append(1 if oben or (arme and arm) or (beine and bein) or knochenname.contains("Head") or knochenname.contains("Neck") else 0)
				hoch.append(p.y)
				ort.append(p)
				auge.append(1 if p.z > kopf.z + 0.06 and p.y > kopf.y + 0.06 and p.y < kopf.y + 0.125 and absf(p.x - kopf.x) < 0.058 else 0)
				rumpf.append(1 if torso else 0)
				# Haar: ueber der Stirn, hinten am Kopf oder seitlich an den Schlaefen (Blick nach +Z)
				haar.append(1 if p.y > kopf.y + 0.105 or (p.z < kopf.z - 0.025 and p.y > kopf.y + 0.02)
					or (absf(p.x - kopf.x) > 0.055 and p.z < kopf.z + 0.06 and p.y > kopf.y + 0.085) else 0)
				hinten.append(1 if p.z < kopf.z - 0.005 else 0)
				seite.append(1 if absf(p.x - kopf.x) > 0.055 and p.z < kopf.z + 0.1 else 0)
				vorn.append(1 if p.z > kopf.z + 0.05 and p.y < kopf.y + 0.14 and absf(p.x - kopf.x) < 0.07 else 0)
				gesicht.append(1 if p.z > kopf.z + 0.06 and p.y > kopf.y + 0.02 and p.y < kopf.y + 0.09 else 0)
			var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for d in index.size() / 3:
				var e := [index[d * 3], index[d * 3 + 1], index[d * 3 + 2]]
				var r := [bereich[e[0]], bereich[e[1]], bereich[e[2]]]
				var mehr: int = r[0] if r[0] == r[1] or r[0] == r[2] else r[1]
				dreiecke[art].append([uv[e[0]] * MASKE, uv[e[1]] * MASKE, uv[e[2]] * MASKE, mehr,
					haar[e[0]] + haar[e[1]] + haar[e[2]] >= 2,
					gesicht[e[0]] + gesicht[e[1]] + gesicht[e[2]] == 3, frei[e[0]] + frei[e[1]] + frei[e[2]] >= 2,
					Vector3(hoch[e[0]], hoch[e[1]], hoch[e[2]]), rumpf[e[0]] + rumpf[e[1]] + rumpf[e[2]] >= 2,
					hand[e[0]] + hand[e[1]] + hand[e[2]] >= 2,
					vorn[e[0]] + vorn[e[1]] + vorn[e[2]] == 3,
					maxf(hoch[e[0]], maxf(hoch[e[1]], hoch[e[2]])) < kopf.y + 0.11,
					minf(hoch[e[0]], minf(hoch[e[1]], hoch[e[2]])) > kopf.y + 0.15,
					hinten[e[0]] + hinten[e[1]] + hinten[e[2]] == 3,
					maxf(ort[e[0]].distance_to(ort[e[1]]), maxf(ort[e[1]].distance_to(ort[e[2]]), ort[e[2]].distance_to(ort[e[0]]))),
					auge[e[0]] + auge[e[1]] + auge[e[2]] == 3,
					seite[e[0]] + seite[e[1]] + seite[e[2]] == 3])
	# Hautfarbe der Figur: Mitte (nach Helligkeit) der Bildpunkte auf Wangen und Nase
	var proben: Array = []
	for d: Array in dreiecke["head"]:
		if d[5]:
			_fuelle(d[0], d[1], d[2], func(x: int, y: int, _w: Vector3) -> void: proben.append(bilder["head"].get_pixel(x, y)))
	if proben.is_empty():
		printerr("kein Gesicht gefunden: ", figur)
		return false
	var haut := _median(proben)
	# Haarfarbe am Scheitel: im Haarbereich ist Haar, was ihr naeher ist als der Haut
	var scheitel: Array = []
	for d: Array in dreiecke["head"]:
		if d[12]:
			_fuelle(d[0], d[1], d[2], func(x: int, y: int, _w: Vector3) -> void: scheitel.append(bilder["head"].get_pixel(x, y)))
	var haarfarbe := _median(scheitel) if not scheitel.is_empty() else haut
	var kopfhaar := not OHNE_KOPFHAAR.has(figur.get_file()) and _abstand(haarfarbe, haut) > 0.08
	var summe := {"oberteil": Vector2.ZERO, "hose": Vector2.ZERO, "schuhe": Vector2.ZERO, "haar_kopf": Vector2.ZERO, "haar": Vector2.ZERO}
	var namen := ["", "oberteil", "hose", "schuhe"]
	var saum: float = skelett.get_bone_global_rest(skelett.find_bone("Bip01 Pelvis")).origin.y + float(SAUM[figur.get_file()])
	for art in ["body", "head"]:
		var maske := Image.create(MASKE, MASKE, false, Image.FORMAT_RGBA8)
		maske.fill(Color(0, 0, 0, 0))
		var bild: Image = bilder[art]
		for d: Array in dreiecke[art]:
			var ber: int = d[3]
			var ist_haar: bool = d[4]
			var darf: bool = d[6]
			var weit: float = HAUT_WEIT.get(figur.get_file(), 0.065) if art == "body" else 0.085
			var ist_hand: bool = art == "body" and d[9]
			var ecken: Vector3 = d[7]
			var am_rumpf: bool = art == "body" and d[8] and (ber == 1 or ber == 2)
			_fuelle(d[0], d[1], d[2], func(x: int, y: int, w: Vector3) -> void:
				var c := bild.get_pixel(x, y)
				var braue: bool = d[10] and ecken.dot(w) < kopf.y + 0.125
				var haar_punkt: bool = art == "head" and ist_haar and kopfhaar and not braue and _abstand(c, haarfarbe) < _abstand(c, haut) * 0.9
				# lange Haare unter dem Kopfknochen: nur, was der Haarfarbe deutlich naeher ist als der Haut
				if art == "head" and kopfhaar and not haar_punkt and not braue and (d[13] or d[16]) and ecken.dot(w) > kopf.y - 0.3:
					haar_punkt = _abstand(c, haarfarbe) < _abstand(c, haut) * 0.75
				var ist_haut: bool = ist_hand or (not haar_punkt and (art == "head" or darf) and _aehnlich(c, haut, weit))
				var m := Color(0, 0, 0, 1.0 if ist_haut else 0.0)
				if not ist_haut:
					var wo := ""
					if art == "body" and ber > 0:
						var teil := ber
						if am_rumpf:  # am Rumpf entscheidet die Hoehe, damit der Saum gerade ist
							teil = 1 if ecken.dot(w) > saum else 2
						m[teil - 1] = 1.0
						wo = namen[teil]
					elif haar_punkt:
						m.r = 1.0
						wo = "haar_kopf"
					if wo != "":
						summe[wo] += Vector2(c.get_luminance(), 1.0)
				maske.set_pixel(x, y, m))
		var datei := _ziel + figur.get_file().to_lower() + ("_koerper.png" if art == "body" else "_kopf.png")
		maske.save_png(ProjectSettings.globalize_path(datei))
	var haare := Image.create(MASKE, MASKE, false, Image.FORMAT_RGBA8)
	haare.fill(Color(1, 1, 1, 1))  # schwarz = Wimpern und Brauen, die bleiben wie in der Vorlage
	for d: Array in dreiecke["opacity"]:
		if d[15] and float(d[14]) < 0.022:  # Wimpern und Brauenteile sind winzig und sitzen an den Augen
			_fuelle(d[0], d[1], d[2], func(x: int, y: int, _w: Vector3) -> void: haare.set_pixel(x, y, Color(0, 0, 0, 1)))
	haare.save_png(ProjectSettings.globalize_path(_ziel + figur.get_file().to_lower() + "_haar.png"))
	if bilder.has("opacity"):
		var o: Image = bilder["opacity"]
		for y in MASKE:
			for x in MASKE:
				var c := o.get_pixel(x, y)
				if c.a > 0.5:
					summe["haar"] += Vector2(c.get_luminance(), 1.0)
	var mittel := {}
	for k: String in summe:
		var s: Vector2 = summe[k]
		mittel[k] = snappedf(s.x / s.y, 0.001) if s.y > 0.0 else 0.3
	var name := figur.get_file()
	var vorschau := Image.load_from_file(_quelle.path_join("Avatars/%s/%s.png" % [figur, name]))
	vorschau = vorschau.get_region(vorschau.get_used_rect())
	vorschau.resize(maxi(1, vorschau.get_width() * 220 / vorschau.get_height()), 220, Image.INTERPOLATE_LANCZOS)
	vorschau.save_png(ProjectSettings.globalize_path(_ziel + name.to_lower() + ".png"))
	_eintraege.append({"datei": name.to_lower(), "geschlecht": "f" if name.contains("Female") else "m",
		"haut": [snappedf(haut.r, 0.001), snappedf(haut.g, 0.001), snappedf(haut.b, 0.001)], "mittel": mittel,
		"straehnen": not OHNE_STRAEHNEN.has(name),
		"haar_faerbbar": not OHNE_KOPFHAAR.has(name)})
	return true
