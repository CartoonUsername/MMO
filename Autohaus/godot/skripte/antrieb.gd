class_name Antrieb
extends RefCounted
## Antriebsstrang eines fahrbaren Autos (AP24, Vorschlag Claude): Motor mit Drehmomentkurve, Automatik mit fuenf
## Gaengen und Rueckwaertsgang, Achsuebersetzung, Antriebsart. Reine Rechnung ohne Szene, damit sie testbar ist;
## FahrbaresAuto gibt die Radkraft an VehicleBody3D weiter (das eingebaute Fahrzeug kennt keine Gaenge).
## Werte je Segment sind typische Groessen der Klasse (Leistung, Drehmoment, Nenndrehzahl), keine Modelle.

const SEGMENTE := {
	"kleinstwagen": {"kw": 50, "nm": 95, "u_max": 6200, "antrieb": "front"},
	"kleinwagen": {"kw": 66, "nm": 140, "u_max": 6200, "antrieb": "front"},
	"kompaktklasse": {"kw": 96, "nm": 250, "u_max": 6000, "antrieb": "front"},
	"mittelklasse": {"kw": 110, "nm": 320, "u_max": 5500, "antrieb": "front"},
	"obere_mittelklasse": {"kw": 140, "nm": 380, "u_max": 5800, "antrieb": "heck"},
	"suv_gelaendewagen": {"kw": 140, "nm": 400, "u_max": 5000, "antrieb": "allrad"},
	"transporter": {"kw": 100, "nm": 330, "u_max": 4200, "antrieb": "heck", "achse": 4.4},
	"sportwagen_coupe": {"kw": 220, "nm": 400, "u_max": 7000, "antrieb": "heck"},
	"cabrio_roadster": {"kw": 130, "nm": 300, "u_max": 6500, "antrieb": "heck"},
	"oberklasse": {"kw": 210, "nm": 500, "u_max": 6000, "antrieb": "allrad"},
	# AP115 (Vorschlag Claude): Klassenwerte nach den Ankern in w14_fahrzeugvielfalt (Supersportler um 550 kW,
	# Hypercar um 900 kW, Luxuslimousine um 420 kW, Pick-up 2,8-Liter-Diesel, Grossraum-Van 2,0-Liter-Diesel).
	"supersportler": {"kw": 550, "nm": 800, "u_max": 8000, "antrieb": "heck"},
	"hypercar": {"kw": 900, "nm": 1200, "u_max": 8500, "antrieb": "allrad"},
	"luxuslimousine": {"kw": 420, "nm": 850, "u_max": 5600, "antrieb": "allrad"},
	"pickup": {"kw": 150, "nm": 500, "u_max": 3600, "antrieb": "allrad", "achse": 4.1},
	"grossraumvan": {"kw": 110, "nm": 340, "u_max": 4200, "antrieb": "front", "achse": 4.2},
}
const GAENGE := [3.6, 2.15, 1.45, 1.05, 0.82]
const RUECKWAERTS := 3.4
const ACHSE := 3.9
const WIRKUNGSGRAD := 0.88
const LEERLAUF := 850.0
const HOCH_BEI := 0.88        ## Anteil der Nenndrehzahl, ab dem hochgeschaltet wird
const RUNTER_BEI := 0.34      ## darunter wird zurueckgeschaltet
const SCHALTZEIT_S := 0.25

var kw := 96.0
var nm := 250.0
var u_max := 6000.0
var antrieb := "front"
var achse := ACHSE
var radius := 0.31
var gang := 1                 ## 1 bis 5, -1 rueckwaerts
var drehzahl := LEERLAUF
var schaltpause := 0.0        ## Sekunden ohne Kraft waehrend des Schaltens
var schaltzeit := SCHALTZEIT_S


static var _typen: Dictionary = {}


