# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## SJABLOON van een portret, hoort bij _sjabloon.gd. Uitleg in kern/dier_portret.gd.

func maten() -> Dictionary:
	return {"oog": [13.0, 57.5, 4.5, 5.0], "mond": [72.0, 7.5], "hoed": [41.0, 22.0], "hals": [82.0, 21.0], "wang": [19.0, 66.0], "lip": 67.0, "trek": ["blos"]}

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [21, 33], "hang": [27, 48], "plat": [26, 41]}.get(st, [22, 37])
		d.bol(44 + s * q[0], q[1], 10, 10, C["d"], {"rand": 0.4})
		d.bol(44 + s * q[0], q[1] + 1, 5.5, 5.5, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 57, 26, 22, C["b"], {"e": 2.5, "val": 4})
	_ogen(m)
	_snuit(44, 69, 13, 9.5, C["l"])
	_neus(44, 63.5, 5.0, 3.6, NEUS)
	_mond(m)
