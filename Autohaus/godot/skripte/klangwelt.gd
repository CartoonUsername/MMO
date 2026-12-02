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
