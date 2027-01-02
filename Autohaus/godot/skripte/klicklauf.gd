class_name Klicklauf
extends RefCounted
## Automatischer Bedientest (2026-12-01, Inhaber: "ueberpruef das ganze Spiel, sodass es bei jeder Funktion gut
## spielbar ist"). Start: spiel.tscn -- --klicklauf <tage> --neu. Spielt Tage, oeffnet jedes Fenster, drueckt
## zufaellig (fester Seed) aktive Knoepfe und meldet je Zeile mit "KLICK-":
##   FEHLT    sichtbarer Text "[schluessel]" (fehlender Text)
##   ZU-GROSS Fenster ragt ueber den Bildschirm
##   OHNE     aktiver Knopf ohne sichtbare Wirkung (kein Ereignis, kein Fensterwechsel, keine Meldung, kein Neuzeichnen)
##   INVARIANTE  Spielstand-Regel verletzt (wie beim Laden)
##   LADEN    Speichern und Laden ergibt einen anderen Stand
## Skriptfehler stehen als "SCRIPT ERROR" im Log. Szenenwechsel (Welt, Hof in 3D, Hauptmenue, Beenden) und
## ein neues Spiel werden nicht gedrueckt; der echte Spielstand wird nie ueberschrieben.

var s: Node
var rng := RandomNumberGenerator.new()
var gedrueckt := {}       ## "Fenster: Knopf" -> Anzahl  # text-ok: Pruefprotokoll, kein Spieltext
var ohne_wirkung := {}    ## "Fenster: Knopf" -> Anzahl  # text-ok: Pruefprotokoll, kein Spieltext
var abgelehnt := {}       ## "Fenster: Knopf" -> letzte Ablehnung (aktiver Knopf, Befehl vom Kern abgelehnt)  # text-ok: Pruefprotokoll
var gemeldet := {}        ## schon gemeldete Befunde, damit jeder nur einmal erscheint
var sperre: Array = []    ## Knopftexte, die nie gedrueckt werden
var nachschuss := 0       ## wie oft Testgeld nachgelegt wurde (kein Spielgeld, nur fuer den Lauf)


func _init(szene: Node) -> void:
	s = szene
	rng.seed = 7
	for k in ["zeit.tag_beenden.knopf", "hauptmenue.neues_spiel.knopf", "welt.oeffnen.knopf", "hof.graubox.knopf",
			"allgemein.speichern_beenden.knopf", "besichtigung.hinfahren.knopf", "besichtigung.probefahrt.knopf"]:
		sperre.append(T.t(k).strip_edges())


func laufen(tage: int) -> void:
	var fenster_liste := _alle_fenster()
	for tag in tage:
		_testgeld()
		s._lies_alles()
		# 1. Knoepfe der Hofansicht (Bestand, Angebote, Fussleiste ohne Szenenwechsel)
		for runde in 6:
			if not await _druecke_einen(s, true):
				break
			await _offene_fenster_bedienen(6)
			_alle_schliessen()
		# 2. jedes Fenster direkt oeffnen und bedienen
		for eintrag in fenster_liste:
			_testgeld()
			var f: FensterBasis = eintrag[0]
			eintrag[1].call()
			await _warte()
			_pruefe_fenster(f)
			await _fenster_bedienen(f, 10)
			_alle_schliessen()
		# 3. offene Verkaufsgespraeche fuehren
		for g in s._offene_gespraeche():
			s._gespraech_oeffnen(g["id"])
			await _warte()
			_pruefe_fenster(s.gespraech_fenster)
			await _fenster_bedienen(s.gespraech_fenster, 8)
			_alle_schliessen()
		# 4. Auktion, wenn sie offen ist
		if s.auktion_knopf.visible:
			s._auktion_oeffnen()
			await _warte()
			await _fenster_bedienen(s.auktion_fenster, 4)
			_alle_schliessen()
		# 5. Tag beenden, Abend ansehen, Regeln pruefen
		_testgeld()
		s._tag_beenden()
		await _warte()
		if s.abend_fenster.visible:
			_pruefe_fenster(s.abend_fenster)
			s.abend_fenster.schliesse()
		var inv: String = Spielstand.invarianten(s.spiel)
		if inv != "":
			_melde("INVARIANTE", "Tag %d: %s" % [s.spiel.spieltag(), inv])  # text-ok: Pruefprotokoll, kein Spieltext
		if tag % 10 == 9:
			_laden_pruefen()
		if s.spiel.pleite:
			print("KLICK-PLEITE an Tag %d" % s.spiel.spieltag())
			break
	_bericht()


## Testgeld, damit der Zufallsspieler nicht pleite geht und auch spaete Funktionen erreicht (kein Spielgeld).
func _testgeld() -> void:
	if s.spiel.kasse_cent < 5000000:
		s.spiel.kasse_cent += 10000000
		nachschuss += 1


