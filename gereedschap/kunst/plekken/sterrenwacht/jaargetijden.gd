# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const REGELS := {
	"alle": {"grond": {"eigen/terras": "steen"}, "bomen": ["ogenstruik"]},
	"winter": {"kaal": ["rolkaart", "kijker", "deur", "planeten", "kip", "maan", "valster", "fonkel", "baken", "deurlamp"], "bedekt": {"steen": 0.44}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst": plek.zet("paddengroep", 118, 62, {"p": {"maat": 0.8}, "los": false, "blok": false})
	if jaar == "lente": plek.zet("krokussen", 118, 62, {"p": {"zaad": 4}, "los": false, "blok": false})
