class_name Ortsbesuch
extends RefCounted
## Uebergabe von der Welt an die Spielszene fuer Ortsaktionen, die ein Fenster der Spielszene brauchen
## (Auktionshalle Lindhafen: selbst angereist). Inhaberwunsch 2026-11-30 "Fahren zu Orten mit Spielwirkung".

static var auktion := false
static var verkaeufer := ""        ## AP22: Angebot, zu dessen Verkaeufer die Welt faehrt
static var zurueck_boerse := ""    ## AP22: nach der Ankunft oeffnet die Spielszene die Besichtigung dieses Angebots


static func leeren() -> void:
	auktion = false
	verkaeufer = ""
	zurueck_boerse = ""
