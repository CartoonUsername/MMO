extends Testfall
## Grundlagen: der Testlaeufer selbst und die Datenkopie (M1, ap_testlaeufer, ap_datenkopie).


func test_pruefhelfer_melden_abweichungen() -> void:
	var probe := Testfall.new()
	probe.aktueller_test = "probe"
	probe.pruefe_gleich(1, 2)
	probe.pruefe_wahr(false)
	probe.pruefe_nahe(1.0, 1.5, 0.1)
	pruefe_gleich(probe.fehler.size(), 3, "drei absichtliche Abweichungen muessen gemeldet werden")


func test_pruefhelfer_schweigen_bei_gleichheit() -> void:
	var probe := Testfall.new()
	probe.pruefe_gleich(3, 3.0)
	probe.pruefe_gleich("a", "a")
	probe.pruefe_nahe(1.0, 1.05, 0.1)
	pruefe_gleich(probe.fehler.size(), 0)


func test_kern_kopie_hat_ueberall_die_manifest_pruefsumme() -> void:
	var manifest: Variant = lade_json("res://daten/kern/manifest.json")
	if manifest == null:
		return
	var dateien: Dictionary = manifest["dateien"]
	pruefe_wahr(dateien.size() >= 10, "erwartet mindestens zehn Kern-Dateien")
	for name in dateien:
		pruefe_gleich(FileAccess.get_sha256("res://daten/kern/" + name), dateien[name]["sha256"], name)
