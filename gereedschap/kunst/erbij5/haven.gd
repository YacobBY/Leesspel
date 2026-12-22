# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven in aflevering 5: post op de kade, en soms een kikker in de laars van de vis.
const M := preload("res://erbij5/_modellen.gd")
const WEG := []
static func tabel() -> Dictionary: return M.tabel()

static func bouw(e) -> void:
	e.van("kikkers", "boem", ["boem/kop#0"], 113, 97, {"y": 13, "d": 3, "vlak": [147, 250, 40, 34], "als": ["en", ["lot", "water", "haven"], ["niet", "boem_mee"]]})
	var q: Vector2 = e.v(99, 325)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 178, 243)

static func gegevens() -> Dictionary:
	return {"niet_samen": ["plas", "boem"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(), M.plasgrap()]}

const STANDEN := [
	{"naam": "Boem in de laars", "met": ["brievenhoop", "boem"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]},
	{"naam": "avond, dans in de regen", "avond": true, "nat": true, "met": ["brievenhoop", "plas"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast", "juichA"], ["pinguin", "gast2", "juichA"]]},
	{"naam": "de ochtend erna", "met": ["plas"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]}]
