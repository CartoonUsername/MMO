class_name Texturen
extends RefCounted
## PBR-Materialien am Hof (AP120, Vorschlag Claude): laedt die CC0-Texturen aus godot/daten/materialien.json und baut
## daraus geteilte Materialien. Importierte Texturen (Editor, Export) werden direkt geladen; fehlt der Import (frischer
## Klon ohne .godot), wird das JPG selbst gelesen. Fehlt die Datei ganz, liefert satz() {} und der Aufrufer baut wie vorher.

const PFAD_DATEN := "res://daten/materialien.json"
static var _daten := {}
static var _cache := {}
static var _wand_cache := {}
static var _stapel := {}
static var aus := false  ## Schalter fuer Vergleichsbilder (--ohne-texturen)


static func daten() -> Dictionary:
	if _daten.is_empty() and FileAccess.file_exists(PFAD_DATEN):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PFAD_DATEN))
		if j is Dictionary:
			_daten = j
	return _daten


static func textur(pfad: String) -> Texture2D:
	if _cache.has(pfad):
		return _cache[pfad]
	var t: Texture2D = null
	if ResourceLoader.exists(pfad):
		t = load(pfad) as Texture2D
	elif FileAccess.file_exists(pfad):
		var bild := Image.load_from_file(pfad)
		if bild != null and not bild.is_empty():
			bild.generate_mipmaps()
			t = ImageTexture.create_from_image(bild)
	_cache[pfad] = t
	return t


## {farbe, normal, rau, metall?, mass, helligkeit, ...} oder {} wenn die Texturen fehlen
static func satz(name: String) -> Dictionary:
	if aus:
		return {}
	var d: Dictionary = daten().get(name, {})
	if d.is_empty():
		return {}
	var ordner := String(d["ordner"])
	var farbe := textur(ordner.path_join("albedo.jpg"))
	var normal := textur(ordner.path_join("normal.jpg"))
	var rau := textur(ordner.path_join("rau.jpg"))
	if farbe == null or normal == null or rau == null:
		return {}
	var s := d.duplicate()
	s["farbe"] = farbe
	s["normal"] = normal
	s["rau"] = rau
	return s


## AP157/AP158 (V76, V77): Satz "a" (Texturen des Inhabers), "b" (Auswahl Claude) oder "beide" gemischt; fuer
## Vergleichsbilder ueberschreibbar mit --satz a|b|beide hinter "--".
static func welt_variante() -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--satz")
	if i >= 0 and i + 1 < args.size():
		return args[i + 1]
	return str(daten().get("welt_variante", "beide"))


## Satz einer Art; bei "beide" entscheidet wahl (gerade = a, ungerade = b), wer wo welchen bekommt.
static func welt(art: String, wahl: int = 0) -> Dictionary:
	var v := welt_variante()
	if v == "beide":
		v = "b" if wahl % 2 == 1 else "a"
	return satz("welt_%s_%s" % [v, art])


## AP158: je Kartenart ein Texturstapel, Ebenen erst Satz wahl 0, dann wahl 1 in der Reihenfolge von arten; so
## braucht ein Shader nur drei Texturplaetze fuer beide Saetze. {} wenn eine Textur fehlt.
static func welt_stapel(arten: Array) -> Dictionary:
	var schluessel := welt_variante() + str(arten) + str(aus)
	if _stapel.has(schluessel):
		return _stapel[schluessel]
	var saetze: Array = []
	for wahl in 2:
		for art: String in arten:
			var s := welt(art, wahl)
			if s.is_empty():
				return {}
			saetze.append(s)
	var fertig := {"mass_a": [], "mass_b": []}
	for i in saetze.size():
		fertig["mass_a" if i < arten.size() else "mass_b"].append(float(saetze[i]["mass_m"]))
	for teil in ["farbe", "normal", "rau"]:
		var bilder: Array[Image] = []
		for s: Dictionary in saetze:
			var bild := (s[teil] as Texture2D).get_image()
			if bild == null or bild.is_empty():
				return {}
			bilder.append(bild)
		var stapel := Texture2DArray.new()
		if stapel.create_from_images(_angleichen(bilder)) != OK:
			return {}
		fertig[teil] = stapel
	_stapel[schluessel] = fertig
	return fertig


## Ein Stapel verlangt gleiche Groesse, Format und Mip-Stufen; weichen Bilder ab, werden alle auf RGBA8 gebracht.
static func _angleichen(bilder: Array[Image]) -> Array[Image]:
	var erstes := bilder[0]
	if bilder.all(func(b: Image) -> bool: return b.get_size() == erstes.get_size() and b.get_format() == erstes.get_format() and b.has_mipmaps() == erstes.has_mipmaps()):
		return bilder
	for b in bilder:
		if b.is_compressed():
			b.decompress()
		b.clear_mipmaps()
		b.convert(Image.FORMAT_RGBA8)
		if b.get_size() != erstes.get_size():
			b.resize(erstes.get_width(), erstes.get_height(), Image.INTERPOLATE_LANCZOS)
		b.generate_mipmaps()
	return bilder


## Linearer Farbfaktor, der die mittlere Texturfarbe (sRGB-Helligkeit h) auf die Zielfarbe (sRGB) bringt
static func toenung(ziel: Color, h: float) -> Vector3:
	var z := ziel.srgb_to_linear()
	var m := Color(h, h, h).srgb_to_linear().r
	return Vector3(z.r / m, z.g / m, z.b / m)


## Geteiltes Wandmaterial (Putz, Blech, Tor) in Weltlage triplanar; gleiche Farbe = gleiches Material
static func wand(name: String, farbe: Color) -> StandardMaterial3D:
	var schluessel := name + farbe.to_html()
	if _wand_cache.has(schluessel):
		return _wand_cache[schluessel]
	var s := satz(name)
	if s.is_empty():
		return null
	var m := StandardMaterial3D.new()
	var h := float(s["helligkeit"])
	var tn := toenung(farbe, h)
	m.albedo_color = Color(minf(tn.x, 4.0), minf(tn.y, 4.0), minf(tn.z, 4.0)).linear_to_srgb()
	m.albedo_texture = s["farbe"]
	m.normal_enabled = true
	m.normal_texture = s["normal"]
	m.roughness_texture = s["rau"]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	var rb: Array = s["rau_bereich"]
	m.roughness = float(rb[1])
	m.metallic = float(s.get("metall", 0.0))
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	var k := 1.0 / float(s["mass_m"])
	m.uv1_scale = Vector3(k, k, k)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_wand_cache[schluessel] = m
	return m
