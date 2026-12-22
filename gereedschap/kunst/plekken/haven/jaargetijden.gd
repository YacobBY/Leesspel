# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven. Weinig groen: in de lente heeft de schipper kisten vol tulpen gelost, in de herfst trekken er ganzen over.
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/kaap": "verte"}, "bomen": ["walvis"], "bloei": {"walvis": "roze"}},
	"winter": {"kaal": ["bootogen", "was", "tros", "haak", "laars", "viskrat"], "dak": {"boei": 0.6}, "dun": {"nethoop": 0.4}},
	"lente": {"model": {"nethoop": ["tulpenkisten", {}]}},
	"herfst": {"blad": 1.2},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "lente":
		Model.neer(plek, "bloesemkuip", 256, 194, {"maat": 0.9, "zaad": 2})
		for q in [[36, 306, 1], [22, 322, 2], [110, 340, 3]]: Model.bed(plek, ["tulp_rood", "tulp_geel", "tulp_roze", "narcis"], q[0], q[1], 9, 7, 14, 610 + q[2])
	if jaar == "herfst":
		Model.ganzen(plek, 150, 34)
		plek.zet("paddengroep", 76, 170, {"p": {"maat": 0.6}, "los": false, "blok": false})
