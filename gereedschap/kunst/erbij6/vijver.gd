# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijver in aflevering 6: twee woordstenen op de steiger, en kiezels naar de haven.
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void:
	var q: Vector2 = e.p.voxel(90, 238)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"y": 1, "d": 18, "schaduw": false, "wanneer": M.spoorstand("vijver")})
	q = e.p.voxel(226, 298)
	e.ding("kiezels", [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["en", ["niet", "woorden_thuis"], ["lot", "spoor", ["vijver", "haven"]]]})
static func gegevens() -> Dictionary: return {}
const STANDEN := [
	{"naam": "stenen op de steiger", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]}, {"naam": "avond", "licht": "avond", "weg": ["spoorstenen", "kiezels"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]}]
