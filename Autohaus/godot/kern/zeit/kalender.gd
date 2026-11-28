class_name KernKalender
extends RefCounted
## Kalender des Kerns (Kanon welt.kalender). Spieltag 1 = Montag, 1. Oktober, Jahr 1.
## Ein Spieltag umfasst 'faktor' Markttage (Kanon welt.marktzeit, Standard 7).
## Spiegel von tools/kern_ref.datum.


static func datum(spieltag: int, kanon: Dictionary, faktor: int = 7) -> Dictionary:
	var kal: Dictionary = kanon["welt"]["kalender"]
	var n := maxi(1, spieltag)
	var je_monat := int(kal["tage_pro_monat"])
	var je_jahr := int(kal["tage_pro_jahr"])
	var je_woche := int(kal["tage_pro_woche"])
	var monate: Array = kal["monate"]
	var monat_index: int = ((n - 1) / je_monat + monate.find("oktober")) % int(kal["monate_pro_jahr"])
	var monatsname: String = monate[monat_index]
	var jahreszeit := ""
	var zeiten: Dictionary = kal["jahreszeiten"]
	for z in zeiten:
		if monatsname in zeiten[z]:
			jahreszeit = z
			break
	return {
		"spieltag": n,
		"markttag": (n - 1) * faktor,
		"jahr": (n - 1) / je_jahr + 1,
		"monat": monat_index + 1,
		"monatsname": monatsname,
		"tag_im_monat": (n - 1) % je_monat + 1,
		"woche_im_monat": ((n - 1) % je_monat) / je_woche + 1,
		"wochentag": kal["wochentage"][(n - 1) % je_woche],
		"jahreszeit": jahreszeit,
	}


static func spieltag_aus_markttag(markttag: int, faktor: int = 7) -> int:
	return markttag / faktor + 1
