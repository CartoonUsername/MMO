class_name AusbauFenster
extends FensterBasis
## Ausbau des Hofs (AP27, K10): oben die Lage (Grundstueck, freie Flaeche, Stellplaetze, Hebebuehnen,
## Kundenstrom, laufende Baustellen), links der Grundriss mit Gebautem, Baustellen und freier Flaeche, rechts
## die Ausbaustufen nach Gruppen mit Kosten, Bauzeit, Wirkung und dem Grund, wenn es noch nicht geht.
## Gebaut wird ueber den Kernbefehl "ausbauen"; die Spielszene speichert und zeichnet neu.

const GRUPPEN := ["flaeche", "schild", "werkstatt", "aufbereitung", "lager", "buero", "schauraum", "sozial", "standort"]
const FARBE_FERTIG := Color(0.42, 0.62, 0.86)
const FARBE_BAU := Color(0.95, 0.72, 0.20)
const FARBE_FREI := Color(0.20, 0.23, 0.27)

var gruppe := "flaeche"


func _init() -> void:
	breite = 1180.0
	hoehe = 660.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func _daten() -> Dictionary:
	var d := {}
	for s in Daten.k("betrieb").get("ausbaustufen", []):
		d[s["id"]] = s
	return d


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.ausbau_ansicht()
	inhalt.add_child(label(T.t("ausbau.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("ausbau.lage.zeile", {"grundstueck": a["grundstueck_qm"], "frei": a["freie_flaeche_qm"],
		"stellplaetze": a["stellplaetze"], "hebebuehnen": a["hebebuehnen"], "kundenstrom": a["kundenstrom_prozent"]}), 15))
	var daten := _daten()
	for b in a["baustellen"]:
		inhalt.add_child(label(T.tn("hof.baustelle.zeile", int(b["rest_tage"]), {"stufe": _name(daten, b["stufe"])}),
			14, WARNUNG))
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 18)
	inhalt.add_child(spalten)
	var plan := Grundriss.new()
	plan.ausbau = spiel.ausbau
	plan.custom_minimum_size = Vector2(430, 430)
	spalten.add_child(plan)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.add_theme_constant_override("separation", 6)
	spalten.add_child(rechts)
	var reiter := HFlowContainer.new()
	rechts.add_child(reiter)
	for g in GRUPPEN:
		var k := knopf(reiter, T.t(_schluessel_gruppe(g)), func(): gruppe = g; zeichne())
		k.toggle_mode = true
		k.button_pressed = g == gruppe
	for id in KernAusbauDaten.REIHENFOLGE:
		var d: Dictionary = daten.get(id, {})
		if d.get("gruppe", "") != gruppe or id == "start_geerbter_hof":
			continue
		var status: String = a["stufen"][id]
		var kasten := VBoxContainer.new()
		rechts.add_child(kasten)
		var z := zeile(kasten)
		var farbe := GUT if status == "fertig" else (WARNUNG if status == "im_bau" else TEXT)
		z.add_child(label(_name(daten, id), 15, farbe, false))
		z.add_child(label(T.tn("ausbau.kosten_dauer.zeile", int(d["dauer_tage"]), {"kosten": T.eur(int(d["kosten_eur"]) * 100)}),
			13, TEXT_LEISE, false))
		if status == "moeglich":
			befehl_knopf(z, T.t("ausbau.bauen.knopf"), {"art": "ausbauen", "stufe": id})
		else:
			z.add_child(label(T.t(_schluessel_status(status)), 13, farbe, false))
		kasten.add_child(label(str(d.get("sichtbare_veraenderung", "")) if T.sprache == "de" else "", 12, TEXT_LEISE))
		var wirkung := _wirkung_text(d)
		if wirkung != "":
			kasten.add_child(label(wirkung, 12, AKZENT))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)


func _name(daten: Dictionary, id: String) -> String:
	return str(daten.get(id, {}).get("name_" + T.sprache, id))


static func _schluessel_gruppe(g: String) -> String:
	return "ausbau.gruppe_%s.option" % g


static func _schluessel_status(s: String) -> String:
	return "ausbau.status_%s.zeile" % s


func _wirkung_text(d: Dictionary) -> String:
	var w: Dictionary = d.get("wirkung", {})
	var teile: Array = []
	if int(w.get("stellplaetze", 0)) != 0:
		teile.append(T.t("ausbau.wirkung_stellplaetze.zeile", {"anzahl": int(w["stellplaetze"])}))
	if int(w.get("hebebuehnen", 0)) != 0:
		teile.append(T.t("ausbau.wirkung_hebebuehnen.zeile", {"anzahl": int(w["hebebuehnen"])}))
	if int(w.get("kundenstrom_prozent", 0)) != 0:
		teile.append(T.t("ausbau.wirkung_kundenstrom.zeile", {"wert": int(w["kundenstrom_prozent"])}))
	if int(w.get("grundstueck_qm", 0)) != 0:
		teile.append(T.t("ausbau.wirkung_grundstueck.zeile", {"wert": int(w["grundstueck_qm"])}))
	return "  ·  ".join(teile)


