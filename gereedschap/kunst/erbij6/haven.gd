# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven in aflevering 6: twee woordstenen naast de laars, en Soes ligt op de netten.
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void:
	M.krasje(e, "havenbord")
	M.vreemd_bord(e, "botbord", "dal4", "botbord")
	var q: Vector2 = e.p.voxel(140, 312)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"d": -8, "schaduw": false, "wanneer": M.spoorstand("haven")})

static func gegevens() -> Dictionary: return {"staan": {"gast2": [51, 80, 0]}, "wissel": ["gast2"], "eigen_zit": ["gast2"], "toestanden": M.krasstand(["havenbord", "botbord"])}
const STANDEN := [
	{"naam": "stenen bij de laars", "beeld": {"havenbord": "havenbord_kras", "botbord": "botbord_kras"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"], ["poes@dommel", "gast2", "lig"]]}, {"naam": "avond", "licht": "avond", "weg": ["spoorstenen"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"], ["poes@dommel", "gast2", "lig"]]}]
