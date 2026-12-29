class_name FahrzeugZustand
extends RefCounted
## AP114 Zustand am Modell sichtbar (Kap. 05 Abschnitt 6; Vorschlag Claude 2026-12-03). Uebersetzt den Zustand
## eines Fahrzeugs aus dem Regelkern (Bauteilstufen 1 bis 5 aus K9, Alter, Standzeit, Aufbereitung) in Optikwerte
## fuer den Lackshader: Glanz, Schmutz, Kratzer, Rost, Ausbleichen, Dellen, Reifen. Zahlen in
## daten/zustand_optik.json. Nur Optik: der Regelkern sieht davon nichts.

## Bauteile mit Wirkung auf das Bild (K9: wirkung optik oder beides).
const OPTIK_BAUTEILE := ["lack", "karosserie", "reifen"]


static func _stufe(zustand: Dictionary, bauteil: String) -> String:
	return str(clampi(int(zustand.get(bauteil, 2)), 1, 5))


## Stuetzpunkte [x, y], linear dazwischen, an den Enden fest.
static func kurve(punkte: Array, x: float) -> float:
	if punkte.is_empty():
		return 0.0
	if x <= float(punkte[0][0]):
		return float(punkte[0][1])
	for i in range(1, punkte.size()):
		var a: Array = punkte[i - 1]
		var b: Array = punkte[i]
		if x <= float(b[0]):
			return lerpf(float(a[1]), float(b[1]), (x - float(a[0])) / maxf(0.0001, float(b[0]) - float(a[0])))
	return float(punkte[-1][1])


## Optikwerte aus dem Fahrzeug des Regelkerns. zustand: Bauteil -> Stufe 1..5; alter in Jahren; standzeit in
## Markttagen auf dem Hof; aufbereitung: zuletzt erledigter Umfang ("" = keine); saat waehlt Lage von Dellen und Rost.
static func optik(d: Dictionary, zustand: Dictionary, alter: float, standzeit: int = 0, aufbereitung: String = "",
		saat: int = 0) -> Dictionary:
	var sl := _stufe(zustand, "lack")
	var lack: Dictionary = d["lack"][sl]
	var kar: Dictionary = d["karosserie"][_stufe(zustand, "karosserie")]
	var rf: Dictionary = d["reifen"][_stufe(zustand, "reifen")]
	var st: Dictionary = d["standzeit_schmutz"]
	var schmutz := float(lack["schmutz"]) + minf(float(st["hoechstens"]), float(st["je_30_markttage"]) * maxf(0.0, standzeit) / 30.0)
	var glanz := float(lack["glanz"])
	var auf: Dictionary = d["aufbereitung"].get(aufbereitung, {})
	if not auf.is_empty():
		schmutz *= float(auf["schmutz_faktor"])
		glanz += float(auf["glanz_plus"])
	return {
		"schmutz": clampf(schmutz, 0.0, 1.0),
		"glanz": clampf(glanz, 0.0, 1.0),
		"kratzer": clampf(float(lack["kratzer"]), 0.0, 1.0),
		"bleiche": clampf(kurve(d["bleiche_nach_alter"]["punkte"], alter) + float(d["bleiche_je_lackstufe"][sl]), 0.0, 1.0),
		"rost": clampf(float(kar["rost"]) * kurve(d["rost_nach_alter"]["punkte"], alter), 0.0, 1.0),
		"dellen": clampi(int(kar["dellen"]), 0, 4),
		"reifen_abnutzung": clampf(float(rf["abgefahren"]), 0.0, 1.0),
		"platt": bool(rf.get("platt", false)),
		"saat": absi(saat) % 997,
	}


## Alle Bildbauteile in derselben Stufe (Beispielbestand des Hofs, parkende Autos, Verkehr).
static func aus_stufe(d: Dictionary, stufe: int, alter: float, saat: int = 0) -> Dictionary:
	var z := {}
	for bt in OPTIK_BAUTEILE:
		z[bt] = stufe
	return optik(d, z, alter, 0, "", saat)


