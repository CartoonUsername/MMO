class_name Spielfigur
extends RefCounted
## AP20/AP175 (V93, Vorschlag Claude): die Figur des Spielers. Eine geriggte Figur der Microsoft Rocketbox Avatar
## Library (MIT; assets/rocketbox/spieler/, gebaut mit tools/baue_rocketbox.gd) mit waehlbaren Farben fuer Haut, Haar,
## Oberteil, Hose und Schuhe, Koerpergroesse und Statur. Nur Darstellung; die Wahl speichert der Kern (Index je Palette).

const ORDNER := "res://assets/rocketbox/spieler/"
const SHADER := preload("res://shader/spielfigur.gdshader")
const HAAR_SHADER := preload("res://shader/spielfigur_haar.gdshader")
const ORIGINAL := 9  ## Farbe wie in der Vorlage der Figur
const HAUT := [Color(0.79, 0.60, 0.50), Color(0.73, 0.53, 0.42), Color(0.65, 0.45, 0.34), Color(0.54, 0.36, 0.26),
	Color(0.42, 0.28, 0.20), Color(0.30, 0.20, 0.15)]
const HAAR := [Color(0.07, 0.06, 0.05), Color(0.20, 0.13, 0.08), Color(0.36, 0.24, 0.14), Color(0.57, 0.48, 0.35),
	Color(0.42, 0.16, 0.08), Color(0.48, 0.48, 0.49), Color(0.72, 0.71, 0.69), Color(0.15, 0.19, 0.42)]
const KLEIDUNG := [Color(0.16, 0.22, 0.38), Color(0.55, 0.14, 0.12), Color(0.22, 0.38, 0.24), Color(0.18, 0.18, 0.20),
	Color(0.78, 0.62, 0.20), Color(0.86, 0.86, 0.84), Color(0.42, 0.28, 0.18), Color(0.20, 0.50, 0.62)]
## Farbwahl je Feld des Aussehens; "kleidung" ist das Oberteil (so heisst es seit AP20 im Spielstand).
const PALETTEN := {"haut": HAUT, "haar": HAAR, "kleidung": KLEIDUNG, "hose": KLEIDUNG, "schuhe": KLEIDUNG}
const GROESSE_MIN := 155
const GROESSE_MAX := 200
const STATUR: Array[float] = [0.92, 1.0, 1.1]  ## schmal, normal, kraeftig (Breite und Tiefe)
const KOPF_UEBER_KNOCHEN_M := 0.19  ## vom Kopfknochen bis zum Scheitel
const GEH_TEMPO := 1.4   ## m/s, fuer die der Geh-Clip gemacht ist
const LAUF_TEMPO := 3.8  ## ebenso der Lauf-Clip

static var _figuren: Array = []


## Die waehlbaren Figuren: [{datei, geschlecht "f"|"m", haut [r,g,b], mittel {...}, straehnen, haar_faerbbar}].
static func figuren() -> Array:
	if _figuren.is_empty():
		var daten: Variant = JSON.parse_string(FileAccess.get_file_as_string(ORDNER + "figuren.json"))
		if daten is Dictionary:
			_figuren = (daten as Dictionary)["figuren"]
	return _figuren


static func farbe(palette: Array, index: int) -> Color:
	return palette[clampi(index, 0, palette.size() - 1)]


## Erste Figur, die zur Anrede passt.
static func standard_figur(anrede: String) -> int:
	var will := "f" if anrede == "frau" else "m"
	for i in figuren().size():
		if figuren()[i]["geschlecht"] == will:
			return i
	return 0


## Alle Felder gesetzt: fehlende (alte Spielstaende) bekommen die Vorlage der Figur.
static func vollstaendig(aussehen: Dictionary, anrede: String = "keine") -> Dictionary:
	var figur := clampi(int(aussehen.get("figur", standard_figur(anrede))), 0, figuren().size() - 1)
	var aus := {"figur": figur, "haut": ORIGINAL, "haar": ORIGINAL, "kleidung": ORIGINAL, "hose": ORIGINAL,
		"schuhe": ORIGINAL, "groesse": 168 if figuren()[figur]["geschlecht"] == "f" else 180, "statur": 1}
	for k: String in aus:
		if k != "figur" and aussehen.has(k):
			aus[k] = int(aussehen[k])
	aus["groesse"] = clampi(aus["groesse"], GROESSE_MIN, GROESSE_MAX)
	aus["statur"] = clampi(aus["statur"], 0, STATUR.size() - 1)
	return aus


## Gewaehlte Farbe als (r, g, b, 1), "wie die Vorlage" als (0, 0, 0, 0).
static func _wahl(a: Dictionary, feld: String) -> Vector4:
	var palette: Array = PALETTEN[feld]
	if int(a[feld]) >= palette.size():
		return Vector4.ZERO
	var c := farbe(palette, int(a[feld]))
	return Vector4(c.r, c.g, c.b, 1.0)


