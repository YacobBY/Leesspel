# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De moestuin in aflevering 6: twee woordstenen naast de molshoop, en een bord zonder eerste regel.
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void:
	M.krasje(e, "tuinbord")
	M.vreemd_bord(e, "soepbord", "dal5", "soepbord")
	var q: Vector2 = e.p.voxel(60, 318)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"d": -8, "schaduw": false, "wanneer": M.spoorstand("moestuin")})

static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["tuinbord", "soepbord"])}
const STANDEN := [
	{"naam": "stenen bij de molshoop", "beeld": {"tuinbord": "tuinbord_kras", "soepbord": "soepbord_kras"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]}, {"naam": "avond", "licht": "avond", "weg": ["spoorstenen"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]}]
