# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/portretten/<dier>[@<pak>].png + .json, een vel per portret: <dier>[@<pak>]/<gevoel>/<mond 0|1|2|dicht>, elk 88 x 97. `bak.sh portretten`
## gevoel: neutraal blij sip schrik denkt boos lacht, en slaap voor wie in SLAAP staat. Praten: mond 1, 2, 1, 0 om de 90 tot 130 ms; knipperen: om de 3 tot 5 s
## 120 ms "dicht". De onderkant is recht afgesneden: zet hem op de rand van het tekstvak. Wie er meedoet staat in kern/gasten_rollen.gd.
const Portret := preload("res://kern/portret.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")

static func bak(uit: String) -> void:
	var at := Atlas.new()
	for r in Rollen.alles():
		for g: String in Portret.gevoelens(r[0]):
			for m in ["0", "1", "2", "dicht"]:
				var o := {"gevoel": g, "mond": int(m) if m != "dicht" else 0, "dicht": m == "dicht", "pak": r[2], "vacht": r[3], "trek": r[4]}
				at.zet("%s/%s/%s" % [r[0], g, m], Portret.maak(r[1], o), -44, -96)
	at.bewaar_los(uit, "portretten", 88 * 7 + 8)
