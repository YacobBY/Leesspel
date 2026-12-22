# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het oude kasteel. Steen is in de winter al licht, dus er ligt weinig sneeuw op: anders zie je de troon en de ridder niet meer.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"bomen": ["toren", "ringmuur", "trap_nergens"], "grond": {"eigen/zaal": "steen", "eigen/loper": "", "eigen/sneeuwberg": "", "eigen/sterrenberg": "", "eigen/wolkenzee": ""},
		"bloei": {"toren": "roze", "ringmuur": "wit", "trap_nergens": "roze"}},
	"winter": {"bedekt": {"steen": 0.36}, "kaal": ["torendeur", "torenlamp"], "strooi": {"hei": ["dor_klein", ""], "hei_klein": [""], "hei_licht": [""]}, "dun": {"troon": 0.24,
		"harnas": 0.36, "zuil_om": 0.42},
		"spaar": [Color("#E47C6C"), Palet.GEEL[3]]},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		Model.neer(plek, "bladerhoop", 104, 236, {"maat": 0.75, "zaad": 4})
		Model.neer(plek, "paddengroep", 62, 344, {"maat": 0.7})
	if jaar == "lente":
		Model.neer(plek, "narcissen", 112, 232, {"zaad": 2})
		Model.neer(plek, "tulpen", 54, 330, {"zaad": 4})
