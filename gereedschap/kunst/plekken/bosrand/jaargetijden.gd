# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bosrand: de reuzenboom kleurt mee, het vingerhoedskruid wordt een hoopje sneeuw (er kan iets achter verstopt liggen, dus weg mag het niet).
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/diep": "schemer", "eigen/wal": ""}, "bomen": ["reus"]},
	"winter": {"uit": ["bij"], "kaal": ["raam", "deur", "wortels"], "model": {"vuurvlieg": ["", {}], "vingerhoed": ["sneeuwpol", {"hoog": 5, "straal": 2.4}]}, "dak": {"paddohuis": 0.7}},
	"herfst": {"wissel": {"vingerhoed": [[Palet.ROZE, Palet.HERFST], [Palet.LILA, Palet.HERFST]]}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		plek.neer("bladerhoop", 100, 238, {"p": {"maat": 0.85, "zaad": 2}, "los": false, "blok": false})
		Model.neer(plek, "paddengroep", 222, 318, {"maat": 0.8, "kleur": "bruin"})
	if jaar == "lente":
		Model.neer(plek, "narcissen", 218, 320, {"zaad": 3})
		Model.neer(plek, "narcissen", 84, 230, {"zaad": 5})
		Model.bed(plek, ["krokus", "krokus_wit", "narcis"], 126, 300, 16, 12, 22, 670)
