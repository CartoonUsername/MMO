class_name AuszeichnenFenster
extends FensterBasis
## Auszeichnen (03 Abschnitt 12, 6:30-8:00 "Die zwei Ebenen"): Preis waehlen und sofort sehen, was als
## Handelsspanne bleibt und was nach Steuer, Standkosten bis zur Zielstandzeit und Gewaehrleistung uebrig bleibt.
## Alle Zahlen aus KernSpiel.auszeichnung; die Oberflaeche rechnet nichts.

var fahrzeug := ""
var preis_cent := 0
var kanaele: Array = []      ## Inserat (AP32): gewaehlte Kanaele, Fotostufe, Beschreibung
var fotos := "keine"
var beschreibung := false


func _init() -> void:
	breite = 760.0
	hoehe = 560.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary, fid: String) -> void:
	fahrzeug = fid
	var p: Dictionary = KernSpiel._suche(p_spiel.bestand, fid)
	var z := p_spiel.auszeichnung(fid, 100)
	preis_cent = int(p["inserat_cent"]) if p["inserat_cent"] != null else int(z["niveau_cent"])
	kanaele = (p["fahrzeug"]["kanaele"] as Array).duplicate()
	fotos = KernSpiel.fotostufe(p)
	beschreibung = bool(p["fahrzeug"]["beschreibung_vollstaendig"])
	zeige(p_spiel, p_kanon)


func zeichne() -> void:
	leeren(inhalt)
	var p: Variant = KernSpiel._suche(spiel.bestand, fahrzeug)
	if p == null:
		schliesse()
		return
	inhalt.add_child(label(T.t("fahrzeug.auszeichnen.titel", {"fahrzeug": fahrzeug_text(p["fahrzeug"])}), 16, AKZENT))
	var pz := zeile()
	pz.add_child(label(T.t("fahrzeug.preis.feld") + ":", 15, TEXT, false))
	var feld := SpinBox.new()
	feld.min_value = 100
	feld.max_value = 500000
	feld.step = 10
	feld.value = preis_cent / 100
	feld.custom_minimum_size.x = 150
	feld.value_changed.connect(func(v): preis_cent = int(v) * 100; zeichne.call_deferred())
	pz.add_child(feld)
	var z := spiel.auszeichnung(fahrzeug, preis_cent)
	inhalt.add_child(label(T.t("fahrzeug.preislage.zeile", {"label": label_name(z["label"])}), 15,
		GUT if z["label"] in ["toppreis", "guter_preis", "fairer_preis"] else WARNUNG))
	inhalt.add_child(label(T.t("fahrzeug.marktspanne.zeile", {"von": T.eur(int(z["markt_von_cent"])),
		"bis": T.eur(int(z["markt_bis_cent"]))}), 13, TEXT_LEISE))
	inhalt.add_child(HSeparator.new())
	# Ebene 1: Handelsspanne
	var anteil := T.prozent(T.dezimal(float(z["spanne_cent"]) * 100.0 / float(preis_cent)))
	inhalt.add_child(label(T.t("fahrzeug.handelsspanne_anteil.zeile", {"spanne": T.eur(int(z["spanne_cent"])),
		"anteil": anteil}), 17, GUT if int(z["spanne_cent"]) > 0 else SCHLECHT))
	# Ebene 2: was bleibt
	_posten(T.t("fahrzeug.reparatur.beschriftung"), -int(z["reparatur_cent"]))
	_posten(T.t("fahrzeug.differenzbesteuerung.zeile"), -int(z["steuer_cent"]))
	_posten(T.t("fahrzeug.standkosten_ziel.zeile", {"markttage": int(spiel.modell["verkaufswahrscheinlichkeit"]["zielstandzeit_markttage"])}),
		-int(z["standkosten_cent"]))
	_posten(T.t("fahrzeug.gewaehrleistung.beschriftung"), -int(z["gewaehrleistung_cent"]))
	inhalt.add_child(HSeparator.new())
	_posten(T.t("fahrzeug.bleibt_uebrig.beschriftung"), int(z["bleibt_cent"]), true)
	inhalt.add_child(label(T.t("einstieg.zwei_ebenen.hinweis"), 13, TEXT_LEISE))
	if spiel.konfig.get("inserate", false):
		_inserat(p)
	var g := zeile()
	var im_lager: bool = p.has("lager")  # aus dem Winterlager wird nicht verkauft
	befehl_knopf(g, T.t("fahrzeug.auszeichnen.knopf"), {"art": "inserieren", "fahrzeug": fahrzeug, "preis_cent": preis_cent},
		not im_lager)
	if im_lager:
		g.add_child(label(T.grund("eingelagert"), 13, WARNUNG))
	knopf(g, T.t("allgemein.abbrechen.knopf"), schliesse)


