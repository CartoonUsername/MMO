class_name KernRechnen
extends RefCounted
## Gemeinsame Rechenregeln des Kerns. Spiegel von tools/kern_ref.py (teile_gerundet, kanonisch).
## Python round() und GDScript round() runden verschieden - im Kern gilt nur teile_gerundet.


## a / b ganzzahlig, halb weg von null, fuer b > 0.
static func teile_gerundet(a: int, b: int) -> int:
	assert(b > 0, "Nenner muss positiv sein")
	var betrag: int = (2 * absi(a) + b) / (2 * b)
	return -betrag if a < 0 else betrag


## SHA-256 eines Textes als Hex-Zeichenkette.
static func sha256_hex(text: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(text.to_utf8_buffer())
	return ctx.finish().hex_encode()


## Eindeutige Textform fuer Pruefsummen, byte-gleich zu kern_ref.kanonisch().
## Kommazahlen sind verboten (Geld in Cent); ganzzahlige Kommazahlen aus JSON werden als
## Ganzzahl geschrieben, damit ein aus JSON gelesenes Protokoll dieselbe Pruefsumme ergibt.
static func kanonisch(wert: Variant) -> String:
	match typeof(wert):
		TYPE_BOOL:
			return "true" if wert else "false"
		TYPE_NIL:
			return "null"
		TYPE_INT:
			return str(wert)
		TYPE_FLOAT:
			assert(wert == floorf(wert), "Kommazahl im Protokoll: %s" % wert)
			return str(int(wert))
		TYPE_STRING, TYPE_STRING_NAME:
			return _text(str(wert))
		TYPE_ARRAY:
			var teile: PackedStringArray = []
			for w in wert:
				teile.append(kanonisch(w))
			return "[" + ",".join(teile) + "]"
		TYPE_DICTIONARY:
			var schluessel: Array = wert.keys()
			var namen: Array[String] = []
			for s in schluessel:
				namen.append(str(s))
			namen.sort()
			var teile: PackedStringArray = []
			for n in namen:
				teile.append(_text(n) + ":" + kanonisch(wert[n]))
			return "{" + ",".join(teile) + "}"
	assert(false, "Nicht erlaubter Typ im Protokoll: %s" % type_string(typeof(wert)))
	return ""


## JSON-Zeichenkette wie Python json.dumps(..., ensure_ascii=False).
static func _text(s: String) -> String:
	var aus := "\""
	for i in s.length():
		var c := s.unicode_at(i)
		match c:
			0x22: aus += "\\\""
			0x5C: aus += "\\\\"
			0x0A: aus += "\\n"
			0x0D: aus += "\\r"
			0x09: aus += "\\t"
			0x08: aus += "\\b"
			0x0C: aus += "\\f"
			_:
				if c < 0x20:
					aus += "\\u%04x" % c
				else:
					aus += String.chr(c)
	return aus + "\""


## Zahlen gleich behandeln, egal ob als Ganzzahl oder (aus JSON) als Kommazahl gelesen.
static func gleich(a: Variant, b: Variant) -> bool:
	var za := typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
	var zb := typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
	if za and zb:
		return float(a) == float(b)
	return typeof(a) == typeof(b) and a == b


## Wandelt ganzzahlige Kommazahlen aus JSON rekursiv in Ganzzahlen.
static func ganzzahlig(wert: Variant) -> Variant:
	match typeof(wert):
		TYPE_FLOAT:
			return int(wert) if wert == floorf(wert) else wert
		TYPE_ARRAY:
			var neu: Array = []
			for w in wert:
				neu.append(ganzzahlig(w))
			return neu
		TYPE_DICTIONARY:
			var neu := {}
			for k in wert:
				neu[k] = ganzzahlig(wert[k])
			return neu
	return wert
