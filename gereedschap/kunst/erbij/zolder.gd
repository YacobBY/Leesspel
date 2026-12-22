# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zolder in aflevering 2: jouw logeerbed (de deken is de trui met zes mouwen), en een berg das als Wolle niet kan ophouden.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
static func tabel() -> Dictionary: return M.tabel().merged({"logeerbed": logeerbed, "dasberg": dasberg})
static func bouw(e) -> void:
	e.ding("logeerbed", [["logeerbed", "logeerbed", {"draai": 1}]], 109, 41, {"d": -6})
	e.ding("dasberg", [["dasberg", "dasberg", {}]], 66, 40, {"als": ["en", ["lot", "door", "schaap"], ["niet", "steen_los"]]})
static func gegevens() -> Dictionary: return {"blok_ook": ["logeerbed", "dasberg"]}
const STANDEN := [
	{"naam": "jij logeert hier", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]},
	{"naam": "Wolle breit maar door", "met": ["dasberg"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]},
	{"naam": "avond", "avond": true, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]}]

## Een matras op de vloer, met een kussen, een briefje en de trui met zes mouwen als deken. Langs z, het hoofd achteraan (met draai 1 langs x).
static func logeerbed(_p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-12, 12):
			if absi(x) == 7 and z in [-12, 11]: continue
			Vorm.bx(v, x, 0, z, 1, 4, 1, Palet.WITHOUT[1] if posmod(z, 5) else Palet.BLAUW[1])
	Vorm.ell(v, 0, 5, -8, 5.6, 2.2, 3.4, Palet.WITHOUT[0], {"e": 2.6})
	Vorm.bx(v, -1, 7, -9, 4, 1, 3, Palet.GEEL[0])                       # het briefje
	Vorm.verf(v, 0, 1, 7, 7, -8, -8, Palet.LILA[4])
	var n := v.size()
	for x in range(-8, 9): for z in range(-3, 12):
		var h := 4 + int(Ruis.punt(x >> 2, z >> 2, 5) > 0.6)
		Vorm.bx(v, x, h if absi(x) < 8 else 1, z, 1, 1 if absi(x) < 8 else 4, 1, Palet.MINT[2])
	for i in range(n, v.size()):
		var z: int = v[i]["z"]
		v[i]["k"] = [Palet.ROOD[2], Palet.WITHOUT[0], Palet.MINT[2], Palet.MINT[2], Palet.GEEL[2], Palet.MINT[3]][posmod(z, 6)]
	for q in [[-1, -1], [-1, 4], [-1, 9], [1, -1], [1, 4], [1, 9]]:                 # drie mouwen aan elke kant
		var a := Vector3(q[0] * 8, 3, q[1])
		var b := Vector3(q[0] * 13, 0, q[1] + 2)
		Vorm.tak(v, a, b, 1.5, Palet.MINT[2])
		Vorm.ell(v, b.x, 1, b.z, 1.8, 1.4, 1.8, Palet.ROOD[2], {"ymin": 0})
	return v.filter(func(q): return q["y"] >= 0)

## Een berg van dezelfde das: lussen op elkaar, rood, geel en blauw.
static func dasberg(_p := {}) -> Array:
	var v: Array = []
	for laag in 6:
		var r := 11.0 - laag * 1.7
		for a in 90:
			var h := TAU * a / 90.0 + laag
			var rr := r + sin(h * 3.0 + laag) * 1.2
			var k: Color = [Palet.ROOD[2], Palet.GEEL[2], Palet.BLAUW[3]][(a / 9 + laag) % 3]
			for d in 4: Vorm.bx(v, roundi(cos(h) * (rr - d)), laag * 2, roundi(sin(h) * (rr - d) * 0.86), 1, 2, 1, k if a % 9 or d == 0 else Palet.WITHOUT[0])
	return v
