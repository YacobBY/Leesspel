# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron in aflevering 6: het spoor van stenen loopt van de kermis naar de mond van de tunnel. Op het bord staat alleen nog een krasje.
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void:
	M.krasje(e, "stationsbord")
	e.tikvlak("hart", [196, 62, 38, 34])                       # het hart boven de tunnel
	var q: Vector2 = e.p.voxel(202, 186)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"d": -8, "schaduw": false, "wanneer": ["niet", "st_p"]})
	for r: Array in [["kermis", 226, 266], ["tunnel", 176, 214]]:
		q = e.p.voxel(r[1], r[2])
		e.ding("kiezels" if r[0] == "kermis" else "kiezels_" + r[0], [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["niet", "woorden_thuis"]})
static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["stationsbord"])}
const STANDEN := [
	{"naam": "de stenen voor de tunnel", "beeld": {"stationsbord": "stationsbord_kras", "hoorn": "hoorn_recht"}, "weg": ["hoopje"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "avond, na het slot", "licht": "avond", "beeld": {"hoorn": "hoorn_recht"}, "weg": ["hoopje", "spoorstenen", "kiezels", "kiezels_tunnel"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"]]}]
