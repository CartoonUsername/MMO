class_name BoerseFenster
extends FensterBasis
## Einkaufsboerse und Besichtigung (03 Abschnitte 4.1 und 4.2). Zwei Ansichten in einem Fenster:
## "liste" (A Kopf, B Angebote, C Anzeige im Wortlaut, D Grenzpreis, E ein Risiko, F Quelle, G drei Knoepfe) und
## "besichtigung" (A Fahrzeug, B neun Baugruppen, C Pruefschritte, D Hinweise, E naechste Stufe, F Schaetzung, G Kaufen).
## Alle Zahlen kommen aus dem Kern (angebot_info, Kalkulation); hier wird nichts gerechnet.

var ansicht := "liste"
var gewaehlt := ""
var gemerkt := {}           ## Angebot -> true; nur Merkzettel der Oberflaeche, keine Spielregel
var floskel_offen := ""     ## Floskel, deren Erklaerung gerade aufgeklappt ist


func _init() -> void:
	breite = 1200.0
	hoehe = 660.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary, angebot: String = "") -> void:
	ansicht = "liste"
	gewaehlt = angebot
	floskel_offen = ""
	zeige(p_spiel, p_kanon)


func zeichne() -> void:
	leeren(inhalt)
	if gewaehlt != "" and spiel.angebot_info(gewaehlt).is_empty():
		gewaehlt = ""      # gekauft, verworfen oder schon weg
		ansicht = "liste"
	if ansicht == "besichtigung" and gewaehlt != "":
		_besichtigung()
	else:
		_liste()


# ------------------------------------------------------------------ Liste (4.1)
func _liste() -> void:
	var kopf := zeile()
	kopf.add_child(label(T.t("boerse.uebersicht.titel"), 18, AKZENT, false))
	kopf.add_child(label(T.tn("boerse.angebote_heute.zeile", spiel.angebote.size()), 14, TEXT_LEISE, false))
	kopf.add_child(label("%s: %s" % [T.t("boerse.tagesbudget.beschriftung"), T.eur(spiel.kasse_cent)], 14, TEXT_LEISE, false))
	var schliessen := Control.new()
	schliessen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(schliessen)
	knopf(kopf, T.t("allgemein.schliessen.knopf"), schliesse)
	if spiel.angebote.is_empty():
		inhalt.add_child(label(T.t("boerse.leer.hinweis"), 15, TEXT_LEISE))
		return
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 16)
	inhalt.add_child(spalten)
	var links := VBoxContainer.new()
	links.custom_minimum_size.x = 430
	spalten.add_child(links)
	for a in spiel.angebote:
		var info := spiel.angebot_info(a["id"])
		var k := Button.new()
		k.alignment = HORIZONTAL_ALIGNMENT_LEFT
		k.toggle_mode = true
		k.button_pressed = a["id"] == gewaehlt
		k.text = ("★ " if gemerkt.has(a["id"]) else "") + T.t("boerse.listenzeile.zeile", {"quelle": quelle_name(info["quelle"]),
			"fahrzeug": fahrzeug_text(a["fahrzeug"]), "preis": T.eur(int(a["forderung_cent"]))})
		if a.has("pruefauftrag"):
			k.text += "  ·  " + T.t("boerse.in_pruefung.zeile")
		elif not (a.get("pruefstufen", []) as Array).is_empty():
			k.text += "  ·  " + T.t("boerse.pruefergebnis.zeile")
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # lange Zeilen umbrechen statt das Fenster zu verbreitern
		var aid: String = a["id"]
		k.pressed.connect(func(): gewaehlt = aid; floskel_offen = ""; zeichne())
		links.add_child(k)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.add_theme_constant_override("separation", 6)
	spalten.add_child(rechts)
	if gewaehlt == "":
		rechts.add_child(label(T.t("boerse.keine_auswahl.hinweis"), 15, TEXT_LEISE))
		return
	_detail(rechts, spiel.angebot_info(gewaehlt))


func _floskel(id: String) -> Dictionary:
	for f in spiel.inspektion.get("anzeigenfloskeln", []):
		if f["id"] == id:
			return f
	return {}


