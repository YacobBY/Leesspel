# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De moestuin: was Knol de dader in aflevering 1, dan staat hier voortaan een rond muurtje om haar vuur.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEVEND := ["vuurmuur"]
static func tabel() -> Dictionary: return M.tabel().merged({"vuurmuur": vuurmuur})

static func bouw(e) -> void:
	e.ding("muurtje", [["muurtje#0", "vuurmuur", {"beeld": 0}], ["muurtje#1", "vuurmuur", {"beeld": 1}], ["muurtje#2", "vuurmuur", {"beeld": 2}]], 60, 92, {"atlas": "dal", "lus": 3, "ms": 260, "als": ["dal", "dader", "knol"], "gloed": true})

static func gegevens() -> Dictionary: return {"blok_ook": ["muurtje"]}

const STANDEN := [
	{"naam": "Knol telt blad", "kleur": "dof", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]},
	{"naam": "met het muurtje", "kleur": "rood", "met": ["muurtje"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]},
	{"naam": "winter, avond", "jaar": "winter", "avond": true, "met": ["muurtje"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]}]

## Een laag rond muurtje van veldkeien, met een vuurtje erin en de pan erboven op drie poten. 3 beeldjes: het vuur flakkert, er komt damp uit de pan.
static func vuurmuur(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for a in 18:
		var h := TAU * a / 18.0
		if a in [2]: continue                                # een opening aan onze kant
		for laag in 2:
			var r := 7.4
			Vorm.ell(v, cos(h + laag * 0.12) * r, 1.6 + laag * 2.6, sin(h + laag * 0.12) * r, 1.8, 1.6, 1.8, [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1], Palet.ROTS[2]][Ruis.heel(a, laag, 4) % 4], {"e": 2.6})
	for x in range(-5, 6): for z in range(-5, 6): if Vector2(x, z).length() < 5.4: Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.AARDE[3 if (x + z) % 3 else 4])
	for q in [[-3, 0, 3, 1], [0, -3, 1, 3]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 2, q[3]), 0.7, Palet.HOUT[4])
	for i in 5:
		var h: int = 3 + (i * 3 + k * 2) % 4
		Vorm.bx(v, [-2, 0, 2, 1, -1][i], 2, [1, -1, 1, 2, -2][i], 1, h, 1, Palet.VUUR if h > 4 else Palet.LICHT_D)
	for q in [[-5, 4], [4, -5], [5, 5]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(0, 19, 0), 0.0, Palet.HOUT[4])
	Vorm.bx(v, 0, 15, 0, 1, 5, 1, Palet.STEEN[4])
	Vorm.cil(v, 0, 10, 0, 3.4, 4, Palet.STEEN[4], 3.8)
	Vorm.cil(v, 0, 14, 0, 4.0, 1, Palet.STEEN[3])
	Vorm.cil(v, 0, 14, 0, 3.0, 1, Palet.HERFST[2])
	Vorm.bx(v, 2, 15, 1, 1, 1, 1, Palet.HERFST[1])
	for i in 2: Vorm.ell(v, -4 + i * 2 - k, 18 + ((k + i * 2) % 3) * 3, 3, 1.2, 1.2, 1.2, Color("#F4EFEA"))
	return v