func _alle_fenster() -> Array:
	return [
		[s.boerse_fenster, func(): s.boerse_fenster.oeffne(s.spiel, s.kanon, s.spiel.angebote[0]["id"] if not s.spiel.angebote.is_empty() else "")],
		[s.boerse_fenster, func(): _besichtigung_oeffnen()],
		[s.werkstatt_fenster, func(): if not s.spiel.bestand.is_empty(): s.werkstatt_fenster.oeffne(s.spiel, s.kanon, s.spiel.bestand[0]["id"])],
		[s.auszeichnen_fenster, func(): if not s.spiel.bestand.is_empty(): s.auszeichnen_fenster.oeffne(s.spiel, s.kanon, s.spiel.bestand[0]["id"])],
		[s.betrieb_fenster, func(): s._betrieb_oeffnen()],
		[s.ausbau_fenster, func(): s.ausbau_fenster.oeffne(s.spiel, s.kanon)],
		[s.immobilien_fenster, func(): s.immobilien_fenster.oeffne(s.spiel, s.kanon)],
		[s.zweig_fenster, func(): s.zweig_fenster.oeffne(s.spiel, s.kanon)],
		[s.personal_fenster, func(): s.personal_fenster.oeffne(s.spiel, s.kanon)],
		[s.verkauf_fenster, func(): s.verkauf_fenster.oeffne(s.spiel, s.kanon)],
		[s.einkauf_fenster, func(): s.einkauf_fenster.oeffne(s.spiel, s.kanon)],
		[s.kundenwerkstatt_fenster, func(): s.kundenwerkstatt_fenster.oeffne(s.spiel, s.kanon)],
		[s.rang_fenster, func(): s.rang_fenster.oeffne(s.spiel, s.kanon)],
		[s.marke_fenster, func(): s.marke_fenster.oeffne(s.spiel, s.kanon)],
		[s.kalender_fenster, func(): s.kalender_fenster.oeffne(s.spiel, s.kanon)],
		[s.rivalen_fenster, func(): s.rivalen_fenster.oeffne(s.spiel, s.kanon)],
		[s.erfolge_fenster, func(): s.erfolge_fenster.oeffne(s.spiel, s.kanon)],
		[s.auftraege_fenster, func(): s.auftraege_fenster.oeffne(s.spiel, s.kanon)],
		[s.bau_fenster, func(): s.bau_fenster.oeffne(s.spiel, s.kanon)],
		[s.figur_fenster, func(): if s.spiel.charakter != null: s.figur_fenster.zeige(s.spiel, s.kanon)],
	]


func _besichtigung_oeffnen() -> void:
	if s.spiel.angebote.is_empty():
		return
	var a: Dictionary = s.spiel.angebote[rng.randi_range(0, s.spiel.angebote.size() - 1)]
	s.boerse_fenster.oeffne(s.spiel, s.kanon, a["id"])
	s.boerse_fenster.ansicht = "besichtigung"
	s.boerse_fenster.zeichne()


func _warte() -> void:
	await s.get_tree().process_frame
	await s.get_tree().process_frame


func _alle_schliessen() -> void:
	for f in _fensterliste_alle():
		if f != null and f.visible:
			f.schliesse()
	s._lies_alles()


func _fensterliste_alle() -> Array:
	return [s.gespraech_fenster, s.auktion_fenster, s.boerse_fenster, s.werkstatt_fenster, s.auszeichnen_fenster,
		s.abend_fenster, s.ausbau_fenster, s.immobilien_fenster, s.zweig_fenster, s.personal_fenster, s.verkauf_fenster,
		s.betrieb_fenster, s.einkauf_fenster, s.kundenwerkstatt_fenster, s.rang_fenster, s.marke_fenster,
		s.kalender_fenster, s.rivalen_fenster, s.erfolge_fenster, s.auftraege_fenster, s.bau_fenster]


func _offene_fenster_bedienen(n: int) -> void:
	for f in _fensterliste_alle():
		if f != null and f.visible:
			_pruefe_fenster(f)
			await _fenster_bedienen(f, n)


func _fenster_bedienen(f: CanvasLayer, n: int) -> void:
	for i in n:
		if not f.visible:
			return
		if not await _druecke_einen(f, false):
			return