## Stufe und Alter fuer Autos ohne Regelkern ("parkend" oder "verkehr") aus zwei Zufallswerten 0..1.
static func zufaellig(d: Dictionary, art: String, u_stufe: float, u_alter: float, saat: int) -> Dictionary:
	var cfg: Dictionary = d[art]
	var gewichte: Dictionary = cfg["stufen_gewichte"]
	var summe := 0.0
	for k in gewichte:
		summe += float(gewichte[k])
	var stufen: Array = gewichte.keys()
	stufen.sort()
	var stufe := int(stufen[-1])
	var lauf := 0.0
	for k in stufen:
		lauf += float(gewichte[k]) / summe
		if u_stufe < lauf:
			stufe = int(k)
			break
	var spanne: Array = cfg["alter_jahre"]
	return aus_stufe(d, stufe, lerpf(float(spanne[0]), float(spanne[1]), u_alter), saat)


## Optik fuer ein Fahrzeug aus dem Bestand des Regelkerns (Posten mit "fahrzeug").
static func fuer_posten(d: Dictionary, posten: Dictionary, markttag: int) -> Dictionary:
	var f: Dictionary = posten["fahrzeug"]
	var standzeit := markttag - int(posten.get("eingang_markttag", markttag))
	return optik(d, f.get("zustand", {}), float(f.get("alter_jahre", 5.0)), standzeit, str(f.get("aufbereitung", "")),
		hash(str(posten.get("id", ""))))


## Werte fuer FahrzeugModell.baue (Glanz, Schmutz, Reifen; Lackschichten setzt anwenden()).
static func baudaten(o: Dictionary) -> Dictionary:
	return {"schmutz": o["schmutz"], "glanz": o["glanz"], "reifen_abnutzung": o["reifen_abnutzung"],
		"platt": o["platt"], "saat": o["saat"]}


## Setzt die Lackschichten als Instanz-Werte an alle Teile mit Autolack unter knoten (gebacken oder nicht).
## basis_schmutz und basis_glanz: womit das Material gebaut wurde; die Differenz verschiebt Schmutz und Glanz
## je Instanz (fuer kopierte Vorbilder wie die parkenden Autos). Ohne Basis bleibt der Materialwert.
static func anwenden(knoten: Node, o: Dictionary, basis_schmutz: float = -1.0, basis_glanz: float = -1.0) -> int:
	var ds := 0.0 if basis_schmutz < 0.0 else float(o["schmutz"]) - basis_schmutz
	var dg := 0.0 if basis_glanz < 0.0 else float(o["glanz"]) - basis_glanz
	var abnutzung := Vector4(float(o["kratzer"]), float(o["rost"]), float(o["bleiche"]), float(o["dellen"]))
	var pflege := Vector4(ds, dg, float(o["saat"]), 0.0)
	return _setze(knoten, abnutzung, pflege)


static func _setze(knoten: Node, abnutzung: Vector4, pflege: Vector4) -> int:
	var n := 0
	if knoten is MeshInstance3D and _hat_lack(knoten as MeshInstance3D):
		(knoten as MeshInstance3D).set_instance_shader_parameter("abnutzung", abnutzung)
		(knoten as MeshInstance3D).set_instance_shader_parameter("pflege", pflege)
		n += 1
	for k in knoten.get_children():
		n += _setze(k, abnutzung, pflege)
	return n


static func _hat_lack(mi: MeshInstance3D) -> bool:
	if mi.mesh == null:
		return false
	if _ist_lack(mi.material_override):
		return true
	for s in mi.mesh.get_surface_count():
		if _ist_lack(mi.mesh.surface_get_material(s)):
			return true
	return false


static func _ist_lack(m: Material) -> bool:
	return m is ShaderMaterial and (m as ShaderMaterial).shader in [FahrzeugModell.LACK_SHADER, MeshyAuto.LACK_SHADER]


# ------------------------------------------------------------------ Laufzeit (Autoload Daten)
## Die Zustandsdaten, leer wenn sie fehlen (dann bleibt alles wie vor AP114).
static func daten() -> Dictionary:
	return Daten.k("zustand_optik")


## Bauplan und Optik fuer ein Fahrzeug des Regelkerns (eigener Bestand, Angebot, Probefahrt): [typ, optik].
## standzeit in Markttagen; ohne Zustandsdaten bleibt die Optik leer (Bild wie vor AP114).
static func bild(f: Dictionary, id: String, standzeit: int = 0) -> Array:
	var d := daten()
	if d.is_empty():
		return [Daten.fahrzeuge.get("typen", {}).get(str(f.get("segment", "")), {}), {}]
	var typ := FahrzeugFormen.fuer_fahrzeug(f, int(d["bezugsjahr"]))
	var o := optik(d, f.get("zustand", {}), float(f.get("alter_jahre", 5.0)), standzeit, str(f.get("aufbereitung", "")), hash(id))
	return [typ, o]
