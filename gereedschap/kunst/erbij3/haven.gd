# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven in aflevering 3: Soes ligt buiten op haar kussen met een kruik eronder, en in de boot van Roest sneeuwt het (ook een binnen).
const N := preload("res://erbij3/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const TOT := ["niet", "sneeuw_buiten"]
const LEVEND := ["ruimsneeuw"]

static func tabel() -> Dictionary: return {"kussen": kussen, "ruimsneeuw": ruimsneeuw}

static func bouw(e) -> void:
	e.ding("kussen", [["kussen", "kussen", {}], ["kussen#1", "kussen", {"beeld": 1}]], 95, 66, {"d": -14, "wanneer": ["niet", "sleep_klaar"]})      # zolang zij erop ligt
	var boot: Dictionary = e.p.dingen.filter(func(d): return d.id == "boot")[0]
	var l: Array = []
	for i in 4: l.append(["ruimsneeuw#%d" % i, "ruimsneeuw", {"beeld": i}])
	e.ding("ruimsneeuw", l, boot.x, boot.z, {"y": boot.y, "d": 0.5, "lus": 4, "ms": boot.ms, "schaduw": false, "wanneer": TOT})

static func gegevens() -> Dictionary:
	return {"staan": {"kussen": [95, 66, 3]}, "eigen_zit": [], "grapjes": [
		{"id": "ruimsneeuw", "ding": "ruimsneeuw", "geluid": "plof", "zin": "Er ligt sneeuw in mijn buik. Dat kietelt.", "doet": [{"schud": 2}, {"deeltjes": "sneeuw"}, {"wacht": 300}, {"deeltjes": "sneeuw"}, {"schud": 1}]}]}

const STANDEN := [
	{"naam": "het is net koud", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"], ["poes@dommel", "kussen", "lig"]]},
	{"naam": "het kussen en de kruik", "kleur": "rood", "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]},
	{"naam": "winter, avond", "jaar": "winter", "avond": true, "weg": ["kussen", "ruimsneeuw"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]}]

## Het blauwe kussen van Soes, met kwastjes aan de hoeken; een rode kruik steekt er half onderuit. beeld 1: het kussen is ingedeukt.
static func kussen(p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2.6, 0, 11.0, 2.8, 9.4, Palet.BLAUW[2], {"e": 3.0, "ymin": 0})
	for q in v:
		if q["y"] < 2: q["k"] = Palet.BLAUW[4]
		elif q["y"] == 2: q["k"] = Palet.GEEL[2]
		elif (q["x"] + q["z"] + 40) % 6 == 0 and (q["x"] - q["z"] + 40) % 6 == 0: q["k"] = Palet.GEEL[1]
		elif q["y"] >= 5: q["k"] = Palet.BLAUW[1]
	if p.get("beeld", 0) == 1: v = v.filter(func(q): return q["y"] < 5 or Vector2(q["x"], q["z"]).length() > 6.0)
	for q in [[-10, -8], [9, -8], [-10, 8], [9, 8]]:
		Vorm.bx(v, q[0], 1, q[1], 2, 2, 2, Palet.GEEL[2])
		Vorm.bx(v, q[0] + signi(q[0]), 0, q[1] + signi(q[1]), 1, 1, 1, Palet.GEEL[3])
	Vorm.ell(v, 5, 1.6, 11, 4.6, 1.8, 2.4, Palet.ROOD[2], {"e": 2.6, "ymin": 0})
	Vorm.bx(v, 10, 1, 10, 2, 2, 2, Palet.STEEN[2])
	for x in [3, 5, 7]: Vorm.verf(v, x, x, 3, 4, 9, 13, Palet.ROOD[1])
	return v

## Uit het achterdek en over de rand van de boot puilt sneeuw. Dobbert met de boot mee.
static func ruimsneeuw(p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-9, 10):
		for z in range(16, 28):
			var d := Vector2(x / 9.0, (z - 21.5) / 6.4).length()
			if d > 1.0: continue
			var h := roundi((1.0 - d * d) * 5.0 + Ruis.vlek(x, z, 4.0, 3) * 2.0)
			for y in range(maxi(0, h - 4), h + 1): Vorm.bx(v, x, 9 + y, z, 1, 1, 1, S[0 if y == h else 1])
	for z in range(17, 26):                                              # over de rand, met pegels
		var lang := 2 + roundi(Ruis.vlek(z, 4, 3.0, 5) * 6.0)
		for y in lang: Vorm.bx(v, 10 + (1 if y < 2 else 0), 13 - y, z, 1, 1, 1, S[0] if y < lang - 1 else Palet.WATER[0])
	var a := Art.bak(v)
	return Art.Plaat.new(a.img, a.dx, a.dy + [0, 1, 0, -1][p.get("beeld", 0)])
