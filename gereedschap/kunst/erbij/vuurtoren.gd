# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vuurtoren: was Soes de dader in aflevering 1, dan slaapt ze voortaan op de oude posttas van Flap, vol dons. Het vogelnest is leeg (beeld nest_leeg van de plek).
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
static func tabel() -> Dictionary: return M.tabel().merged({"tasnest": tasnest})
static func bouw(e) -> void:
	e.ding("tasnest", [["tasnest", "tasnest", {}]], 30, 60, {"atlas": "dal", "als": ["dal", "dader", "dommel"]})
static func gegevens() -> Dictionary: return {}
const STANDEN := [
	{"naam": "Soes is op de markt", "beeld": {"nest": "nest_leeg"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "na het slot, met de tas", "beeld": {"nest": "nest_leeg"}, "met": ["tasnest"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "gast"]]},
	{"naam": "avond", "avond": true, "beeld": {"nest": "nest_leeg"}, "met": ["tasnest"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "gast"]]}]

## De oude posttas van Flap, opengeklapt op de vloer: bruin leer, een gesp, en binnenin een kuil van dons.
static func tasnest(_p := {}) -> Array:
	var v: Array = []
	var l: Array = [Color("#C99A6E"), Color("#B07E58"), Color("#946649"), Color("#75503F")]
	for x in range(-9, 10):
		for z in range(-7, 8):
			var d := Vector2(x / 9.4, z / 7.4).length()
			if d > 1.0: continue
			if d > 0.80: Vorm.bx(v, x, 0, z, 1, 4, 1, l[1] if d > 0.9 else l[0])
			else:
				var h := 2 + roundi(Ruis.punt(x >> 1, z >> 1, 3) * 1.4 + d * 1.6)
				Vorm.bx(v, x, h - 1, z, 1, 1, 1, [Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.ROZE[0]][Ruis.heel(x >> 1, z >> 1, 5) % 3])
	for z in range(-6, 7):                                      # de klep hangt naar achteren open
		for i in 5: Vorm.bx(v, -9 - i, maxi(0, 4 + i - int(absf(z) * 0.4)), z, 1, 1, 1, l[2])
	for i in 7: Vorm.bx(v, 3 - i, 1, 7, 1, 2, 1, l[3])
	Vorm.bx(v, -1, 1, 8, 3, 2, 1, Palet.GEEL[2])
	for i in 18: Vorm.bx(v, 8 + int(absf(sin(i * 0.35)) * 5.0), 0, -8 + i, 1, 1, 1, l[3])                  # de riem
	for q in [[11, 9], [-4, 11], [13, 3]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 1, Palet.WITHOUT[0])
	return v
