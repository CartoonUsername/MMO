class_name KernProtokoll
extends RefCounted
## Ereignisprotokoll des Kerns. Jede Wirkung im Spiel wird hier als Kanon-Ereignis
## festgehalten; Erfolge, Quests und Statistiken lesen nur dieses Protokoll (Kapitel 04, 5).
## Spiegel von tools/kern_ref.Protokoll.

var ereignisse: Array = []
var _kanon_ereignisse: Dictionary = {}


func _init(kanon: Dictionary) -> void:
	for e in kanon["ereignisse"]:
		_kanon_ereignisse[e["id"]] = e


## Schreibt ein Ereignis. Unbekannte IDs und Parameter sind Programmierfehler und brechen ab.
func schreibe(tag: int, markttag: int, ereignis_id: String, parameter: Dictionary = {}) -> Dictionary:
	assert(_kanon_ereignisse.has(ereignis_id), "Ereignis '%s' steht nicht im Kanon" % ereignis_id)
	var erlaubt: Dictionary = _kanon_ereignisse.get(ereignis_id, {}).get("parameter", {})
	for name in parameter:
		assert(erlaubt.has(name), "Parameter '%s' gibt es bei '%s' nicht" % [name, ereignis_id])
	var e := {"nr": ereignisse.size() + 1, "tag": tag, "markttag": markttag, "id": ereignis_id,
		"parameter": parameter.duplicate(true)}
	ereignisse.append(e)
	return e


func pruefsumme() -> String:
	return KernRechnen.sha256_hex(KernRechnen.kanonisch(ereignisse))
