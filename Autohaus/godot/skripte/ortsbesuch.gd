class_name Ortsbesuch
extends RefCounted
## Uebergabe von der Welt an die Spielszene fuer Ortsaktionen, die ein Fenster der Spielszene brauchen
## (Auktionshalle Lindhafen: selbst angereist). Inhaberwunsch 2026-11-30 "Fahren zu Orten mit Spielwirkung".

static var auktion := false


static func leeren() -> void:
	auktion = false
