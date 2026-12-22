# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt. In de winter branden overdag de lampen achter de ramen, en het plein is half geveegd. In de lente staat alles vol bloembakken.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/plein": "steen", "eigen/stoep": "steen"}},
	"winter": {"uit": ["vlinder"], "model": {"gevel": ["gevel", {"nacht": true}]}, "bedekt": {"steen": 0.44}, "strooi": {"confetti_r": [""], "confetti_b": [""], "confetti_y": [""],
		"confetti_p": [""]},
		"kaal": ["haan", "luiken", "drup", "kazen"], "dak": {"kraam": 0.95}, "dun": {"hoedenkar": 0.30}},
	"herfst": {"uit": ["vlinder"], "blad": 1.6, "strooi": {"confetti_r": ["blad_rood"], "confetti_b": ["blad_groot"], "confetti_y": ["blad_groot_y"], "confetti_p": ["blad_oranje"]}},
	"lente": {"model": {"kraam": ["kraam", {"tulpen": true}], "marktput": ["marktput", {"tulpen": true}]}, "strooi": {"confetti_b": ["blaadje_wit"], "confetti_r": ["blaadje_roze"],
		"confetti_p": ["blaadje_roze"]}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		plek.zet("pompoenhoop", 49, 119, {"p": {"maat": 1.0}, "los": false, "blok": false})
		Model.neer(plek, "bladerhoop", 206, 262, {"maat": 0.7, "zaad": 3})
	if jaar == "lente":
		Model.neer(plek, "bloesemboom", 144, 112, {"maat": 0.62, "zaad": 2}, {"schaduw": false})
		plek.zet("lentebak", 49, 118, {"p": {"draai": 1, "lang": 20, "rij": Palet.BLAUW}, "los": false, "blok": false})
