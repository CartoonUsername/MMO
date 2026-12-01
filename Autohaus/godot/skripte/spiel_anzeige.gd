class_name SpielAnzeige
extends RefCounted
## Gemeinsame Zahlenanzeige der Spieloberflaeche (Euro mit Tausenderpunkt aus Cent).


static func eur(cent: int) -> String:
	return tausender(KernRechnen.teile_gerundet(cent, 100)) + " €"


static func tausender(zahl: int) -> String:
	var s := str(absi(zahl))
	var aus := ""
	while s.length() > 3:
		aus = "." + s.substr(s.length() - 3) + aus
		s = s.substr(0, s.length() - 3)
	return ("-" if zahl < 0 else "") + s + aus
