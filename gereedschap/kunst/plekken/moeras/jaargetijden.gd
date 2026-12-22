# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het moeras: de thee vriest dicht, groen als munt; om het kopje blijft een wak. Kikkers houden hun winterslaap.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/wilgen": "wilg", "eigen/plaggen": "gras", "eigen/thee": "water"}, "bomen": ["wilg_dichtbij", "slierten", "kromtak"]},
	"winter": {"uit": ["koor"], "laat": ["koor", "reiger", "koord", "zakje"], "dak": {"theehut": 0.5}, "wak": [[88, 24, 6.0]], "vast": ["knuppels"], "ijs": Color("#8FC9BC"),
		"dun": {"knuppels": 0.45, "kopje": 0.4}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst": Model.neer(plek, "paddengroep", 196, 352, {"maat": 0.8})
	if jaar == "lente":
		Model.neer(plek, "narcissen", 190, 354, {"zaad": 2})
		Model.bed(plek, ["krokus", "narcis", "krokus_wit"], 120, 346, 14, 9, 14, 630)
