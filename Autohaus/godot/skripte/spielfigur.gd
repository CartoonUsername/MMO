class_name Spielfigur
extends RefCounted
## Die Spielfigur als einfaches 3D-Modell (AP20): Beine, Rumpf mit Jacke, Arme, Kopf, Haar. Nur Darstellung;
## die Farben kommen aus dem Charakter (Index je Palette, gleich im Kern gespeichert).

const HAUT := [Color(0.98, 0.84, 0.72), Color(0.93, 0.76, 0.62), Color(0.82, 0.62, 0.46), Color(0.66, 0.46, 0.32),
	Color(0.48, 0.32, 0.22), Color(0.33, 0.22, 0.15)]
const HAAR := [Color(0.08, 0.07, 0.06), Color(0.30, 0.19, 0.11), Color(0.55, 0.37, 0.20), Color(0.83, 0.69, 0.44),
	Color(0.60, 0.22, 0.10), Color(0.70, 0.70, 0.72), Color(0.92, 0.92, 0.90), Color(0.20, 0.25, 0.55)]
const KLEIDUNG := [Color(0.16, 0.22, 0.38), Color(0.55, 0.14, 0.12), Color(0.22, 0.38, 0.24), Color(0.18, 0.18, 0.20),
	Color(0.78, 0.62, 0.20), Color(0.86, 0.86, 0.84), Color(0.42, 0.28, 0.18), Color(0.20, 0.50, 0.62)]


static func farbe(palette: Array, index: int) -> Color:
	return palette[clampi(index, 0, palette.size() - 1)]


static func _teil(mesh: Mesh, pos: Vector3, farbe_: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = farbe_
	mat.roughness = 0.8
	m.material_override = mat
	return m


static func _kasten(groesse: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = groesse
	return b


static func _kugel(r: float) -> SphereMesh:
	var k := SphereMesh.new()
	k.radius = r
	k.height = r * 2.0
	k.radial_segments = 12
	k.rings = 6
	return k


## Gesicht (AP23): Augen mit Pupillen, Brauen in Haarfarbe, Nase, Mund, Ohren. Kopfmitte y = 1,66, Blick +Z.
static func _gesicht(wurzel: Node3D, haut: Color, haar: Color) -> void:
	var dunkel := Color(0.08, 0.07, 0.07)
	for seite in [-1.0, 1.0]:
		wurzel.add_child(_teil(_kugel(0.021), Vector3(seite * 0.042, 1.675, 0.098), Color(0.96, 0.96, 0.94)))
		wurzel.add_child(_teil(_kugel(0.011), Vector3(seite * 0.042, 1.675, 0.116), dunkel))
		wurzel.add_child(_teil(_kasten(Vector3(0.048, 0.012, 0.014)), Vector3(seite * 0.043, 1.704, 0.108), haar.darkened(0.2)))
		wurzel.add_child(_teil(_kugel(0.026), Vector3(seite * 0.118, 1.66, 0.0), haut.darkened(0.06)))
	wurzel.add_child(_teil(_kasten(Vector3(0.024, 0.045, 0.03)), Vector3(0, 1.648, 0.118), haut.darkened(0.12)))
	wurzel.add_child(_teil(_kasten(Vector3(0.052, 0.012, 0.012)), Vector3(0, 1.612, 0.108), Color(0.55, 0.22, 0.2)))


## aussehen: {"haut", "haar", "kleidung"} (Indizes). Blickrichtung +Z, Fuesse auf y = 0, rund 1,78 m.
static func baue(aussehen: Dictionary) -> Node3D:
	var wurzel := Node3D.new()
	wurzel.name = "Spielfigur"
	var haut := farbe(HAUT, int(aussehen.get("haut", 1)))
	var haar := farbe(HAAR, int(aussehen.get("haar", 1)))
	var jacke := farbe(KLEIDUNG, int(aussehen.get("kleidung", 0)))
	var hose := Color(0.14, 0.15, 0.18)
	# Beine und Arme haengen an Gelenken (Huefte 0,82 m, Schulter 1,44 m), damit sie beim Gehen schwingen (AP25)
	for seite in [-1.0, 1.0]:
		var bein := Node3D.new()
		bein.name = "Bein_L" if seite > 0.0 else "Bein_R"
		bein.position = Vector3(seite * 0.11, 0.82, 0)
		bein.add_child(_teil(_kasten(Vector3(0.16, 0.82, 0.18)), Vector3(0, -0.41, 0), hose))
		bein.add_child(_teil(_kasten(Vector3(0.17, 0.08, 0.28)), Vector3(0, -0.78, 0.05), Color(0.10, 0.08, 0.07)))
		wurzel.add_child(bein)
		var arm := Node3D.new()
		arm.name = "Arm_L" if seite > 0.0 else "Arm_R"
		arm.position = Vector3(seite * 0.30, 1.44, 0)
		arm.add_child(_teil(_kasten(Vector3(0.12, 0.62, 0.14)), Vector3(0, -0.31, 0), jacke))
		arm.add_child(_teil(_kasten(Vector3(0.10, 0.10, 0.10)), Vector3(0, -0.67, 0), haut))
		wurzel.add_child(arm)
	wurzel.add_child(_teil(_kasten(Vector3(0.46, 0.66, 0.26)), Vector3(0, 1.15, 0), jacke))
	wurzel.add_child(_teil(_kasten(Vector3(0.12, 0.08, 0.12)), Vector3(0, 1.52, 0), haut))
	var kopf := SphereMesh.new()
	kopf.radius = 0.12
	kopf.height = 0.27
	kopf.radial_segments = 16  # AP131
	kopf.rings = 8
	wurzel.add_child(_teil(kopf, Vector3(0, 1.66, 0), haut))
	_gesicht(wurzel, haut, haar)
	var schopf := SphereMesh.new()
	schopf.radius = 0.127
	schopf.height = 0.17
	schopf.is_hemisphere = true
	schopf.radial_segments = 16  # AP131
	schopf.rings = 4
	wurzel.add_child(_teil(schopf, Vector3(0, 1.718, -0.012), haar))
	wurzel.add_child(_teil(_kugel(0.123), Vector3(0, 1.672, -0.03), haar))  # Hinterkopf
	return wurzel


## Geh-Animation: phase laeuft mit der Strecke, staerke 0 (steht) bis 1 (rennt).
static func bewege(figur: Node3D, phase: float, staerke: float) -> void:
	var w := sin(phase) * 0.65 * staerke
	for n in [["Bein_L", w], ["Bein_R", -w], ["Arm_L", -w * 0.8], ["Arm_R", w * 0.8]]:  # text-ok: Knotennamen
		var k := figur.get_node_or_null(n[0])
		if k != null:
			(k as Node3D).rotation.x = n[1]
