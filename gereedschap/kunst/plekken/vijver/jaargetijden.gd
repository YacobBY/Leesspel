# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijver in herfst, winter en lente: zie LEESMIJ.md, "Jaargetijden".
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"winter": {"uit": ["vlinder", "libel", "kikker", "vis", "rimpel0", "rimpel1", "rimpel2", "rimpel3"], "wak": [[15, 44, 9.0]], "bomen": ["wilg"], "vast": ["schildpad"], "bedekt": {"zand": 0.96, "steen": 0.9}},
	"herfst": {"uit": ["libel"], "bomen": ["wilg"]},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		plek.zet("bladerhoop", 122, 40, {"p": {"maat": 0.8, "zaad": 4}, "los": false, "blok": false})
		plek.zet("paddengroep", 138, 118, {"p": {"maat": 0.8}, "los": false, "blok": false})
	if jaar == "lente":
		plek.zet("narcissen", 30, 128, {"p": {"zaad": 2}, "los": false, "blok": false})
		plek.zet("krokussen", 150, 122, {"p": {"zaad": 5}, "los": false, "blok": false})
		plek.zet("tulpen", 118, 38, {"p": {"zaad": 2}, "los": false, "blok": false})
