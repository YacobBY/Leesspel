# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het station. De bloembak heeft in elk jaargetijde iets anders: tulpen, asters of hulst.
const Palet := preload("res://kern/palet.gd")
const HULST := [Color("#6FA184"), Color("#5E9474"), Color("#4F8068"), Color("#4F8068"), Color("#46735F"), Color("#46735F")]
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/perron": "steen", "eigen/spoor": "steen:0.22"}},
	"winter": {"model": {"stationshuis": ["stationshuis", {"nacht": true}], "tulpenbak": ["tulpenbak", {"plant": "hulst"}]}, "kaal": ["klokplaat", "wisselstand"],
		"bedekt": {"steen": 0.42}, "dun": {"loco": 0.52, "tulpenbak": 0.5, "wagon": 0.62}, "wissel": {"stationshuis": [[Palet.ROZE, HULST]]}},
	"herfst": {"wissel": {"stationshuis": [[Palet.ROZE, Palet.HERFST]]}, "model": {"tulpenbak": ["tulpenbak", {"plant": "aster"}]}, "blad": 1.3},
	"lente": {"bloei": {"struik": "roze"}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		plek.zet("bladerhoop", 96, 163, {"p": {"maat": 0.8, "zaad": 2}, "los": false, "blok": false})
		plek.zet("pompoenhoop", 18, 83, {"p": {"maat": 0.8}, "los": false, "blok": false})
	if jaar == "lente":
		plek.zet("bloesemboom", 42, -26, {"p": {"maat": 0.62, "zaad": 3}, "los": false, "blok": false, "d": -24})
		plek.zet("bloesemkuip", 22, 74, {"p": {"maat": 0.9, "zaad": 1}, "los": false, "blok": false})
		for q in [[120, 336, 1], [168, 346, 2], [84, 350, 3], [140, 356, 4]]: Model.bed(plek, ["tulp_rood", "tulp_geel", "tulp_roze", "narcis"], q[0], q[1], 11, 9, 14, 600 + q[2])
