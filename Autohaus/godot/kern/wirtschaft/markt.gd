class_name KernMarkt
extends RefCounted
## Marktzustand: Marktindex je Segment, benannte Ursachen, Trend (K1). Spiegel von
## tools/preissim.Markt. Zufall nur ueber den Seed (SHA-256, wie preissim._samen).

var seed: String
var modell: Dictionary
var kanon: Dictionary
var markttage: int
var _ursachen: Array = []
var _grundwelle: Dictionary = {}


func _init(p_seed: String, p_modell: Dictionary, p_kanon: Dictionary, p_markttage: int = 2352 * 4) -> void:
	seed = p_seed
	modell = p_modell
	kanon = p_kanon
	markttage = p_markttage
	_ursachen = _baue_ursachen()
	_grundwelle = _baue_grundwelle()


## Spiegel von preissim._samen: SHA-256 von "teil|teil|...", erste 7 Bytes gross-endian.
static func samen(teile: Array) -> int:
	var texte: PackedStringArray = []
	for t in teile:
		texte.append(str(t))
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update("|".join(texte).to_utf8_buffer())
	var roh := ctx.finish()
	var zahl := 0
	for i in 7:
		zahl = zahl * 256 + roh[i]
	return zahl


static func gleichverteilt(teile: Array) -> float:
	return float(samen(teile) % 10000000) / 10000000.0


func _baue_ursachen() -> Array:
	var cfg: Dictionary = modell["marktindex"]
	var marktjahre: float = float(markttage) / float(modell["zeit"]["markttage_je_marktjahr"])
	var plan: Array = []
	var lfd := 0
	for ursache in cfg["ursachen"]:
		var anzahl := maxi(0, int(floor(float(ursache["haeufigkeit_je_marktjahr"]) * marktjahre + 0.5)))
		for i in anzahl:
			var u1 := gleichverteilt([seed, "ursache", ursache["id"], i, "start"])
			var u2 := gleichverteilt([seed, "ursache", ursache["id"], i, "dauer"])
			var start := int(u1 * maxi(1, markttage))
			var d_min: float = ursache["dauer_markttage"][0]
			var d_max: float = ursache["dauer_markttage"][1]
			var dauer := int(d_min + u2 * (d_max - d_min))
			var marke: Variant = null
			if ursache["wirkung"].has("marke"):
				var marken: Array = kanon["marken"].keys()
				marke = marken[samen([seed, ursache["id"], i, "marke"]) % marken.size()]
			plan.append({"id": ursache["id"], "start": start, "ende": start + dauer,
				"wirkung": ursache["wirkung"], "marke": marke, "_lfd": lfd})
			lfd += 1
	# Stabil wie Pythons sort(): erst Beginn, bei Gleichstand die Entstehungsreihenfolge.
	plan.sort_custom(func(a, b): return a["start"] < b["start"] or (a["start"] == b["start"] and a["_lfd"] < b["_lfd"]))
	return plan


func aktive_ursachen(markttag: int) -> Array:
	var aktiv: Array = []
	for u in _ursachen:
		if u["start"] <= markttag and markttag < u["ende"]:
			aktiv.append(u)
	return aktiv.slice(0, int(modell["marktindex"]["max_gleichzeitig"]))


func _baue_grundwelle() -> Dictionary:
	var cfg: Dictionary = modell["marktindex"]
	var schritt: float = float(cfg["grundschwankung"]) / 4.0
	var unten: float = cfg["grenzen"][0]
	var oben: float = cfg["grenzen"][1]
	var wochen: int = markttage / 7 + 2
	var welle := {}
	for segment in kanon["segmente"]:
		var werte: Array[float] = [1.0]
		for w in range(1, wochen):
			var u := gleichverteilt([seed, "welle", segment, w])
			var vorher: float = werte[-1]
			var neu := vorher + (u - 0.5) * 2 * schritt + (1.0 - vorher) * 0.08
			werte.append(minf(oben, maxf(unten, neu)))
		welle[segment] = werte
	return welle


