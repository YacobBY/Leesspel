# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De boomhut in aflevering 2: de rood-witte bal van Tjilp, en als hij te hoog kaatste een stipje bij de wolken.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const LEVEND := ["bal_tjilp", "maanbal"]
static func tabel() -> Dictionary: return M.tabel().merged({"bal_tjilp": bal, "maanbal": maanbal})

static func bouw(e) -> void:
	e.ding("bal", [["bal", "bal_tjilp", {}]], 79, 26, {"als": ["niet", "bal_maan"]})
	var v: Vector2 = e.p.voxel(158, 60)
	e.ding("maanbal", [["maanbal", "maanbal", {"beeld": 0}], ["maanbal#1", "maanbal", {"beeld": 1}], ["maanbal#2", "maanbal", {"beeld": 2}]], v.x, v.y, {"d": -400, "als": "bal_maan", "schaduw": false})

static func gegevens() -> Dictionary:
	return {"niet_samen": [], "grapjes": [{"id": "maanbal", "ding": "maanbal", "geluid": "schuiffluit_op", "zin": "Daar gaat hij. Dag bal!", "vlak": [142, 44, 34, 34],
		"doet": [{"beeld": "maanbal#1", "ms": 260}, {"beeld": "maanbal#2", "ms": 260}, {"beeld": "maanbal#1", "ms": 260}, {"beeld": "maanbal#2", "ms": 500}, {"deeltjes": "ster"}, {"beeld": "maanbal", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de lijn oefenen", "kleur": "dof", "met": ["bal"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["vogel", "gast"]]},
	{"naam": "de bal is weg", "kleur": "goud", "met": ["maanbal"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vogel", "gast"]]},
	{"naam": "avond", "kleur": "rood", "avond": true, "met": ["maanbal"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vogel", "gast"]]}]

static func bal(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4, 0, 4.3, 4.3, 4.3, Palet.WITHOUT[0], {"e": 2.1})
	for q in v:
		var h := rad_to_deg(atan2(float(q["z"]), float(q["x"]))) + 360.0
		if q["y"] == 8 or q["y"] == 0: q["k"] = Palet.GEEL[2]
		elif int(h / 60.0) % 2 == 0: q["k"] = Palet.ROOD[2]
	return v

## Heel hoog, heel klein. 1 en 2: er kringelen streepjes omheen, hij klimt nog.
static func maanbal(p := {}) -> Art.Plaat:
	var kl := {"r": Palet.ROOD[2], "R": Palet.ROOD[3], "w": Palet.WITHOUT[0], "l": Color("#FFFFFF")}
	return Teken.vel([["...........", "...........", "....rwr....", "...rrwwr...", "...wwrrR...", "....wrR....", "..........."],
		["..l.....l..", "...........", "....wrw....", "l..rrwwr..l", "...wwrrR...", "....rwR....", "..l.....l.."],
		["....rwr....", "...rrwwr...", "...wwrrR...", "....wrR....", ".....l.....", ".....l.....", ".....l....."]][int(p.get("beeld", 0))], kl, -5, -3)
