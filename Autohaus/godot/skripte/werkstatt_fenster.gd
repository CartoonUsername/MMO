class_name WerkstattFenster
extends FensterBasis
## Werkstatt und Auftragszettel (03 Abschnitt 4.5): A Kopf, B Brett der laufenden Auftraege ueber sieben
## Markttage, C Auftragszettel mit Kosten und Dauer VOR der Entscheidung und Teilequalitaet, D Rueckmeldungen.
## Kosten kommen aus KernSpiel.werkstatt_angebot. Hebebuehnen und Personal folgen mit K10 (M3).

var fahrzeug := ""
var bauteil := ""
var qualitaet := "standard"


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary, fid: String = "") -> void:
	fahrzeug = fid
	bauteil = ""
	qualitaet = "standard"
	zeige(p_spiel, p_kanon)


func _name(fid: String) -> String:
	var p: Variant = KernSpiel._suche(spiel.bestand, fid)
	return fahrzeug_text(p["fahrzeug"]) if p != null else fid


func zeichne() -> void:
	leeren(inhalt)
	var satz := float(spiel.modell["reparatur"]["stundensatz_eur"]["eigene_werkstatt"])
	# A
	var kopf := zeile()
	kopf.add_child(label(T.t("werkstatt.auftraege.titel").to_upper(), 15, AKZENT, false))
	kopf.add_child(label(T.tn("werkstatt.auftraege_offen.zeile", spiel.werkstatt.size()), 14, TEXT_LEISE, false))
	var fuell := Control.new()
	fuell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(fuell)
	knopf(kopf, T.t("allgemein.schliessen.knopf"), schliesse)
	if not spiel.konfig.get("ausbau", false):  # mit der Bau-Engine gibt es Hebebuehnen, der Hinweis ist dann falsch
		inhalt.add_child(label(T.t("werkstatt.kapazitaet_folgt.hinweis"), 12, TEXT_LEISE))
	# B Brett: je Auftrag sieben Felder, gefuellt bis zur Fertigstellung
	inhalt.add_child(label(T.t("werkstatt.brett.titel").to_upper(), 12, TEXT_LEISE))
	if spiel.werkstatt.is_empty():
		inhalt.add_child(label(T.t("werkstatt.brett_leer.zeile"), 14, TEXT_LEISE))
	for w in spiel.werkstatt:
		var z := zeile()
		var rest := int(w["rest_markttage"])
		z.add_child(label("■".repeat(mini(7, rest)) + "□".repeat(maxi(0, 7 - rest)), 15, AKZENT, false))
		var q := "werkstatt.qualitaet_%s.option" % w.get("qualitaet", "standard")
		z.add_child(label(T.t("werkstatt.brett.zeile", {"fahrzeug": _name(w["fahrzeug"]), "bauteil": bauteil_name(w["bauteil"]),
			"qualitaet": T.t(q)}) + "  ·  " + T.tn("werkstatt.fertig_in.zeile", rest, {"tage": rest}), 14))
	inhalt.add_child(HSeparator.new())
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 24)
	inhalt.add_child(spalten)
	# C Auftragszettel
	var c := VBoxContainer.new()
	c.custom_minimum_size.x = 600
	spalten.add_child(c)
	var p: Variant = KernSpiel._suche(spiel.bestand, fahrzeug)
	if p == null:
		for kandidat in spiel.bestand:
			if _maengel(kandidat).size() > 0:
				fahrzeug = kandidat["id"]
				p = kandidat
				break
	if p == null:
		c.add_child(label(T.t("werkstatt.kein_mangel.zeile"), 14, TEXT_LEISE))
	else:
		c.add_child(label(T.t("werkstatt.zettel.titel", {"fahrzeug": _name(fahrzeug)}), 16, AKZENT))
		var maengel := _maengel(p)
		if maengel.is_empty():
			c.add_child(label(T.t("werkstatt.kein_mangel.zeile"), 14, TEXT_LEISE))
		else:
			if not bauteil in maengel:
				bauteil = maengel[0]
			for bt in maengel:
				var k := Button.new()
				k.toggle_mode = true
				k.button_pressed = bt == bauteil
				k.alignment = HORIZONTAL_ALIGNMENT_LEFT
				k.text = T.t("werkstatt.mangel.zeile", {"bauteil": bauteil_name(bt), "stufe": int(p["fahrzeug"]["zustand"][bt])})
				var b_id: String = bt
				k.pressed.connect(func(): bauteil = b_id; zeichne())
				c.add_child(k)
			c.add_child(label(T.t("werkstatt.qualitaetsstufe.beschriftung"), 13, TEXT_LEISE))
			var qz := zeile(c)
			for q in ["notloesung", "standard", "neuteil"]:
				var k := Button.new()
				k.toggle_mode = true
				k.button_pressed = q == qualitaet
				var qs := "werkstatt.qualitaet_%s.option" % q
				k.text = "  " + T.t(qs) + "  "
				var q_id: String = q
				k.pressed.connect(func(): qualitaet = q_id; zeichne())
				qz.add_child(k)
			var ang := spiel.werkstatt_angebot(fahrzeug, bauteil, qualitaet)
			var arbeit := KernKalkulation.cent(satz * int(ang["stunden"]))
			c.add_child(label(T.t("werkstatt.kosten_dauer.zeile", {"stunden": int(ang["stunden"]),
				"stundensatz": T.eur(KernKalkulation.cent(satz)), "teile": T.eur(maxi(0, int(ang["kosten_cent"]) - arbeit))}), 14))
			c.add_child(label(T.t("werkstatt.gesamt.zeile", {"betrag": T.eur(int(ang["kosten_cent"])),
				"stufe": int(ang["stufe_nachher"])}) + "  ·  " + T.tn("werkstatt.fertig_in.zeile", int(ang["markttage"]),
				{"tage": int(ang["markttage"])}), 15))
			if qualitaet == "notloesung":
				c.add_child(label(T.t("werkstatt.pfusch.warnung"), 13, SCHLECHT))
			var laeuft := spiel.werkstatt.any(func(w): return w["fahrzeug"] == fahrzeug and w["bauteil"] == bauteil)
			befehl_knopf(zeile(c), T.t("werkstatt.auftrag_erteilen.knopf"),
				{"art": "reparieren", "fahrzeug": fahrzeug, "bauteil": bauteil, "qualitaet": qualitaet}, not laeuft)
	# D Rueckmeldungen sammeln sich statt aufzuspringen
	var d := VBoxContainer.new()
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spalten.add_child(d)
	d.add_child(label(T.t("werkstatt.rueckmeldungen.titel").to_upper(), 12, TEXT_LEISE))
	var n := 0
	for i in range(spiel.protokoll.ereignisse.size() - 1, -1, -1):
		var e: Dictionary = spiel.protokoll.ereignisse[i]
		if e["id"] == "werkstattauftrag_abgeschlossen":
			var zeichen := "!  " if e["parameter"]["nacharbeit_noetig"] else "✓  "
			d.add_child(label(zeichen + T.t("werkstatt.fertig.meldung", {"fahrzeug": _name(str(e["parameter"]["fahrzeug"]))}), 13,
				WARNUNG if e["parameter"]["nacharbeit_noetig"] else GUT))
			n += 1
			if n >= 6:
				break


func _maengel(p: Dictionary) -> Array:
	var aus: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(p["fahrzeug"]["zustand"].get(bt, 2)) >= 3:
			aus.append(bt)
	return aus
