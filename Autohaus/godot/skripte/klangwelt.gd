class_name Klangwelt
extends Node
## Ton der Welt (Kap. 05 §10, Kap. 05b Nr. 100; AP81; Vorschlag Claude 2026-12-02). Keine fremden Dateien: alle Klaenge
## werden beim Start als kurze, nahtlos schleifende Wellen ausgerechnet (eigene Inhalte, kein Eintrag in assets.json noetig).
##   Motor:     Grundton 50 Hz mit Obertoenen und etwas Rauschen; die Tonhoehe folgt der Drehzahl (Zuendfrequenz).
##   Umgebung:  braunes Rauschen (fernes Rauschen von Stadt und Wind), leiser in Oberdorne.
##   Regen:     helles Rauschen, Lautstaerke aus dem Wetter.
##   Voegel:    kurze Tonlaeufe in Zufallsabstaenden, nur bei Tag und ohne Regen.
## Nur Atmosphaere, keine Spielregel. Lautstaerke ueber den Master-Bus (Einstellungen).

const RATE := 22050
const MOTOR_GRUNDTON := 50.0
var motor: AudioStreamPlayer
var umgebung: AudioStreamPlayer
var regen: AudioStreamPlayer
var vogel: AudioStreamPlayer
var _bis_vogel := 3.0
var _rng := RandomNumberGenerator.new()
var _vogel_klaenge: Array = []


func _ready() -> void:
	_rng.seed = 20261206
	motor = _spieler(_motor_welle(), -12.0)
	umgebung = _spieler(_rauschen(4.0, true), -26.0)
	regen = _spieler(_rauschen(3.0, false), -80.0)
	vogel = AudioStreamPlayer.new()
	vogel.volume_db = -20.0
	add_child(vogel)
	for i in 4:
		_vogel_klaenge.append(_zwitschern(i))
	motor.play()
	umgebung.play()
	regen.play()


## Je Bild: Motor aus Drehzahl und Last, Regen aus dem Wetter, Voegel nach Zufall.
func aktualisiere(delta: float, drehzahl: float, im_auto: bool, nass: float, abend: float, land: bool) -> void:
	var feuer := maxf(drehzahl, 600.0) / 60.0 * 2.0  # Vierzylinder: zwei Zuendungen je Umdrehung
	motor.pitch_scale = clampf(feuer / MOTOR_GRUNDTON, 0.3, 5.0)
	motor.volume_db = lerpf(motor.volume_db, (-10.0 + clampf(drehzahl / 6000.0, 0.0, 1.0) * 6.0) if im_auto else -60.0, clampf(delta * 6.0, 0.0, 1.0))
	regen.volume_db = lerpf(-60.0, -14.0, clampf(nass, 0.0, 1.0)) if nass > 0.01 else -80.0
	umgebung.volume_db = -30.0 if land else -24.0
	_bis_vogel -= delta
	if _bis_vogel <= 0.0:
		_bis_vogel = _rng.randf_range(2.0, 7.0) if land else _rng.randf_range(5.0, 14.0)
		if nass < 0.3 and abend < 0.6 and not vogel.playing:
			vogel.stream = _vogel_klaenge[_rng.randi() % _vogel_klaenge.size()]
			vogel.pitch_scale = _rng.randf_range(0.9, 1.15)
			vogel.play()


# ------------------------------------------------------------------ AP102 (Vorschlag Claude 2026-12-03)
## Glocken, Moewen, Grillen. Glocken und Moewen klingen aus einer Richtung (AudioStreamPlayer3D an Kirche, Rathaus und
## Hafen, gesetzt mit orte_setzen); Grillen nur an Sommerabenden auf dem Land. Nur Atmosphaere.
var glocken: Array = []      ## AudioStreamPlayer3D an Kirche und Rathaus
var moewen: AudioStreamPlayer3D
var grillen: AudioStreamPlayer
var _glocke_welle: AudioStreamWAV
var _moewen_klaenge: Array = []
var _schlaege_offen := 0
var _bis_schlag := 0.0
var _bis_moewe := 4.0
const SCHLAG_ABSTAND := 2.4


