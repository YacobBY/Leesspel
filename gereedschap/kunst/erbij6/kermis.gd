# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kermis in aflevering 6: twee woordstenen onder het bord, en kiezels naar het perron.
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void:
	M.krasje(e, "kermisbord")
	var q: Vector2 = e.p.voxel(76, 200)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"d": -8, "schaduw": false, "wanneer": M.spoorstand("kermis")})
	q = e.p.voxel(42, 206)
	e.ding("kiezels", [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["niet", "woorden_thuis"]})
static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["kermisbord"])}
const STANDEN := [
	{"naam": "stenen onder het bord", "beeld": {"kermisbord": "kermisbord_kras"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast"]]}, {"naam": "avond", "licht": "avond", "weg": ["spoorstenen", "kiezels"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast"]]}]