func index(segment: String, markttag: int, marke: Variant = null) -> Dictionary:
	var cfg: Dictionary = modell["marktindex"]
	var reihe: Array = _grundwelle[segment]
	var wert: float = reihe[mini(markttag / 7, reihe.size() - 1)]
	var gruende: Array = []
	for u in aktive_ursachen(markttag):
		var w: Dictionary = u["wirkung"]
		var delta := 0.0
		if w.has("alle"):
			delta += float(w["alle"])
		if w.has(segment):
			delta += float(w[segment])
		if w.has("marke") and marke != null and u["marke"] == marke:
			delta += float(w["marke"])
		if delta != 0.0:
			wert += delta
			gruende.append(u["id"])
	return {"wert": minf(float(cfg["grenzen"][1]), maxf(float(cfg["grenzen"][0]), wert)), "ursachen": gruende}


func index_antrieb(antrieb: String, markttag: int) -> float:
	var wert := 1.0
	for u in aktive_ursachen(markttag):
		if u["wirkung"].has(antrieb):
			wert += float(u["wirkung"][antrieb])
	var g: Array = modell["marktindex"]["grenzen"]
	return minf(float(g[1]), maxf(float(g[0]), wert))


## Eigene Verkaeufe und Kaeufe (Saettigung, Einkaufsaufschlag), wie preissim.Markt.
var eigene_verkaeufe: Dictionary = {}
var eigene_kaeufe: Dictionary = {}
var saettigungsmeldungen := 0


func melde_verkauf(segment: String, region: String, markttag: int) -> void:
	var schluessel := segment + "|" + region
	if not eigene_verkaeufe.has(schluessel):
		eigene_verkaeufe[schluessel] = []
	eigene_verkaeufe[schluessel].append(markttag)


func melde_kauf(segment: String, markttag: int) -> void:
	if not eigene_kaeufe.has(segment):
		eigene_kaeufe[segment] = []
	eigene_kaeufe[segment].append(markttag)


func saettigung(segment: String, region: String, markttag: int) -> float:
	var cfg: Dictionary = modell["exploitschutz"]
	var fenster := int(cfg["marktsaettigung_fenster_markttage"])
	var verkaeufe := 0
	for t in eigene_verkaeufe.get(segment + "|" + region, []):
		if markttag - fenster < t and t <= markttag:
			verkaeufe += 1
	var tiefe := float(modell["nachfrage"]["markttiefe_je_marktmonat"].get(segment, 20))
	var regionsanteil := float(modell["region"]["nachfrage_grundfaktor"].get(region, 1.0)) / 4.0
	var tiefe_region := maxf(1.0, tiefe * regionsanteil)
	var faktor := 1.0 / (1.0 + float(cfg["marktsaettigung_k"]) * verkaeufe / tiefe_region)
	if faktor < 0.9:
		saettigungsmeldungen += 1
	return maxf(float(cfg["marktsaettigung_untergrenze"]), faktor)


func einkaufsaufschlag(segment: String, markttag: int) -> float:
	var cfg: Dictionary = modell["einkauf"]["einkaufsaufschlag_bei_eigener_nachfrage"]
	var kaeufe := 0
	for t in eigene_kaeufe.get(segment, []):
		if markttag - 28 < t and t <= markttag:
			kaeufe += 1
	return minf(float(cfg["deckel"]), float(cfg["je_eigener_kauf_28_markttage"]) * kaeufe)


func trend(segment: String, spieljahr: int) -> float:
	var cfg: Dictionary = modell["nachfrage"]
	var jahres: float = float(cfg["segmenttrend_je_spieljahr"].get(segment, 0.0))
	var g: Array = cfg["trend_deckel"]
	return minf(float(g[1]), maxf(float(g[0]), pow(1.0 + jahres, maxi(0, spieljahr - 1))))