func _detail(box: VBoxContainer, info: Dictionary) -> void:
	var a: Dictionary = KernSpiel._suche(spiel.angebote, gewaehlt)
	box.add_theme_constant_override("separation", 12)
	UI.kopf(box, fahrzeug_titel(a["fahrzeug"]), fahrzeug_herkunft(a["fahrzeug"], quelle_name(info["quelle"])))
	_kacheln(box, info)
	# C Anzeige im Wortlaut als Karte; jede Floskel ist anklickbar und erklaert sich am Ort
	var anzeige := UI.karte(box, WARNUNG)
	anzeige.add_child(UI.abschnitt(T.t("boerse.anzeige.titel")))
	var floskeln := HFlowContainer.new()
	anzeige.add_child(floskeln)
	for fid in info["floskeln"]:
		var fl := _floskel(fid)
		var k := Button.new()
		k.flat = true
		k.text = "„%s“" % fl.get("text_" + T.sprache, fl.get("text_de", fid))
		k.add_theme_color_override("font_color", WARNUNG)
		k.add_theme_font_size_override("font_size", 16)
		var id: String = fid
		k.pressed.connect(func(): floskel_offen = "" if floskel_offen == id else id; zeichne())
		floskeln.add_child(k)
	if floskel_offen != "":
		var fl := _floskel(floskel_offen)
		anzeige.add_child(label(T.t("boerse.floskel_bedeutung.zeile", {"floskel": fl.get("text_" + T.sprache, ""),
			"bedeutung": fl.get("bedeutung_" + T.sprache, fl.get("bedeutung_de", ""))}), 13, TEXT))
	elif not (info["floskeln"] as Array).is_empty():
		anzeige.add_child(label(T.t("akte.anzeige.hinweis"), 12, TEXT_LEISE))
	# E genau ein sichtbares Risiko
	var r: Variant = info["risiko"]
	if r != null:
		var schluessel := "boerse.risiko_%s.zeile" % r["art"]  # hu, preis, fern: test_texte.gd
		if r["art"] == "hu" and int(r.get("monate", 0)) == 0:
			schluessel = "boerse.risiko_hu_abgelaufen.zeile"
		UI.karte(box, SCHLECHT).add_child(label(T.t(schluessel, {"monate": int(r.get("monate", 0))}), 14, TEXT))
	# F Wegzeit und Pruefmoeglichkeit
	var moeglich := stufe_name("sichtpruefung")
	if spiel.konfig.get("pruefstufen_getrennt", false) and not info["quelle"] in KernSpiel.OHNE_PROBEFAHRT:
		moeglich += ", " + stufe_name("probefahrt")
	box.add_child(label(T.t("boerse.entfernung.zeile", {"minuten": int(info["wegzeit_minuten"])}) + ". " +
		T.t("boerse.pruefbar.zeile", {"stufen": moeglich}), 13, TEXT_LEISE))
	# G drei Knoepfe, die Besichtigung vorn
	var g := zeile(box)
	var aid := gewaehlt
	var hin := knopf(g, T.t("boerse.besichtigen.knopf"), func(): ansicht = "besichtigung"; zeichne())
	hin.add_theme_font_size_override("font_size", 17)
	knopf(g, T.t("boerse.gemerkt.zeile") if gemerkt.has(aid) else T.t("boerse.merken.knopf"),
		func(): gemerkt[aid] = true; zeichne(), not gemerkt.has(aid))
	befehl_knopf(g, T.t("boerse.ablehnen.knopf"), {"art": "ablehnen", "angebot": aid})


## Drei Kennzahlen der Akte: Forderung, Marktwert, hoechster sinnvoller Einkaufspreis (gruen, wenn die Forderung
## darunter liegt). Alle Werte aus angebot_info.
func _kacheln(box: Control, info: Dictionary) -> void:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 10)
	box.add_child(z)
	var passt := int(info["forderung_cent"]) <= int(info["grenze_cent"])
	UI.kachel(z, T.eur(int(info["forderung_cent"])), T.t("akte.forderung.beschriftung"))
	UI.kachel(z, T.eur(int(info["marktwert_cent"])), T.t("akte.marktwert.beschriftung"), TEXT_LEISE)
	UI.kachel(z, T.eur(maxi(0, int(info["grenze_cent"]))), T.t("akte.grenzpreis.beschriftung"), GUT if passt else SCHLECHT)


