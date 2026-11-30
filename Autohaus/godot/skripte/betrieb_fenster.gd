class_name BetriebFenster
extends FensterBasis
## Betrieb (AP31): ein Knopf statt vieler in der Fussleiste. Fuehrt zu Ausbau, Grundstuecken, Zweigbetrieben,
## Personal und Verkauf & Bank. Die Spielszene traegt ein, welche Bereiche es gibt (je nach Spielmodus).

var bereiche: Array = []  ## [[Textschluessel, Callable], ...]


func _init() -> void:
	breite = 520.0
	hoehe = 640.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func zeichne() -> void:
	leeren(inhalt)
	inhalt.add_child(label(T.t("betrieb.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("betrieb.hinweis.zeile"), 13, TEXT_LEISE))
	for b in bereiche:
		var ziel: Callable = b[1]
		var k := knopf(inhalt, T.t(b[0]), func(): schliesse(); ziel.call())
		k.custom_minimum_size = Vector2(0, 34)
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
