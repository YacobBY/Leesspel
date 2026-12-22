# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"grond": {"eigen/bloemheuvel": "velden", "eigen/bloemzee": "gras", "eigen/lavendel": "gras", "eigen/weide": "gras", "eigen/weidekant": "gras"}, "bomen": ["oude_boom"],
		"vrucht": {"oude_boom": [Palet.ROOD[2], Palet.ROOD[1]]}},
	"winter": {"kaal": ["schommel"], "dak": {"kraam": 0.8}, "uit": ["bijen", "bij1", "bij2", "vlinder"], "model": {"wei_voor": ["wei_voor", {"bloemen": []}]},
		"strooi": {"wei_wit": [""], "wei_geel": [""], "wei_lila": [""], "wei_roos": [""]}},
	"herfst": {"uit": ["vlinder"], "model": {"wei_voor": ["wei_voor", {"bloemen": []}]}, "strooi": {"wei_wit": ["blad_geel", "wei_wit"], "wei_geel": ["blad_oranje"],
		"wei_lila": ["wei_lila"], "wei_roos": ["blad_rood"]}},
	"lente": {"uit": ["appel"], "strooi": {"wei_lila": ["krokus"], "wei_roos": ["tulp_roze"], "wei_geel": ["narcis"]}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "herfst":
		Model.neer(plek, "pompoenhoop", 26, 280, {"maat": 0.9})
		Model.neer(plek, "paddengroep", 244, 296, {"maat": 0.8})
	if jaar == "lente": Model.bed(plek, ["tulp_rood", "tulp_geel", "narcis"], 34, 330, 12, 9, 14, 640)
	if jaar == "winter": Model.rook(plek, 15, 42, plek.hoogte(17, 38) / 2.0 + 21, 44, 3)
