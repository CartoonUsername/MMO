class_name KernTrigger
extends RefCounted
## Bedingungen nach dem Kanon-trigger_schema, ausgewertet nur aus dem Protokoll.
## Spiegel von tools/kern_ref.erfuellt (Festlegungen fuer folge und zeitfenster dort).


static func erfuellt(bed: Dictionary, ereignisse: Array, statistiken: Dictionary, heute: int) -> bool:
	var form: String = bed["form"]
	match form:
		"ereignis":
			var n := 0
			for e in ereignisse:
				if e["id"] == bed["ereignis"] and KernStatistik._passt(e, bed.get("filter")):
					n += 1
			return n >= int(bed.get("anzahl", 1))
		"statistik":
			var definition: Dictionary = statistiken[bed["statistik"]]
			var w: Variant = KernStatistik.wert(definition, ereignisse)
			if w == null:
				return false
			if bed.has("min") and int(w) < _als_einheit(bed["min"], definition):
				return false
			if bed.has("max") and int(w) > _als_einheit(bed["max"], definition):
				return false
			return true
		"und":
			for b in bed["bedingungen"]:
				if not erfuellt(b, ereignisse, statistiken, heute):
					return false
			return true
		"oder":
			for b in bed["bedingungen"]:
				if erfuellt(b, ereignisse, statistiken, heute):
					return true
			return false
		"nicht":
			return not erfuellt(bed["bedingung"], ereignisse, statistiken, heute)
		"folge":
			var start := 0
			for b in bed["bedingungen"]:
				var gefunden := -1
				if b["form"] == "ereignis":
					# Gleiches Ergebnis wie die Schleife unten, aber in einem Durchgang: das kleinste Ende,
					# an dem die Anzahl erreicht ist.
					var n := 0
					for i in range(start, ereignisse.size()):
						var e: Dictionary = ereignisse[i]
						if e["id"] == b["ereignis"] and KernStatistik._passt(e, b.get("filter")):
							n += 1
							if n >= int(b.get("anzahl", 1)):
								gefunden = i + 1
								break
				else:
					for ende in range(start + 1, ereignisse.size() + 1):
						if erfuellt(b, ereignisse.slice(start, ende), statistiken, heute):
							gefunden = ende
							break
				if gefunden < 0:
					return false
				start = gefunden
			return true
		"zeitfenster":
			var in_tagen := bed.has("tage")
			var laenge := int(bed["tage"] if in_tagen else bed["markttage"])
			var feld := "tag" if in_tagen else "markttag"
			var jetzt := heute if in_tagen else (heute - 1) * 7
			var erster := 1 if in_tagen else 0
			for ende in range(erster + laenge - 1, jetzt + 1):
				var anfang := ende - laenge + 1
				var fenster: Array = []
				for e in ereignisse:
					if int(e[feld]) >= anfang and int(e[feld]) <= ende:
						fenster.append(e)
				if erfuellt(bed["bedingung"], fenster, statistiken, heute):
					return true
			return false
	assert(false, "unbekannte Form '%s'" % form)
	return false


static func _als_einheit(grenze: Variant, definition: Dictionary) -> int:
	if definition.get("einheit") == "prozent":
		return int(grenze) * 100
	return int(grenze)
