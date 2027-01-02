class_name FigurFenster
extends FensterBasis
## AP175: "Figur aendern" aus dem Pausenmenue. Links die Auswahl, rechts die Vorschau; "Uebernehmen" schickt den
## Befehl "aussehen" an den Kern. Nur Darstellung, keine Wirkung aufs Spiel.

var _wahl: FigurWahl
var _vorschau: FigurVorschau


func _init() -> void:
	breite = 1220.0
	hoehe = 660.0


func zeichne() -> void:
	leeren(inhalt)
	inhalt.theme = Farben.theme()  # unter einem CanvasLayer erbt nichts vom Wurzelfenster; die Wahl muss gelb sein
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 20)
	inhalt.add_child(spalten)
	var links := VBoxContainer.new()
	links.custom_minimum_size.x = 600
	spalten.add_child(links)
	links.add_child(label(T.t("charakter.aendern.titel"), 20, AKZENT))
	_wahl = FigurWahl.new()
	links.add_child(_wahl)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spalten.add_child(rechts)
	_vorschau = FigurVorschau.new()
	_vorschau.custom_minimum_size = Vector2(540, 500)
	rechts.add_child(_vorschau)
	rechts.add_child(ansicht_knoepfe(_vorschau))
	var unten := zeile(rechts)
	var ja := knopf(unten, T.t("charakter.uebernehmen.knopf"), func(): befehl.emit({"art": "aussehen", "aussehen": _wahl.aussehen()}))
	ja.custom_minimum_size = Vector2(180, 40)
	knopf(unten, T.t("charakter.abbrechen.knopf"), schliesse).custom_minimum_size = Vector2(140, 40)
	var figur: Dictionary = spiel.charakter
	_wahl.geaendert.connect(_zeige_figur)
	_wahl.setze(figur.get("aussehen", {}), str(figur.get("anrede", "keine")))
	_zeige_figur()
	_wahl.fokus.call_deferred()


func _unhandled_key_input(ereignis: InputEvent) -> void:
	if visible and ereignis.is_pressed() and not ereignis.is_echo() and (ereignis as InputEventKey).keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		schliesse()


func _zeige_figur() -> void:
	_vorschau.zeige(_wahl.aussehen(), _wahl.anrede)


## Knoepfe unter der Vorschau: Blick und Drehen auch ohne Maus.
static func ansicht_knoepfe(vorschau: FigurVorschau) -> HBoxContainer:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 6)
	for eintrag in [["charakter.ansicht_ganz.knopf", func(): vorschau.gesicht(false)],
			["charakter.ansicht_gesicht.knopf", func(): vorschau.gesicht(true)],
			["charakter.drehen_links.knopf", func(): vorschau.drehe(-45.0)],
			["charakter.drehen_rechts.knopf", func(): vorschau.drehe(45.0)]]:
		var k := Button.new()
		k.text = T.t(eintrag[0])
		k.add_theme_font_size_override("font_size", 14)
		k.pressed.connect(eintrag[1])
		z.add_child(k)
	return z
