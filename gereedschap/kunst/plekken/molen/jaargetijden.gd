# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen: de bloemenvelden in het dal worden stoppels en akkers, of een witte lappendeken. In de lente is het koren nog groen.
const Palet := preload("res://kern/palet.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/dal": "velden", "eigen/dorp": "dorpje", "eigen/ruine": "", "eigen/lavendel": "gras", "eigen/klaproos": "gras"}},
	"winter": {"uit": ["vlinder", "vlinder_blauw"], "wissel": {"halmen_voor": [[Palet.ROOD, [Jaar.STRO[4], Jaar.STRO[4], Jaar.STRO[5], Jaar.STRO[5], Jaar.STRO[6]]],
		[Palet.GEEL, Jaar.STRO]]}, "kaal": ["molshoop", "muisdeur", "molenslak"], "dun": {"meelzakken": 0.5}},
	"herfst": {"uit": ["vlinder", "vlinder_blauw"], "grond": {"eigen/klaproos": "akker"}, "stof": {"eigen/klaproos": "aarde/akker", "eigen/lavendel": "gras/bos"},
		"wissel": {"halmen_voor": [[Palet.ROOD, Palet.AARDE]]}},
	"lente": {"grond": {"eigen/klaproos": "bollen"}, "stof": {"hooi/stoppel": "gras/wei"}, "wissel": {"halmen_voor": [[Palet.GEEL, Palet.WILG], [Palet.ROOD, Palet.ROZE]]}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "lente":
		for q in [[60, 340, 1], [110, 350, 2], [168, 352, 3]]: Model.bed(plek, ["tulp_rood", "tulp_geel", "tulp_roze", "narcis"], q[0], q[1], 9, 7, 14, 650 + q[2])
		Model.neer(plek, "bloesemboom", 262, 208, {"maat": 0.86, "zaad": 2}, {"d": -40})
		Model.neer(plek, "bloesemboom", 206, 170, {"maat": 0.5, "zaad": 5, "kleur": "wit"})
	if jaar == "herfst":
		Model.neer(plek, "pompoenhoop", 262, 242, {"maat": 0.9})
		Model.neer(plek, "paddengroep", 252, 296, {"maat": 0.7})
