extends Node3D
## Pruefstand fuer die Fahrphysik (AP24): jeder Fahrzeugtyp faehrt auf einer flachen Ebene mit Vollgas,
## gemessen werden 0-100 km/h, Hoechstgeschwindigkeit nach 60 s und der Bremsweg aus 100 km/h. Dazu ein
## Wagen mit Getriebe Stufe 5 (zaehes Schalten). Ausgabe als Zeilen "FAHRTEST ...", danach Ende.
## Aufruf: godot --headless --path . res://szenen/fahrtest.tscn

const DT := 1.0 / 60.0


func _ready() -> void:
	var boden := StaticBody3D.new()
	var form := CollisionShape3D.new()
	var ebene := BoxShape3D.new()
	ebene.size = Vector3(400, 1, 8000)
	form.shape = ebene
	form.position = Vector3(0, -0.5, 3000)
	boden.add_child(form)
	add_child(boden)
	_messe.call_deferred()


func _messe() -> void:
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var faelle: Array = []
	for k in typen:
		if not OS.get_cmdline_user_args().has("--verlauf") or k == "kompaktklasse":
			faelle.append([k, {}])
	if OS.get_cmdline_user_args().has("--verlauf"):
		faelle = [faelle[0]]
	faelle.append(["kompaktklasse", {"getriebe": 5}])
	faelle.append(["kompaktklasse", {"motor": 5}])
	faelle.append(["kompaktklasse", {"bremsen": 5}])
	for f in faelle:
		var auto := FahrbaresAuto.erzeuge(typen[f[0]], Color.WHITE, f[1], f[0])
		add_child(auto)
		auto.setze(Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0)))
		for i in 30:
			await get_tree().physics_frame
		auto.gas = 1.0
		var t := 0.0
		var t100 := -1.0
		var vmax := 0.0
		var gaenge := 0
		var gang_vorher := 1
		while t < 45.0:
			await get_tree().physics_frame
			t += DT
			var kmh := auto.tempo_kmh()
			vmax = maxf(vmax, kmh)
			if t100 < 0.0 and kmh >= 100.0:
				t100 = t
			if OS.get_cmdline_user_args().has("--verlauf") and fmod(t, 1.0) < DT:
				print("VERLAUF t=%.0f kmh=%.0f gang=%d u=%.0f kraft=%.0f skid=%.2f" % [t, kmh, auto.antrieb.gang,
					auto.antrieb.drehzahl, auto.engine_force, (auto._raeder_zug[0] as VehicleWheel3D).get_skidinfo()])
			if auto.antrieb.gang != gang_vorher:
				gaenge += 1
				gang_vorher = auto.antrieb.gang
		# Bremsweg aus 100 km/h
		auto.gas = 0.0
		var start := auto.global_position
		while auto.tempo_kmh() > 101.0:
			await get_tree().physics_frame
		start = auto.global_position
		auto.bremse = 1.0
		var tb := 0.0
		while auto.linear_velocity.dot(auto.global_transform.basis.z) > 0.3 and tb < 20.0:  # bis zum Stillstand
			await get_tree().physics_frame
			tb += DT
			if OS.get_cmdline_user_args().has("--bremsverlauf") and fmod(tb, 0.25) < DT:
				print("BREMS %s t=%.2f v=%.1f weg=%.1f gang=%d yaw=%.2f" % [f[0], tb, auto.linear_velocity.dot(auto.global_transform.basis.z),
					auto.global_position.distance_to(start), auto.antrieb.gang, auto.global_transform.basis.z.x])
		var weg := auto.global_position.distance_to(start)
		print("FAHRTEST %s %s 0-100=%.1fs vmax=%dkmh bremsweg=%.0fm gangwechsel=%d gang=%s aufrecht=%s" % [f[0],
			JSON.stringify(f[1]), t100, int(vmax), weg, gaenge, auto.gang_text(), str(auto.global_transform.basis.y.y > 0.8)])
		auto.queue_free()
		await get_tree().physics_frame
	print("FAHRTEST-FERTIG")
	get_tree().quit()
