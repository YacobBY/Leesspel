# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wagon staat er het hele jaar. Herfst: blad op het dak en een plas voor de trede. Winter: sneeuw op het dak, pegels aan de rand, een spoor pootjes.
## Lente: bloesem achter het dak en tulpen langs de stoep. Binnen verandert er niets.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"bomen": ["paal", "paalvorm"], "kaal": ["wagonhuis", "deur", "naambord", "haken", "wiel", "perronver"]},
	"winter": {"uit": ["vlinder"], "model": {"zonnebloemen": ["", {}]}, "dun": {"mat": 0.35, "stootblok": 0.6, "trede": 0.5, "bordje": 0.6}, "bedekt": {"hout": 0.46, "steen": 0.6}},
	"herfst": {"model": {"zonnebloemen": ["asterpol", {}]}, "blad": 1.4, "uit": ["vlinder"]},
	"lente": {"bloei": {"loofboom": "roze"}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		plek.vlak(plek.ovaal(103, 77, 5, 3.4).ruw(1.2), "water", {"rand": "aarde/modder", "randbreed": 1.2})
		Model.neer(plek, "bladerhoop", 40, 268, {"maat": 0.8, "zaad": 3})
		Model.neer(plek, "pompoenhoop", 252, 236, {"maat": 0.7})
	if jaar == "winter":
		Model.neer(plek, "sneeuwhoop", 40, 270, {"maat": 0.8, "zaad": 3})
	if jaar == "lente":
		for q in [[34, 262, 1], [62, 276, 2], [90, 291, 3]]: Model.bed(plek, ["tulp_rood", "tulp_geel", "tulp_roze", "narcis"], q[0], q[1], 9, 4, 14, 640 + q[2])