## Der Grundriss: Grundstueck (und Nachbarflaeche), Reihen und Gebaeude aus hof.json und den Zusatzbauteilen,
## gefaerbt nach fertig, im Bau oder noch frei. Gleiche Zuordnung wie der HofBauer in 3D.
class Grundriss extends Control:
	var ausbau: Dictionary = {}

	func _zustand(stufe: String) -> String:
		if stufe == "" or stufe in ausbau.get("fertig", []):
			return "fertig"
		for b in ausbau.get("baustellen", []):
			if b["stufe"] == stufe:
				return "bau"
		return ""

	func _farbe(z: String) -> Color:
		return AusbauFenster.FARBE_FERTIG if z == "fertig" else (AusbauFenster.FARBE_BAU if z == "bau" else Color(0.30, 0.33, 0.38, 0.35))

	var _o := Vector2(4, 4)
	var _m := 1.0

	func _rechteck(x: float, z: float, b: float, t: float, f: Color, rand: bool = false) -> void:
		draw_rect(Rect2(_o + Vector2(x, z) * _m, Vector2(b, t) * _m), f, not rand, 1.0 if rand else -1.0)

	func _draw() -> void:
		var hof: Dictionary = Daten.hof
		var g: Dictionary = hof["grundstueck"]
		var breite := float(g["breite"])
		var tiefe := float(g["tiefe"]) + HofBauer.NACHBAR_TIEFE
		_m = minf(size.x / breite, size.y / tiefe) * 0.96
		_rechteck(0.0, 0.0, breite, float(g["tiefe"]), AusbauFenster.FARBE_FREI)
		var nachbar := _zustand("nachbargrundstueck_gekauft")
		_rechteck(0.0, float(g["tiefe"]), breite, HofBauer.NACHBAR_TIEFE,
			AusbauFenster.FARBE_FREI if nachbar == "fertig" else (AusbauFenster.FARBE_BAU.darkened(0.5) if nachbar == "bau" else Color(0.12, 0.13, 0.15)))
		for r in hof["reihen"]:
			var typ: Dictionary = hof["stellplatz_typen"][r["typ"]]
			var pb := float(typ["breite"])
			var pl := float(typ["laenge"])
			var u: Array = r["ursprung"]
			var richtung := Vector2(float(r["richtung"][0]), float(r["richtung"][2]))
			for i in int(r["anzahl"]):
				var stufe := ""
				for bereich in HofBauer.REIHEN_STUFEN.get(r["id"], []):
					if i >= int(bereich[1]) and i < int(bereich[2]):
						stufe = bereich[0]
				var start := Vector2(float(u[0]), float(u[2])) + richtung * pb * i
				var groesse := Vector2(pb, pl) if richtung.x != 0.0 else Vector2(pl, pb)
				var ecke := start if richtung.x != 0.0 else start - Vector2(pl, 0)  # wie HofBauer: Platz liegt quer zur Reihe
				_rechteck(ecke.x, ecke.y, groesse.x - 0.2, groesse.y - 0.2, _farbe(_zustand(stufe)))
		for geb in hof["gebaeude"]:
			var p: Array = geb["position"]
			_rechteck(float(p[0]), float(p[2]), float(geb["breite"]), float(geb["tiefe"]),
				_farbe(_zustand(str(HofBauer.TEIL_STUFE.get("gebaeude:" + str(geb["id"]), "")))))
		for id in HofBauer.ZUSATZ:
			var d: Dictionary = HofBauer.ZUSATZ[id]
			var z := _zustand(d["stufe"])
			if d["art"] == "gebaeude":
				_rechteck(float(d["pos"][0]), float(d["pos"][1]), float(d["groesse"][0]), float(d["groesse"][1]), _farbe(z))
			else:
				var lang := 2.6 * int(d["anzahl"])
				var quer: bool = int(d["richtung"][0]) == 0
				_rechteck(float(d["pos"][0]) - (5.5 if quer else 0.0), float(d["pos"][1]), 5.5 if quer else lang,
					lang if quer else 5.5, _farbe(z))
		_rechteck(0.0, 0.0, breite, float(g["tiefe"]), Color(0.9, 0.9, 0.9), true)
