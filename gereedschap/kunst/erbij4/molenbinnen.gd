# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## In de molen in aflevering 4 (uitstapje): de molenaar slaapt op een bed van meelzakken; bij elke zucht stuift er wat meel op.
const N := preload("res://erbij4/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel().merged({"zakbed": zakbed})
static func bouw(e) -> void:
	e.ding("zakbed", [["zakbed", "zakbed", {}]], 78, 55, {"d": -16, "wanneer": ["niet", "zon_op"]})
static func gegevens() -> Dictionary: return {"staan": {"gast": [73, 50, 3]}, "eigen_zit": ["gast"], "blok_ook": ["zakbed"], "grapjes": [{"id": "zakbed", "ding": "zakbed", "geluid": "pfff", "zin": "Zzz. Meel. Hatsjie. Zzz.", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"geluid": "nies"}, {"hop": 3}]}]}
const STANDEN := [
	{"naam": "de molenaar slaapt op de zakken", "lamp": ["speler", "gast"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["poes@molenaar", "gast", "slaaptA"]]}]

## Drie volle zakken plat naast elkaar, met een touwtje om de hals.
static func zakbed(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[0, -7, 1], [1, 0, 2], [-1, 7, 3]]:
		var n := v.size()
		Vorm.ell(v, q[0], 2.6, q[1], 11.0, 3.2, 4.4, Palet.ZAND[1], {"e": 3.0, "ymin": 0})
		Vorm.spikkel(v, n, [Palet.ZAND[0], Palet.ZAND[2]], 0.28, q[2])
		Vorm.cil(v, q[0] + 11, 2, q[1], 1.6, 2, Palet.ROOD[2])
		Vorm.ell(v, q[0] + 13, 2.6, q[1], 1.8, 2.0, 2.4, Palet.ZAND[1])
	return v
