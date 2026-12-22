# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij als Bol niet kan ophouden: broden op de oven, op de toonbank en in een berg tot aan de deur.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
static func tabel() -> Dictionary: return M.tabel().merged({"berg": berg})
static func bouw(e) -> void:
	e.ding("broodberg", [["broodberg", "berg", {"rijen": [[3, 2], [2, 2], [2, 1], [1, 1]]}]], 88, 25, {"als": ["en", ["lot", "door", "bol"], ["niet", "steen_los"]]})
	e.ding("brood_bank", [["brood_bank", "berg", {"rijen": [[3, 1], [2, 1]], "zaad": 3}]], 105, 51, {"y": 24, "d": 10, "als": ["en", ["lot", "door", "bol"], ["niet", "steen_los"]], "schaduw": false})
	e.ding("brood_oven", [["brood_oven", "berg", {"rijen": [[2, 1], [1, 1]], "zaad": 5}]], 14, 21, {"y": 42, "d": 12, "als": ["en", ["lot", "door", "bol"], ["niet", "steen_los"]], "schaduw": false})
	e.ding("brood_vloer", [["brood_vloer", "berg", {"rijen": [[2, 1]], "zaad": 7}]], 41, 48, {"als": ["en", ["lot", "door", "bol"], ["niet", "steen_los"]]})
static func gegevens() -> Dictionary: return {"blok_ook": ["broodberg", "brood_vloer"]}
const STANDEN := [
	{"naam": "Bol bakt maar door", "met": ["broodberg", "brood_bank", "brood_oven", "brood_vloer"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "avond", "avond": true, "met": ["broodberg", "brood_bank", "brood_oven", "brood_vloer"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "gewoon", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]}]

## Een stapel broden. rijen: per laag [aantal naast elkaar, aantal achter elkaar].
static func berg(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var y := 0
	for r: Array in p.rijen:
		for a in int(r[0]):
			for c in int(r[1]):
				var x: float = (a - (r[0] - 1) / 2.0) * 7.6
				var z: float = (c - (r[1] - 1) / 2.0) * 11.0
				var nr := Ruis.heel(a * 3 + c, y, zaad)
				var bol := nr % 3 == 0
				var n := v.size()
				var rij: Array = [Palet.HERFST[1], Palet.HERFST[2], Palet.HERFST[3]] if nr % 4 else [Palet.GEEL[2], Palet.HERFST[1], Palet.HERFST[2]]
				Vorm.ell(v, x, y + 2.6, z, 3.7, 3.2, 3.9 if bol else 5.4, rij[1], {"e": 2.3, "ymin": y})
				for i in range(n, v.size()):
					var q: Dictionary = v[i]
					if q["y"] < y + 2: q["k"] = rij[2]
					elif not bol and posmod(q["z"] - roundi(z) + 1, 4) == 0 and q["y"] > y + 3: q["k"] = Palet.PLEISTER[0]
					elif bol and (q["x"] == roundi(x) or q["z"] == roundi(z)) and q["y"] > y + 4: q["k"] = Palet.PLEISTER[0]
					elif q["y"] >= y + 5: q["k"] = rij[0]
		y += 5
	return v