func _posten(text: String, cent: int, fett: bool = false) -> void:
	var z := zeile()
	z.add_child(label(text, 16 if fett else 14, TEXT))
	var w := label(T.eur(cent), 16 if fett else 14, (GUT if cent >= 0 else SCHLECHT) if fett else (SCHLECHT if cent < 0 else TEXT), false)
	z.add_child(w)


## Inserat gestalten (AP32): Kanaele, Fotos, Beschreibung; was es kostet und wie sichtbar es ist.
func _inserat(p: Dictionary) -> void:
	inhalt.add_child(HSeparator.new())
	inhalt.add_child(label(T.t("fahrzeug.inserat.titel", {"wert": spiel.sichtbarkeit_promille(p) / 10}), 15, AKZENT))
	var kz := HFlowContainer.new()
	inhalt.add_child(kz)
	for k in KernSpiel.INSERAT_KANAELE:
		if k == "hof":
			continue
		var gebuehr := int(spiel.modell["nebenkosten"]["inseratsgebuehr_eur_je_marktmonat"].get(k, 0)) * 100
		var kn := knopf(kz, T.t(_kanal_schluessel(k), {"kosten": T.eur(gebuehr)}), func(): _kanal_umschalten(k))
		kn.toggle_mode = true
		kn.button_pressed = k in kanaele
	var fz := HFlowContainer.new()
	inhalt.add_child(fz)
	var fotoplatz: bool = not spiel.konfig.get("ausbau", false) or "fotoplatz" in spiel.ausbau["fertig"]
	if not fotoplatz and fotos == "profi":
		fotos = "sorgfaeltig"
	for f in KernSpiel.FOTOS:
		var kn := knopf(fz, _foto_name(f), func(): fotos = f; zeichne(), f != "profi" or fotoplatz)
		if f == "profi" and not fotoplatz:
			kn.tooltip_text = T.grund("kein_fotoplatz")
		kn.toggle_mode = true
		kn.button_pressed = f == fotos
	var bk := knopf(zeile(), T.t("fahrzeug.inserat_beschreibung.knopf"), func(): beschreibung = not beschreibung; zeichne())
	bk.toggle_mode = true
	bk.button_pressed = beschreibung
	var minuten := int(KernSpiel.INSERAT_MINUTEN["grund"]) + int(KernSpiel.FOTOS[fotos]["minuten"]) \
		+ (int(KernSpiel.INSERAT_MINUTEN["beschreibung"]) if beschreibung else 0)
	befehl_knopf(zeile(), T.t("fahrzeug.inserat_speichern.knopf", {"minuten": minuten}),
		{"art": "inserat_gestalten", "fahrzeug": fahrzeug, "kanaele": ["hof"] + kanaele.filter(func(k): return k != "hof"),
		"fotos": fotos, "beschreibung": beschreibung})


func _kanal_umschalten(k: String) -> void:
	if k in kanaele:
		kanaele.erase(k)
	else:
		kanaele.append(k)
	zeichne()


static func _kanal_schluessel(k: String) -> String:
	return "fahrzeug.kanal_%s.option" % k  # alle Kanaele: test_texte.gd


static func _foto_name(f: String) -> String:
	var s := "fahrzeug.fotos_%s.option" % f  # alle Fotostufen: test_texte.gd
	return T.t(s)
