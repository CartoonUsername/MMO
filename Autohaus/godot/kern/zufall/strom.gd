class_name KernZufall
extends RefCounted
## Zufall des Kerns: u = hash(seed, strom, anlass, tag, zaehler) in [0, 1) (Kapitel 04, 8.2).
## Kein fortlaufender Generator, den das Neuladen verschieben koennte. Spiegel von
## tools/kern_ref.zufall: erste 7 Bytes von SHA-256, gross-endian, mod 10.000.000.


static func zufall(seed: String, strom: String, anlass: String, tag: int, zaehler: int = 0) -> float:
	var text := "%s|%s|%s|%d|%d" % [seed, strom, anlass, tag, zaehler]
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(text.to_utf8_buffer())
	var roh := ctx.finish()
	var zahl := 0
	for i in 7:
		zahl = zahl * 256 + roh[i]
	return float(zahl % 10000000) / 10000000.0