static func _faerbe(modell: Node3D, eintrag: Dictionary, wahl: Dictionary) -> void:
	var a := wahl.duplicate()
	if not eintrag["haar_faerbbar"]:
		a["haar"] = ORIGINAL
	var mittel: Dictionary = eintrag["mittel"]
	var vorlage: Array = eintrag["haut"]
	for mi: MeshInstance3D in modell.find_children("*", "MeshInstance3D", true, false):  # text-ok: Klassenname
		for i in mi.mesh.get_surface_count():
			var alt := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var name := alt.resource_name
			var m := ShaderMaterial.new()
			if name.ends_with("opacity"):
				m.shader = HAAR_SHADER
				m.set_shader_parameter("farbe", _wahl(a, "haar"))
				m.set_shader_parameter("maske", load(ORDNER + str(eintrag["datei"]) + "_haar.png"))
				m.set_shader_parameter("mittel", float(mittel["haar"]))
				m.set_shader_parameter("nur_wimpern", 1.0 if not eintrag["straehnen"] and a["haar"] < ORIGINAL else 0.0)
			else:
				var kopf := name.ends_with("head")
				m.shader = SHADER
				m.set_shader_parameter("normale", alt.normal_texture)
				m.set_shader_parameter("maske", load(ORDNER + str(eintrag["datei"]) + ("_kopf.png" if kopf else "_koerper.png")))
				m.set_shader_parameter("haut", _wahl(a, "haut"))
				m.set_shader_parameter("haut_vorlage", Vector3(float(vorlage[0]), float(vorlage[1]), float(vorlage[2])))
				m.set_shader_parameter("farbe_r", _wahl(a, "haar" if kopf else "kleidung"))
				if not kopf:
					m.set_shader_parameter("farbe_g", _wahl(a, "hose"))
					m.set_shader_parameter("farbe_b", _wahl(a, "schuhe"))
				m.set_shader_parameter("mittel", Vector3(float(mittel["haar_kopf"]), 0.3, 0.3) if kopf
					else Vector3(float(mittel["oberteil"]), float(mittel["hose"]), float(mittel["schuhe"])))
			m.set_shader_parameter("bild", alt.albedo_texture)
			mi.set_surface_override_material(i, m)


## Scheitelhoehe der Vorlage aus dem Kopfknochen (Wurzel ohne Skalierung).
static func _hoehe(modell: Node3D) -> float:
	var skelett := modell.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D  # text-ok: Klassenname
	var lage := skelett.get_bone_global_rest(skelett.find_bone("Bip01 Head"))  # text-ok: Knochenname
	var k: Node = skelett
	while k != modell:
		lage = (k as Node3D).transform * lage
		k = k.get_parent()
	return lage.origin.y + KOPF_UEBER_KNOCHEN_M


## aussehen: siehe vollstaendig(). Blickrichtung +Z, Fuesse auf y = 0.
static func baue(aussehen: Dictionary, anrede: String = "keine") -> Node3D:
	var a := vollstaendig(aussehen, anrede)
	var eintrag: Dictionary = figuren()[a["figur"]]
	var wurzel := Node3D.new()
	wurzel.name = "Spielfigur"
	var modell: Node3D = (load(ORDNER + str(eintrag["datei"]) + ".glb") as PackedScene).instantiate()
	modell.name = "Modell"  # text-ok: Knotenname
	wurzel.add_child(modell)
	_faerbe(modell, eintrag, a)
	var s := float(a["groesse"]) / 100.0 / _hoehe(modell)
	var breit := STATUR[a["statur"]]
	modell.scale = Vector3(s * breit, s, s * breit)
	var spieler := modell.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer  # text-ok: Klassenname
	for n in ["parado", "andar", "correr"]:  # text-ok: Namen der Clips in der Datei
		spieler.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	spieler.play("parado")  # text-ok: Name des Clips in der Datei
	wurzel.set_meta("spieler", spieler)
	return wurzel


## Clip und Abspieltempo passend zur Geschwindigkeit in m/s.
static func clip_zu(tempo: float) -> Array:
	if tempo < 0.15:
		return ["parado", 1.0]  # text-ok: Name des Clips
	if tempo < 3.0:
		return ["andar", clampf(tempo / GEH_TEMPO, 0.5, 1.6)]  # text-ok: Name des Clips
	return ["correr", clampf(tempo / LAUF_TEMPO, 0.8, 1.5)]  # text-ok: Name des Clips


static func bewege(figur: Node3D, tempo: float) -> void:
	var spieler := figur.get_meta("spieler") as AnimationPlayer
	var c := clip_zu(tempo)
	if spieler.assigned_animation != c[0]:
		spieler.play(c[0], 0.2)
	spieler.speed_scale = c[1]
