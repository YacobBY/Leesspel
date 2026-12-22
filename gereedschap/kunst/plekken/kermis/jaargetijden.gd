# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kermis gaat het hele jaar door: de suikerspin blijft roze, ook als het sneeuwt.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/plein": "pad"}},
	"winter": {"dak": {"tent": 0.72, "molendak": 0.70, "suikerwagen": 0.8, "kermisbord": 0.4}, "kaal": ["suikerspin", "draaimolen", "tentdeur", "daklampjes"]},
	"herfst": {"blad": 1.3},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "lente":
		plek.zet("bloemkrans", plek.MOLEN[0], plek.MOLEN[1], {"p": {"straal": 25.0, "van": -30.0, "tot": 125.0, "rijen": 1}, "los": false, "blok": false})
		plek.zet("bloemkrans", plek.MOLEN[0], plek.MOLEN[1], {"p": {"straal": 25.0, "van": 325.0, "rijen": 1}, "los": false, "blok": false})
		Model.neer(plek, "bloesemkuip", 16, 172, {"maat": 1.1, "zaad": 3})
		Model.neer(plek, "bloesemkuip", 58, 344, {"maat": 1.0, "zaad": 5, "kleur": "wit", "rij": Palet.LILA})
	if jaar == "herfst":
		Model.neer(plek, "pompoenhoop", 14, 160, {"maat": 1.0})
		Model.neer(plek, "bladerhoop", 100, 338, {"maat": 0.9, "zaad": 2})
