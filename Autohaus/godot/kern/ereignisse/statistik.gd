class_name KernStatistik
extends RefCounted
## Statistiken aus dem Ereignisprotokoll (Kanon statistiken). Spiegel von tools/kern_ref.statistik.
## Rueckgabe null, wenn der Wert (noch) nicht berechenbar ist.


static func _passt(e: Dictionary, filter: Variant) -> bool:
	if typeof(filter) != TYPE_DICTIONARY:
		return true
	for k in filter:
		if not KernRechnen.gleich(e["parameter"].get(k), filter[k]):
			return false
	return true


static func wert(definition: Dictionary, ereignisse: Array) -> Variant:
	var art: String = definition["art"]
	var quellen: Array = definition["aus_ereignissen"]
	var bezug: String = definition.get("bezug", "") if definition.get("bezug") != null else ""
	var passend: Array = []
	for e in ereignisse:
		if e["id"] in quellen and _passt(e, definition.get("filter")):
			passend.append(e)
	if art == "zaehler":
		return passend.size()
	if (art == "summe" or art == "maximum") and bezug == "":
		return null  # ohne Bezugsfeld nicht berechenbar - nie stillschweigend 0
	var werte: Array[int] = []
	if bezug != "":
		for e in passend:
			var w: Variant = e["parameter"].get(bezug)
			if typeof(w) == TYPE_INT or (typeof(w) == TYPE_FLOAT and w == floorf(w)):
				werte.append(int(w))
	match art:
		"summe":
			var s := 0
			for w in werte:
				s += w
			return s
		"maximum":
			if werte.is_empty():
				return null
			var m: int = werte[0]
			for w in werte:
				m = maxi(m, w)
			return m
		"verhaeltnis":
			if bezug != "":
				if werte.is_empty():
					return null
				var s := 0
				for w in werte:
					s += w
				return KernRechnen.teile_gerundet(s, werte.size())
			if quellen.size() == 2:
				var oben := 0
				var unten := 0
				for e in passend:
					if e["id"] == quellen[0]:
						oben += 1
					else:
						unten += 1
				if unten == 0:
					return null
				return KernRechnen.teile_gerundet(oben * 10000, unten)
			return null
		"serie":
			if quellen.size() != 2:
				return null
			var beste := 0
			var lauf := 0
			for e in passend:
				if e["id"] == quellen[0]:
					lauf += 1
					beste = maxi(beste, lauf)
				else:
					lauf = 0
			return beste
	assert(false, "unbekannte Statistik-Art '%s'" % art)
	return null
