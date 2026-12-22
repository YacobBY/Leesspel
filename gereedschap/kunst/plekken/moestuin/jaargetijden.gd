# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De moestuin. De reuzenpompoen is in de lente nog groen.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"bomen": ["pruimenboom", "bonentent"], "vrucht": {"pruimenboom": [Palet.LILA[4]]}},
	"winter": {"uit": ["koolwit", "bij", "druppel"], "spaar": [Color("#6B6482"), Color("#585270")], "kaal": ["lampje"], "dun": {"pompoen": 0.50, "bonentent": 0.62}, "vast": ["kas"],
		"dak": {"kas": 0.62}, "bedekt": {"steen": 0.3}},
	"herfst": {"uit": ["koolwit"], "blad": 1.2},
	"lente": {"wissel": {"pompoen": [[Palet.HERFST, Palet.WILG]]}, "bloei": {"pruimenboom": "roze", "bonentent": "geen"}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "winter": plek.zet("sneeuwhoop", 20, 82, {"p": {"maat": 0.7}, "los": false, "blok": false})
	if jaar == "lente":
		Model.neer(plek, "tulpen", 250, 246, {"zaad": 4, "n": 12})
		Model.neer(plek, "narcissen", 210, 252, {"zaad": 2})
		Model.bed(plek, ["tulp_rood", "tulp_geel", "narcis", "krokus"], 126, 322, 10, 10, 16, 660)
	if jaar == "herfst":
		plek.zet("bladerhoop", 70, 0, {"p": {"maat": 0.8, "zaad": 2}, "los": false, "blok": false})
		Model.neer(plek, "pompoenhoop", 252, 238, {"maat": 1.0})
