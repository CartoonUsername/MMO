class_name ProbefahrtListe
extends RefCounted
## Pruefliste der selbst gefahrenen Probefahrt (K9 pruefschritte kaltstart und probefahrt; R11 Abschnitt 8:
## "eine Vollbremsung auf freier Strecke, einmal Landstrasse"). Was der Spieler wirklich tut, gilt als geprueft;
## die Fahrt zaehlt erst ab MINDEST_STRECKE_M. Schwellen sind Vorschlag (Claude). Rein rechnend, testbar.

const MINDEST_STRECKE_M := 300.0
const TESTS := ["elektrik", "getriebe", "motor", "bremsen", "fahrwerk"]   ## Reihenfolge der Anzeige
const BREMS_KMH := 50.0
const BREMS_ABBAU_KMH := 25.0
const MOTOR_KMH := 30.0
const MOTOR_S := 4.0
const GETRIEBE_KMH := 50.0
const FAHRWERK_KMH := 60.0
const FAHRWERK_S := 6.0

var erledigt: Dictionary = {"elektrik": true}   ## der Kaltstart passiert beim Anlassen
var strecke_m := 0.0
var _brems_start := -1.0     ## Tempo, bei dem die Vollbremsung begann (-1: keine)
var _motor := 0.0
var _fahrwerk := 0.0
var _aus_dem_stand := false


## Ein Physikschritt der Fahrt. Gibt die Baugruppen zurueck, die in diesem Schritt fertig geprueft wurden.
func schritt(dt: float, kmh: float, gas: float, bremse: float, lenkung: float) -> Array:
	var neu: Array = []
	strecke_m += kmh / 3.6 * dt
	# Bremsen: aus ueber 50 km/h kraeftig bremsen und durchhalten, bis 25 km/h abgebaut sind
	if bremse <= 0.8:
		_brems_start = -1.0
	elif _brems_start < 0.0 and kmh > BREMS_KMH:
		_brems_start = kmh
	if _brems_start > 0.0 and _brems_start - kmh >= BREMS_ABBAU_KMH:
		_erledige("bremsen", neu)
	# Motor: Vollgas unter Last
	_motor = _motor + dt if gas > 0.9 and kmh > MOTOR_KMH else 0.0
	if _motor >= MOTOR_S:
		_erledige("motor", neu)
	# Getriebe: einmal aus dem Stand durch die Gaenge, ohne zwischendurch zu bremsen
	if kmh < 5.0:
		_aus_dem_stand = true
	elif bremse > 0.1:
		_aus_dem_stand = false
	if _aus_dem_stand and gas > 0.5 and kmh >= GETRIEBE_KMH:
		_erledige("getriebe", neu)
	# Fahrwerk: zuegig geradeaus (Spurtreue, Poltern)
	_fahrwerk = _fahrwerk + dt if kmh > FAHRWERK_KMH and absf(lenkung) < 0.15 else 0.0
	if _fahrwerk >= FAHRWERK_S:
		_erledige("fahrwerk", neu)
	return neu


func _erledige(bauteil: String, neu: Array) -> void:
	if not erledigt.has(bauteil):
		erledigt[bauteil] = true
		neu.append(bauteil)


func zaehlt() -> bool:
	return strecke_m >= MINDEST_STRECKE_M


## Fuer den Kernbefehl: die getesteten Baugruppen ohne die Elektrik (die setzt der Kern beim Anlassen selbst).
func erledigt_fuer_kern() -> Array:
	var aus: Array = []
	for bt in TESTS:
		if bt != "elektrik" and erledigt.has(bt):
			aus.append(bt)
	return aus
