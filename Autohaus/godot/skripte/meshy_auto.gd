class_name MeshyAuto
extends RefCounted
## AP129e (V38, Vorschlag Claude, autorisiert): Meshy-Autos fuer Verkehr und parkende Wagen der Welt (nicht fuer die Hof-Bestandsautos:
## dort zeigen gebaute Modelle Rost, Dellen und Lack je Baugruppe, AP113/AP114). Das Teil wird in die Masse des Bauplans eingepasst
## (Laenge, Breite, Hoehe), die Front zeigt nach -Z wie bei FahrzeugModell. Ohne Datei bleibt das gebaute Modell.

const ID_JE_TYP := {
	"kleinstwagen": ["auto_kleinwagen"], "kleinwagen": ["auto_kleinwagen"], "kompaktklasse": ["auto_kompakt"],
	"mittelklasse": ["auto_limousine", "auto_kombi"], "obere_mittelklasse": ["auto_limousine", "auto_kombi"],
	"oberklasse": ["auto_limousine"], "luxuslimousine": ["auto_limousine"], "suv_gelaendewagen": ["auto_suv"],
	"transporter": ["auto_transporter"], "grossraumvan": ["auto_transporter"], "pickup": ["auto_pickup"],
	"cabrio_roadster": ["auto_cabrio"], "sportwagen_coupe": ["auto_sportwagen"], "supersportler": ["auto_sportwagen"],
	"hypercar": ["auto_sportwagen"]}
const DREHUNG := 180.0  ## Grad um die Hochachse, damit die Front nach -Z zeigt (Meshy liefert die Front nach +Z)
static var _cache: Dictionary = {}


## Datei fuer einen Grundtyp; w in 0..1 waehlt unter mehreren; leer, wenn es keine gibt oder die Datei fehlt.
static func id_fuer(basis: String, w: float) -> String:
	var liste: Array = ID_JE_TYP.get(basis, [])
	if liste.is_empty():
		return ""
	var id: String = liste[int(w * liste.size()) % liste.size()]
	return id if ResourceLoader.exists(MeshyForm.ORDNER + id + ".glb") else ""


## Knoten mit dem eingepassten Auto; farbe tont den Lack (0.4 zu Weiss gemischt), sicht > 0 setzt die Sichtweite.
static func knoten(id: String, plan: Dictionary, farbe: Color, sicht: float = 0.0) -> Node3D:
	var b := float(plan["breite"])
	var h := float(plan["hoehe"])
	var l := float(plan["laenge"])
	var schluessel := "%s|%.2f|%.2f|%.2f|%s" % [id, b, h, l, farbe.to_html(false)]
	if not _cache.has(schluessel):
		var kiste := BoxMesh.new()
		kiste.size = Vector3(b, h, l)
		var m := MeshyForm.passend(id, kiste, "kiste", DREHUNG)
		if m != null:
			var ton := Color.WHITE.lerp(farbe, 0.4)
			for s in m.get_surface_count():
				var mat := m.surface_get_material(s)
				if mat is BaseMaterial3D:
					var neu := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					neu.albedo_color = ton
					m.surface_set_material(s, neu)
		_cache[schluessel] = m
	var mesh: Mesh = _cache[schluessel]
	if mesh == null:
		return null
	var wurzel := Node3D.new()
	var mi := MeshInstance3D.new()  # text-ok: Klassenname
	mi.mesh = mesh
	mi.position = Vector3(0, h * 0.5, 0)
	if sicht > 0.0:
		mi.visibility_range_end = sicht
	wurzel.add_child(mi)
	return wurzel