func orte_setzen(eltern: Node3D, glocken_orte: Array, hafen: Variant) -> void:
	_glocke_welle = glocke_welle(330.0)
	for p in glocken_orte:
		var g := AudioStreamPlayer3D.new()
		g.stream = _glocke_welle
		g.position = (p as Vector3) + Vector3(0, 22, 0)
		g.unit_size = 60.0
		g.max_distance = 1400.0
		g.volume_db = -2.0
		eltern.add_child(g)
		glocken.append(g)
	if hafen != null:
		for i in 3:
			_moewen_klaenge.append(moewe_welle(i))
		moewen = AudioStreamPlayer3D.new()
		moewen.position = (hafen as Vector3) + Vector3(0, 15, 0)
		moewen.unit_size = 25.0
		moewen.max_distance = 400.0
		moewen.volume_db = -6.0
		eltern.add_child(moewen)
	grillen = _spieler(grillen_welle(), -80.0)
	grillen.play()


## Zur vollen Stunde: so viele Schlaege wie die Stunde (1 bis 12).
func stunde_schlagen(stunde: int) -> void:
	_schlaege_offen = ((stunde - 1) % 12) + 1
	_bis_schlag = 0.0


func atmosphaere(delta: float, land: bool, abend: float, nass: float) -> void:
	if _schlaege_offen > 0:
		_bis_schlag -= delta
		if _bis_schlag <= 0.0:
			_bis_schlag = SCHLAG_ABSTAND
			_schlaege_offen -= 1
			for g in glocken:
				(g as AudioStreamPlayer3D).play()
	if moewen != null:
		_bis_moewe -= delta
		if _bis_moewe <= 0.0:
			_bis_moewe = _rng.randf_range(3.0, 9.0)
			if nass < 0.5 and not moewen.playing:
				moewen.stream = _moewen_klaenge[_rng.randi() % _moewen_klaenge.size()]
				moewen.pitch_scale = _rng.randf_range(0.9, 1.1)
				moewen.play()
	if grillen != null:
		var sommer := 1.0 - maxf(Licht.herbst_wert, Licht.schnee_wert)
		var laut := clampf((abend - 0.4) / 0.4, 0.0, 1.0) * sommer * (1.0 if land else 0.3) * (1.0 - nass)
		grillen.volume_db = lerpf(-80.0, -18.0, laut) if laut > 0.01 else -80.0


## Glockenschlag: Unterton, Prime, kleine Terz, Quinte und Nominal mit unterschiedlich langem Abklingen (4,5 s).
static func glocke_welle(grund: float) -> AudioStreamWAV:
	var n := int(RATE * 4.5)
	var w := PackedFloat32Array()
	w.resize(n)
	var teile := [[0.5, 0.5, 1.1], [1.0, 0.9, 0.8], [1.19, 0.45, 1.4], [1.5, 0.35, 1.7], [2.0, 0.6, 2.2], [2.74, 0.2, 3.5]]
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for tl in teile:
			v += sin(TAU * grund * float(tl[0]) * t) * float(tl[1]) * exp(-t * float(tl[2]))
		v *= minf(1.0, t * 400.0)  # weicher Anschlag ohne Knacken
		w[i] = v * 0.28
	return _wav(w, false)


