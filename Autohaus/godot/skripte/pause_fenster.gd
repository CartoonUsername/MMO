class_name PauseFenster
extends FensterBasis
## Pause (Esc in der Spielszene, ap_hauptmenue): weiter, Einstellungen, speichern und zum Hauptmenue, beenden.

signal einstellungen
signal hauptmenue
signal beenden


func _init() -> void:
	breite = 420.0
	hoehe = 360.0


func zeichne() -> void:
	leeren(inhalt)
	inhalt.add_child(label(T.t("einstellung.pause.titel"), 20, AKZENT))
	for eintrag in [["einstellung.pause_weiter.knopf", schliesse], ["einstellung.uebersicht.titel", func(): einstellungen.emit()],
			["einstellung.pause_hauptmenue.knopf", func(): hauptmenue.emit()], ["allgemein.speichern_beenden.knopf", func(): beenden.emit()]]:
		var k := knopf(inhalt, T.t(eintrag[0]), eintrag[1])
		k.custom_minimum_size = Vector2(360, 44)