# ------------------------------------------------------------------ Besichtigung (4.2)
## AP22: Ansehen, Probe fahren und Kaufen gehen erst vor Ort. Ohne Besuch: Onlineauktion und Import (nur
## Fotos), Inzahlungnahme (das Auto steht schon auf dem Hof).
const OHNE_BESUCH := ["onlineauktion", "import", "inzahlungnahme"]
var _vor_ort := true


static func vor_ort(a: Dictionary) -> bool:
	return a.get("besucht", false) or a["fahrzeug"]["einkaufsquelle"] in OHNE_BESUCH


func _besichtigung() -> void:
	var a: Dictionary = KernSpiel._suche(spiel.angebote, gewaehlt)
	var info := spiel.angebot_info(gewaehlt)
	var f: Dictionary = a["fahrzeug"]
	_vor_ort = vor_ort(a)
	inhalt.add_theme_constant_override("separation", 12)
	# A Kopf der Akte mit Kennzahlen
	var kopfzeile := HBoxContainer.new()
	kopfzeile.add_theme_constant_override("separation", 16)
	inhalt.add_child(kopfzeile)
	var name_box := VBoxContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopfzeile.add_child(name_box)
	UI.kopf(name_box, fahrzeug_titel(f), fahrzeug_herkunft(f, quelle_name(info["quelle"])))
	_kacheln(kopfzeile, info)
	if not _vor_ort:
		var hin := UI.karte(inhalt, WARNUNG)
		var z := zeile(hin)
		z.add_child(label(T.t("besichtigung.nicht_vor_ort.zeile"), 14, TEXT))
		befehl_knopf(z, T.t("besichtigung.hinfahren.knopf"), {"art": "hinfahren", "angebot": a["id"]})
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 14)
	inhalt.add_child(spalten)
	# B Pruefplan: gezeichnetes Fahrzeug mit neun Markern, darunter dieselbe Auskunft als Text
	var b := UI.karte(spalten)
	(b.get_parent() as Control).custom_minimum_size.x = 350
	(b.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	b.add_child(UI.abschnitt(T.t("besichtigung.baugruppen.titel")))
	var schema := Fahrzeugschema.new()
	b.add_child(schema)
	var hinweise: Array = []
	var geprueft := spiel.geprueft_bauteile(a)
	var stand := {}
	var liste := GridContainer.new()
	liste.columns = 2
	liste.add_theme_constant_override("h_separation", 14)
	b.add_child(liste)
	for bt in KernBewertung.STANDARDZUSTAND:
		var stufe := int(f["zustand"].get(bt, 2))
		var zeichen := "○"
		var farbe := TEXT_LEISE
		stand[bt] = "offen"
		if bt in geprueft and stufe >= 3:
			zeichen = "◆"
			farbe = SCHLECHT
			stand[bt] = "befund"
			hinweise.append(T.t("besichtigung.befund_hinweis.zeile", {"bauteil": bauteil_name(bt), "stufe": stufe}))
		elif bt in geprueft:
			zeichen = "✓"
			farbe = GUT
			stand[bt] = "gut"
		liste.add_child(label(zeichen + "  " + bauteil_name(bt), 13, farbe, false))
	schema.setze(stand)
	b.add_child(label(T.t("akte.legende_gut.zeile") + ".  " + T.t("akte.legende_befund.zeile") + ".  " +
		T.t("akte.legende_offen.zeile") + ".", 11, TEXT_LEISE))
	# C Pruefschritte mit Kosten und Zeit
	var c := UI.karte(spalten)
	(c.get_parent() as Control).custom_minimum_size.x = 320
	(c.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	c.add_child(UI.abschnitt(T.t("besichtigung.pruefschritte.titel")))
	var stufen: Dictionary = spiel.modell["einkauf"]["pruefstufen"]
	var minuten := {"sichtpruefung": int(spiel.konfig["sichtpruefung_minuten"])}
	var getrennt: bool = spiel.konfig.get("pruefstufen_getrennt", false)
	for st in (["sichtpruefung", "probefahrt", "technikpruefung", "vollcheck", "gutachten"] if getrennt
			else ["sichtpruefung", "probefahrt", "technikpruefung", "vollcheck"]):
		var kosten := T.eur(KernKalkulation.cent(float(stufen[st]["kosten_eur"])))
		var txt := T.t("besichtigung.pruefschritt.zeile", {"pruefschritt": stufe_name(st), "kosten": kosten,
			"minuten": int(minuten[st])}) if minuten.has(st) else T.t("besichtigung.pruefschritt_kurz.zeile",
			{"pruefschritt": stufe_name(st), "kosten": kosten})
		if st == "sichtpruefung":
			if a["geprueft"]:
				c.add_child(label("✓  " + stufe_name(st), 13, GUT))
			else:
				befehl_knopf(c, txt, {"art": "pruefen", "angebot": gewaehlt}, _vor_ort)
		elif st == "probefahrt" and getrennt:
			_probefahrt_knoepfe(c, a)
		elif getrennt:
			_auftrag_knopf(c, a, st, kosten)
		else:
			knopf(c, txt, func(): pass, false)
	if not getrennt:
		c.add_child(label(T.t("besichtigung.folgt_k9.hinweis"), 12, TEXT_LEISE))
	if spiel.konfig.get("diagnose", false):
		_diagnose_knoepfe(c, a)
	for k in c.get_children():  # Pruefschritte als ruhige Liste: links, kleiner, mit Umbruch statt Ueberbreite
		if k is Button:
			k.alignment = HORIZONTAL_ALIGNMENT_LEFT
			k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			k.add_theme_font_size_override("font_size", 14)
	# D was du weisst: je Quelle eine Notizkarte mit eigenem Randstreifen
	var d := VBoxContainer.new()
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.custom_minimum_size.x = 260
	d.add_theme_constant_override("separation", 8)
	spalten.add_child(d)
	d.add_child(UI.abschnitt(T.t("besichtigung.wissen.titel")))
	if a["geprueft"]:
		var k := UI.karte(d, SCHLECHT if not hinweise.is_empty() else GUT)
		k.add_child(label(T.tn("besichtigung.hinweise_gefunden.zeile", hinweise.size()), 14))
		for h in hinweise:
			k.add_child(label(h, 13, TEXT_LEISE))
	if not (info["floskeln"] as Array).is_empty():
		var k := UI.karte(d, WARNUNG)
		for fid in info["floskeln"]:
			k.add_child(label("„%s“" % _floskel(fid).get("text_" + T.sprache, fid), 13, WARNUNG))
	if a.has("gutachten"):
		_gutachten_zeigen(UI.karte(d, AKZENT), a["gutachten"])
	if spiel.konfig.get("diagnose", false):
		_karte_wenn_inhalt(d, WARNUNG, func(k): _betrugshinweise_zeigen(k, a))
		_karte_wenn_inhalt(d, WARNUNG, func(k): _mangelhinweise_zeigen(k, a))
	# E, F, G: naechste Stufe, eigene Schaetzung, kaufen oder gehen in einer Leiste
	var leiste := UI.karte(inhalt, AKZENT)
	leiste.add_child(UI.abschnitt(T.t("akte.entscheidung.titel")))
	var erreicht := spiel.pruefstufe(a)
	var n := KernSpiel.naechste_pruefstufe(spiel.inspektion, int(info["marktwert_cent"]),
		"sichtpruefung" if erreicht == "keine" else erreicht)
	if not n.is_empty():
		leiste.add_child(label(T.t("besichtigung.naechste_stufe.zeile", {"pruefstufe": stufe_name(n["stufe"]),
			"kosten": T.eur(int(n["kosten_cent"])), "schwelle": T.eur(int(n["schwelle_cent"])),
			"wert": T.eur(int(info["marktwert_cent"]))}), 13, TEXT_LEISE))
	var fz := zeile(leiste)
	fz.add_child(label(T.t("besichtigung.schaetzung.frage"), 14, TEXT, false))
	var feld := SpinBox.new()
	feld.min_value = 0
	feld.max_value = 500000
	feld.step = 50
	feld.value = int(a.get("schaetzung_cent", 0)) / 100
	feld.custom_minimum_size.x = 130
	fz.add_child(feld)
	var aid := gewaehlt
	knopf(fz, T.t("besichtigung.schaetzung_abgeben.knopf"),
		func(): befehl.emit({"art": "schaetzen", "angebot": aid, "wert_cent": int(feld.value) * 100}))
	var gz := zeile(leiste)
	var kauf := befehl_knopf(gz, T.t("besichtigung.kaufen.knopf", {"betrag": T.eur(int(a["forderung_cent"]))}),
		{"art": "kaufen", "angebot": aid, "preis_cent": int(a["forderung_cent"])}, _vor_ort and not spiel.hof_voll())
	kauf.add_theme_font_size_override("font_size", 17)
	knopf(gz, T.t("besichtigung.verhandeln.knopf"), func(): pass, false)
	if spiel.hof_voll():
		leiste.add_child(label(T.grund("hof_voll"), 13, WARNUNG))
	knopf(gz, T.t("besichtigung.gehen.knopf"), func(): ansicht = "liste"; zeichne())


## Karte nur dann zeigen, wenn die Fuellfunktion etwas hineinschreibt (Betrugs- und Mangelhinweise).
func _karte_wenn_inhalt(d: VBoxContainer, streifen: Color, fuellen: Callable) -> void:
	var k := UI.karte(d, streifen)
	fuellen.call(k)
	if k.get_child_count() == 0:
		var p := k.get_parent()
		d.remove_child(p)
		p.queue_free()


## Diagnose (AP17): Stufe mit Bonus, Pruefroutinen in einem Gang, einzelne Pruefschritte aus K9.
func _diagnose_knoepfe(c: VBoxContainer, a: Dictionary) -> void:
	var dg := spiel.diagnose_ansicht()
	var stufen: Array = spiel.inspektion.get("meisterschaft", {}).get("stufen", [])
	var name := str(stufen[int(dg["stufe"]) - 1].get("name_" + T.sprache, "")) if stufen.size() >= int(dg["stufe"]) else ""
	c.add_child(label(T.t("besichtigung.diagnose.zeile", {"stufe": dg["stufe"], "name": name, "bonus": dg["bonus"]}),
		12, AKZENT))
	for r in KernSpiel.PRUEFROUTINEN:
		var routine: Dictionary = KernSpiel.PRUEFROUTINEN[r]
		var rname := _k9_name("pruefroutinen", routine["id"])
		if spiel.routine_frei(r):
			befehl_knopf(c, T.t("besichtigung.routine.zeile", {"routine": rname, "minuten": KernRechnen.teile_gerundet(
				int(routine["minuten"]) * (100 - int(routine["zeitgewinn_prozent"])), 100)}),
				{"art": "pruefroutine", "angebot": a["id"], "routine": r}, not a["geprueft"] and _vor_ort)
		else:
			c.add_child(label(T.t("besichtigung.routine_gesperrt.zeile", {"routine": rname}), 12, TEXT_LEISE))
	var schritte: Array = a.get("schritte", [])
	var alle: Dictionary = KernSpiel.PRUEFSCHRITTE.duplicate()
	if spiel.konfig.get("betrugsmuster", false):  # AP39: Anzeige lesen, Nachfrage, Teppich, Unterboden
		alle.merge(KernAusbauDaten.BETRUG["schritte"])
	for s in alle:
		var ps: Dictionary = alle[s]
		var txt := T.t("besichtigung.pruefschritt.zeile", {"pruefschritt": _k9_name("pruefschritte", s),
			"kosten": T.eur(KernKalkulation.cent(float(ps["kosten_eur"]))), "minuten": int(ps["minuten"])})
		if s in schritte:
			c.add_child(label("✓  " + txt, 13, GUT))
		else:
			# Anzeige lesen und Nachfrage gehen vom Schreibtisch aus, alles andere nur vor Ort
			var frei: bool = _vor_ort or s in ["inserat_lesen", "nachfrage_telefon"]
			befehl_knopf(c, txt, {"art": "pruefschritt", "angebot": a["id"], "schritt": s}, frei)


func _k9_name(liste: String, id: String) -> String:
	for x in spiel.inspektion.get(liste, []):
		if x["id"] == id:
			return str(x.get("name_" + T.sprache, id))
	return id


## Hinweise auf Betrug (K9 betrugsmuster): Text aus inspektion.json, Historienabgleich aus den UI-Texten.
func _betrugshinweise_zeigen(d: VBoxContainer, a: Dictionary) -> void:
	var gefunden: Array = a.get("hinweise", [])
	if gefunden.is_empty() and not a.has("betrug_erkannt"):
		return
	d.add_child(UI.abschnitt(T.t("besichtigung.hinweise_betrug.titel")))
	var muster_daten := {}
	for m in spiel.inspektion.get("betrugsmuster", []):
		muster_daten[m["id"]] = m
	for hid in gefunden:
		var muster: String = hid.substr(0, hid.rfind("_"))
		var i: int = hid.substr(hid.rfind("_") + 1).to_int() - 1
		var liste: Array = muster_daten.get(muster, {}).get("hinweise", [])
		var text := str(liste[i].get("text_" + T.sprache, hid)) if i < liste.size() else T.t(
			"besichtigung.hinweis_historie_tacho.zeile" if muster == "tachomanipulation" else "besichtigung.hinweis_historie_unfall.zeile")
		d.add_child(label("▲  " + text, 13, WARNUNG))
	for m in a.get("betrug_erkannt", []):
		d.add_child(label(T.t("besichtigung.betrug_nachgewiesen.zeile", {"muster": str(muster_daten.get(m, {}).get(
			"name_" + T.sprache, m))}), 13, GUT))
	if a.get("verdacht_tacho", false) and not "tachomanipulation" in a.get("betrug_erkannt", []):
		d.add_child(label(T.t("besichtigung.verdacht_tacho.zeile"), 13, WARNUNG))


## Hinweise auf Maengel (AP54, K9 mangelarten): je gefundener Mangel sein Name, die Hinweise im Wortlaut aus
## inspektion.json und der Lehrsatz. Die Mangelart kommt aus dem Kern (spiel.mangelarten), der Text aus K9.
func _mangelhinweise_zeigen(d: VBoxContainer, a: Dictionary) -> void:
	var gefunden: Array = a.get("mangelhinweise", [])
	if gefunden.is_empty():
		return
	d.add_child(UI.abschnitt(T.t("besichtigung.hinweise_mangel.titel")))
	var texte := {}
	for m in spiel.inspektion.get("mangelarten", []):
		texte[m["id"]] = m
	for m in spiel.mangelarten(a):
		var eigene: Array = gefunden.filter(func(h): return str(h).begins_with(str(m["id"]) + "_"))
		if eigene.is_empty():
			continue
		var k9: Dictionary = texte.get(m["id"], {})
		d.add_child(label(T.t("besichtigung.mangel_gefunden.zeile", {"mangel": str(k9.get("name_" + T.sprache, m["id"]))}),
			13, WARNUNG))
		var liste: Array = k9.get("hinweise", [])
		for hid in eigene:
			var i: int = str(hid).substr(str(hid).rfind("_") + 1).to_int() - 1
			if i < liste.size():
				d.add_child(label("     " + str(liste[i].get("text_" + T.sprache, "")), 12, TEXT))
		if k9.has("lehrsatz_" + T.sprache):
			d.add_child(label("     " + str(k9["lehrsatz_" + T.sprache]), 12, TEXT_LEISE))


## Probefahrt (Inhaberwunsch 2026-11-30): selbst fahren in der Welt oder die Runde des Verkaeufers uebernehmen.
## "probefahrt_selbst" ist kein Kernbefehl: die Spielszene speichert und oeffnet die Welt mit diesem Auto.
func _probefahrt_knoepfe(c: VBoxContainer, a: Dictionary) -> void:
	if a.get("probefahrt", false):
		c.add_child(label("✓  " + T.t("besichtigung.probefahrt_erledigt.zeile"), 13, GUT))
		return
	if a["fahrzeug"]["einkaufsquelle"] in KernSpiel.OHNE_PROBEFAHRT:
		c.add_child(label(T.t("besichtigung.keine_probefahrt.zeile"), 13, TEXT_LEISE))
		return
	befehl_knopf(c, T.t("besichtigung.pruefschritt.zeile", {"pruefschritt": T.t("besichtigung.probefahrt.knopf"),
		"kosten": T.eur(0), "minuten": int(spiel.konfig["probefahrt_minuten"])}),
		{"art": "probefahrt_selbst", "angebot": a["id"]}, _vor_ort)
	c.add_child(label(T.t("besichtigung.selbst_fahren.hinweis"), 12, TEXT_LEISE))
	befehl_knopf(c, T.t("besichtigung.befund_ohne_fahren.knopf"), {"art": "probefahrt", "angebot": a["id"]}, _vor_ort)
	c.add_child(label(T.t("besichtigung.ohne_fahren.hinweis"), 12, TEXT_LEISE))
	if not a["fahrzeug"].get("hu_gueltig", true):
		c.add_child(label(T.t("besichtigung.probefahrt_kosten.zeile", {"kosten": T.eur(KernKalkulation.cent(
			float(spiel.modell["nebenkosten"]["kurzzeitkennzeichen_eur"])))}), 12, WARNUNG))


## Technikpruefung, Vollcheck, Gutachten (2026-11-30): ein Knopf je Stufe, oder ihr Stand.
func _auftrag_knopf(c: VBoxContainer, a: Dictionary, st: String, kosten: String) -> void:
	if st in a.get("pruefstufen", []):
		c.add_child(label("✓  " + T.t("besichtigung.auftrag_erledigt.zeile", {"pruefschritt": stufe_name(st)}), 13, GUT))
	elif a.has("pruefauftrag") and a["pruefauftrag"]["stufe"] == st:
		c.add_child(label("…  " + T.t("besichtigung.auftrag_laeuft.zeile", {"pruefschritt": stufe_name(st)}), 13, WARNUNG))
	elif KernSpiel.PRUEFSTUFEN_FOLGE.find(spiel.pruefstufe(a)) > KernSpiel.PRUEFSTUFEN_FOLGE.find(st):
		pass  # eine gruendlichere Stufe ist schon erledigt; diese braucht es nicht mehr
	elif a["fahrzeug"]["einkaufsquelle"] in KernSpiel.OHNE_WERKSTATT:
		knopf(c, T.t("besichtigung.pruefschritt_kurz.zeile", {"pruefschritt": stufe_name(st), "kosten": kosten}),
			func(): pass, false)
		if st == "gutachten":
			c.add_child(label(T.t("besichtigung.kein_zugriff.zeile"), 12, TEXT_LEISE))
	else:
		befehl_knopf(c, T.t("besichtigung.auftrag.knopf", {"pruefschritt": stufe_name(st), "kosten": kosten}),
			{"art": "pruefauftrag", "angebot": a["id"], "stufe": st}, not a.has("pruefauftrag"))


func _gutachten_zeigen(d: VBoxContainer, g: Dictionary) -> void:
	d.add_child(label(T.t("besichtigung.gutachten.titel", {"note": int(g["zustandsnote"])}), 14, AKZENT))
	var auffaellig := false
	for m in g["maengel"]:
		var s := str(m)
		if s.begins_with("unfall_"):
			var art := "besichtigung.unfall_%s.option" % s.trim_prefix("unfall_")  # alle Arten: test_texte.gd
			d.add_child(label(T.t("besichtigung.gutachten_unfall.zeile", {"art": T.t(art)}), 13, SCHLECHT))
			auffaellig = true
		elif s == "tachomanipulation":
			d.add_child(label(T.t("besichtigung.gutachten_tacho.zeile"), 13, SCHLECHT))
			auffaellig = true
	if not auffaellig:
		d.add_child(label(T.t("besichtigung.gutachten_sauber.zeile"), 13, GUT))