## Moewe: zwei bis drei rauhe, abfallende Rufe (Tonhoehe faellt, etwas Rauschen und Obertoene).
static func moewe_welle(art: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + art
	var rufe := 2 + art % 2
	var dauer := 0.32
	var n := int(RATE * rufe * (dauer + 0.12))
	var w := PackedFloat32Array()
	w.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		var ruf := int(t / (dauer + 0.12))
		var im := t - ruf * (dauer + 0.12)
		if im > dauer:
			w[i] = 0.0
			continue
		var u := im / dauer
		var f := lerpf(1650.0 + art * 120.0, 900.0, u * u)
		phase += TAU * f / RATE
		var v := sin(phase) + 0.45 * sin(phase * 2.0) + 0.2 * sin(phase * 3.0) + (rng.randf() - 0.5) * 0.35
		w[i] = v * sin(PI * u) * 0.22
	return _wav(w, false)


## Grillen: Zirpfolgen um 4,4 kHz in festen Abstaenden, zwei Sekunden, nahtlos schleifend.
static func grillen_welle() -> AudioStreamWAV:
	var n := RATE * 2
	var w := PackedFloat32Array()
	w.resize(n)
	for i in n:
		var t := float(i) / RATE
		var takt := fmod(t, 0.5)
		var zirp := 0.0
		for k in 3:  # drei kurze Pulse je Zirpfolge
			var s0 := 0.02 + k * 0.045
			if takt > s0 and takt < s0 + 0.03:
				zirp = sin(PI * (takt - s0) / 0.03)
		w[i] = sin(TAU * 4400.0 * t) * zirp * 0.18
	return _wav(w, true)


func _spieler(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	add_child(p)
	return p


static func _wav(werte: PackedFloat32Array, schleife: bool) -> AudioStreamWAV:
	var daten := PackedByteArray()
	daten.resize(werte.size() * 2)
	for i in werte.size():
		daten.encode_s16(i * 2, int(clampf(werte[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = daten
	if schleife:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = werte.size()
	return w


## Motor: eine Sekunde, ganze Zahl an Perioden (nahtlos). Grundton, abklingende Obertoene, Zuendknall als kurzer Puls,
## dazu leises Rauschen fuer den Ansaugton.
func _motor_welle() -> AudioStreamWAV:
	var n := RATE
	var w := PackedFloat32Array()
	w.resize(n)
	for i in n:
		var t := float(i) / RATE
		var ph := fmod(t * MOTOR_GRUNDTON, 1.0)
		var s := 0.0
		for k in range(1, 7):
			s += sin(TAU * MOTOR_GRUNDTON * k * t + k * 0.7) / pow(k, 1.3)
		s += exp(-ph * 18.0) * 0.6  # Zuendknall je Periode
		s += (_rng.randf() * 2.0 - 1.0) * 0.08
		w[i] = s * 0.35
	return _wav(w, true)


## Rauschen: braun (dumpf, fern) oder hell (Regen). Ein- und Ausblenden an den Enden gegen Knacken in der Schleife.
func _rauschen(sekunden: float, braun: bool) -> AudioStreamWAV:
	var n := int(RATE * sekunden)
	var w := PackedFloat32Array()
	w.resize(n)
	var letzter := 0.0
	for i in n:
		var weiss := _rng.randf() * 2.0 - 1.0
		if braun:
			letzter = clampf(letzter + weiss * 0.04, -1.0, 1.0) * 0.995
			w[i] = letzter * 2.5
		else:
			letzter = letzter * 0.55 + weiss * 0.45  # leicht gedaempft: Regen statt Zischen
			w[i] = letzter * 0.9
	var rand := int(RATE * 0.05)
	for i in rand:  # Uebergang am Schleifenende weich zusammenfuehren
		var u := float(i) / rand
		w[n - rand + i] = lerpf(w[n - rand + i], w[i], u)
	return _wav(w, true)


## Vogel: zwei bis vier schnelle Tonlaeufe nach oben oder unten, mit Huellkurve.
func _zwitschern(art: int) -> AudioStreamWAV:
	var noten := 2 + art % 3
	var dauer := 0.09 + 0.03 * art
	var n := int(RATE * (noten * (dauer + 0.05)))
	var w := PackedFloat32Array()
	w.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		var note := int(t / (dauer + 0.05))
		var in_note := t - note * (dauer + 0.05)
		if in_note > dauer:
			w[i] = 0.0
			continue
		var u := in_note / dauer
		var f := lerpf(2600.0 + art * 300.0, 3800.0 - art * 200.0, u if art % 2 == 0 else 1.0 - u)
		phase += TAU * f / RATE
		w[i] = sin(phase) * sin(PI * u) * 0.5
	return _wav(w, false)