## Drueckt einen zufaelligen aktiven Knopf unter wurzel; nur_hof: Fenster (CanvasLayer) auslassen.
func _druecke_einen(wurzel: Node, nur_hof: bool) -> bool:
	var knoepfe: Array = []
	_sammle(wurzel, knoepfe, nur_hof)
	if knoepfe.is_empty():
		return false
	var k: Button = knoepfe[rng.randi_range(0, knoepfe.size() - 1)]
	var ort := "Hof" if nur_hof else str(wurzel.get_script().get_global_name())  # text-ok: Pruefprotokoll, kein Spieltext
	var name := "%s: %s" % [ort, k.text.strip_edges().left(60)]
	gedrueckt[name] = int(gedrueckt.get(name, 0)) + 1
	var vorher := _zustand()
	var meldung_vorher: String = s.meldung.text
	k.pressed.emit()
	await _warte()
	if s.meldung.text != meldung_vorher and s.meldung.get_theme_color("font_color") == Farben.SCHLECHT:
		abgelehnt[name] = s.meldung.text
	if _zustand() == vorher and is_instance_valid(k) and k.is_inside_tree():
		ohne_wirkung[name] = int(ohne_wirkung.get(name, 0)) + 1
	return true


func _sammle(n: Node, aus: Array, nur_hof: bool) -> void:
	if nur_hof and n is CanvasLayer:
		return
	if n is Button and n.is_visible_in_tree() and not n.disabled:
		var text: String = n.text.strip_edges()
		if not sperre.any(func(x): return x != "" and text.begins_with(x)):
			aus.append(n)
	for k in n.get_children():
		_sammle(k, aus, nur_hof)


## Was sich nach einem Klick sichtbar aendern kann: Protokoll, offene Fenster, Meldung, Inhalt der Fenster.
func _zustand() -> String:
	var teile := [str(s.spiel.protokoll.ereignisse.size()), s.meldung.text, str(s.spiel.kasse_cent), str(s.fenster.visible)]
	for f in _fensterliste_alle():
		if f != null and f.visible:
			teile.append(str(f.get_instance_id()) + ":" + _text_von(f))
	return "|".join(teile)


func _text_von(n: Node) -> String:
	var t := ""
	if n is Label or n is Button:
		t += n.text
	for k in n.get_children():
		t += _text_von(k)
	return t


func _pruefe_fenster(f: CanvasLayer) -> void:
	var name := str(f.get_script().get_global_name())
	var feld := s.get_viewport().get_visible_rect()
	for k in f.get_children():
		if k is PanelContainer:
			var r: Rect2 = k.get_global_rect()
			if r.size.x > feld.size.x + 1 or r.size.y > feld.size.y + 1 or r.position.x < -1 or r.end.x > feld.end.x + 1:
				_melde("ZU-GROSS", "%s: %d x %d" % [name, int(r.size.x), int(r.size.y)])
	_fehlende_texte(f, name)


func _fehlende_texte(n: Node, name: String) -> void:
	if (n is Label or n is Button) and n.is_visible_in_tree():
		var rx := RegEx.create_from_string("\\[[a-z_]+\\.[a-z_0-9.]+\\]")
		var m := rx.search(n.text)
		if m != null:
			_melde("FEHLT", "%s: %s" % [name, m.get_string()])  # text-ok: Pruefprotokoll, kein Spieltext
	for k in n.get_children():
		_fehlende_texte(k, name)


func _laden_pruefen() -> void:
	var stand: Dictionary = JSON.parse_string(JSON.stringify(s.spiel.schnappschuss()))
	var t := KernSpiel.aus_schnappschuss(stand, Daten.k("preismodell"), s.kanon_roh, s.quests, Daten.k("verhandlung"))
	if t.protokoll.pruefsumme() != s.spiel.protokoll.pruefsumme() or t.kasse_cent != s.spiel.kasse_cent:
		_melde("LADEN", "Tag %d: Stand nach dem Laden anders" % s.spiel.spieltag())  # text-ok: Pruefprotokoll, kein Spieltext


func _melde(art: String, text: String) -> void:
	if gemeldet.has(art + text):
		return
	gemeldet[art + text] = true
	print("KLICK-%s %s" % [art, text])


func _bericht() -> void:
	var namen := gedrueckt.keys()
	namen.sort()
	var fenster := {}
	for n in namen:
		fenster[n.split(":")[0]] = true
	for n in ohne_wirkung.keys():
		if int(ohne_wirkung[n]) == int(gedrueckt[n]):  # nur Knoepfe, die nie etwas bewirkt haben
			_melde("OHNE", "%s (%dx gedrueckt)" % [n, int(gedrueckt[n])])  # text-ok: Pruefprotokoll, kein Spieltext
	var liste: Array = abgelehnt.keys()
	liste.sort()
	for n in liste:
		print("KLICK-ABGELEHNT %s -> %s" % [n, abgelehnt[n]])  # text-ok: Pruefprotokoll, kein Spieltext
	print("KLICK-FERTIG Tag=%d Knoepfe=%d Klicks=%d Fenster=%d Kasse=%d Ereignisse=%d Testgeld=%dx" % [s.spiel.spieltag(), namen.size(),
		gedrueckt.values().reduce(func(a, b): return a + b, 0), fenster.size(), s.spiel.kasse_cent,
		s.spiel.protokoll.ereignisse.size(), nachschuss])