## Segment-ID eines Fahrzeugtyps aus fahrzeuge_graubox.json (der Typ selbst traegt seine ID nicht).
static func segment_von(typ: Dictionary) -> String:
	if _typen.is_empty():
		var f := FileAccess.open("res://daten/fahrzeuge_graubox.json", FileAccess.READ)
		if f != null:
			_typen = JSON.parse_string(f.get_as_text()).get("typen", {})
	for k in _typen:
		if _typen[k].get("name_de", "") == typ.get("name_de", "-"):
			return k
	return "kompaktklasse"


static func fuer(segment: String, raddurchmesser: float) -> Antrieb:
	var a := Antrieb.new()
	var d: Dictionary = SEGMENTE.get(segment, SEGMENTE["kompaktklasse"])
	a.kw = float(d["kw"])
	a.nm = float(d["nm"])
	a.u_max = float(d["u_max"])
	a.antrieb = str(d["antrieb"])
	a.achse = float(d.get("achse", ACHSE))
	a.radius = raddurchmesser * 0.5
	return a


## Drehmoment in Nm bei einer Drehzahl: unten weniger, in der Mitte voll, oben durch die Leistung begrenzt.
func drehmoment(u: float) -> float:
	var anteil := 1.0
	if u < 1800.0:
		anteil = lerpf(0.6, 0.95, clampf((u - 1000.0) / 800.0, 0.0, 1.0))
	elif u < 2200.0:
		anteil = lerpf(0.95, 1.0, (u - 1800.0) / 400.0)
	var t := nm * anteil
	var omega := maxf(u, 1.0) * TAU / 60.0
	t = minf(t, kw * 1000.0 / omega)  # Leistungsgrenze P = M * omega
	if u > u_max:
		t *= clampf(1.0 - (u - u_max) / 300.0, 0.0, 1.0)  # Begrenzer
	return t


func uebersetzung(g: int = gang) -> float:
	return (RUECKWAERTS if g < 0 else float(GAENGE[clampi(g, 1, GAENGE.size()) - 1])) * achse


## Motordrehzahl aus der Radgeschwindigkeit (m/s); beim Anfahren schleift die Kupplung (mindestens 1.100 bis
## 2.600 U/min je nach Gas).
func drehzahl_aus(v: float, gas: float) -> float:
	var u := absf(v) / radius * 60.0 / TAU * uebersetzung()
	var kupplung := LEERLAUF + gas * 1700.0 if absi(gang) == 1 else LEERLAUF
	return maxf(u, kupplung)


## Zugkraft an den Raedern in Newton bei Gas (0 bis 1).
func radkraft(gas: float) -> float:
	if schaltpause > 0.0:
		return 0.0
	return drehmoment(drehzahl) * uebersetzung() * WIRKUNGSGRAD / radius * gas * signf(gang)


## Ein Schritt: Drehzahl rechnen, bei Bedarf schalten. Gibt true zurueck, wenn gerade geschaltet wurde.
func schritt(dt: float, v_vor: float, gas: float, rueckwaerts: bool) -> bool:
	schaltpause = maxf(0.0, schaltpause - dt)
	if rueckwaerts and gang > 0 and v_vor < 0.5:
		gang = -1
	elif not rueckwaerts and gang < 0 and v_vor > -0.5:
		gang = 1
	drehzahl = drehzahl_aus(v_vor, gas)
	if gang < 0 or schaltpause > 0.0:
		return false
	var neu := gang
	if drehzahl > u_max * HOCH_BEI and gang < GAENGE.size():
		neu = gang + 1
	elif drehzahl < u_max * RUNTER_BEI and gang > 1:
		neu = gang - 1
	if neu != gang:
		gang = neu
		schaltpause = schaltzeit
		drehzahl = drehzahl_aus(v_vor, gas)
		return true
	return false


## Hoechstgeschwindigkeit in m/s (Gleichgewicht aus Leistung und Fahrwiderstand), zur Pruefung.
func vmax(masse: float, luft: float = 0.45, roll: float = 0.015) -> float:
	var v := 10.0
	for i in 60:
		var bedarf := luft * v * v * v + roll * masse * 9.81 * v
		v *= pow(kw * 1000.0 * WIRKUNGSGRAD / bedarf, 0.25)
	return v
