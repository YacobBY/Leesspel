# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kast van Bol waar het blijft sneeuwen (dal.sneeuw = kast): deurtjes ervoor en een eigen wolk. In aflevering 3 staat hij in plekken/bakkerij_winter, later in de gewone bakkerij.
const N := preload("res://erbij3/_modellen.gd")
const Bak := preload("res://plekken/bakkerij/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const LEVEND := ["sneeuwkast", "sneeuwwolk"]
const KAST := ["en", "sneeuw_buiten", ["dal", "sneeuw", "kast"]]

static func tabel() -> Dictionary: return {"sneeuwkast": sneeuwkast, "sneeuwwolk": N.sneeuwwolk}

static func bouw(e) -> void:
	e.ding("sneeuwplek", [["sneeuwkast", "sneeuwkast", {}]], 0, 48, {"atlas": "dal3", "d": 1, "schaduw": false, "als": KAST})
	var l: Array = []
	for i in 3: l.append(["sneeuwwolk_kast#%d" % i, "sneeuwwolk", {"beeld": i, "b": 36, "val": 54}])
	e.ding("sneeuwwolk", l, 6, 48, {"atlas": "dal3", "y": 52, "d": 2, "lus": 3, "ms": 420, "schaduw": false, "als": KAST})

static func gegevens() -> Dictionary: return {"niet_samen": ["sneeuwplek", "sneeuwwolk"]}

const STANDEN := [
	{"naam": "in de kast blijft het sneeuwen", "jaar": "winter", "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "ook 's avonds", "jaar": "winter", "avond": true, "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]}]

## Het broodrek als winterhuisje: deurtjes open, op elke plank sneeuw, en op de onderste een klein bed met een deken van geel en blauw.
static func sneeuwkast(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -10, 1, 40, 20, HOUT[4])
	for z in range(-10, 10, 4): Vorm.verf(v, 0, 0, 0, 39, z, z, HOUT[5])
	for y in [1, 14, 27]: Vorm.bx(v, 1, y, -10, 11, 2, 20, HOUT[2])
	Vorm.bx(v, 0, 40, -11, 13, 2, 22, HOUT[2])
	for q in [[10, -10], [10, 8], [1, 8]]: Vorm.bx(v, q[0], 0, q[1], 2, 40, 2, HOUT[3])
	for r in 3:                                                                             # sneeuw op de planken, met pegels aan de rand
		var y: int = [3, 16, 29][r]
		for z in range(-8, 8):
			var h := 2 + roundi(Ruis.vlek(z, r * 9, 5.0, 4) * (4.0 if r else 1.6))
			Vorm.bx(v, 1, y, z, 11, h, 1, S[0])
			if r and Ruis.heel(z, r, 3) % 3 == 0: for i in 2 + Ruis.heel(z, r, 5) % 3: Vorm.bx(v, 12, y - 3 - i, z, 1, 1, 1, Palet.WATER[i % 2])
	N.bult(v, 6, 42, 0, 8, 11, 5, 3)
	Vorm.bx(v, 3, 4, -7, 9, 3, 13, HOUT[3])                                                  # het bed: hoofdeind rechts
	Vorm.bx(v, 3, 4, -8, 9, 7, 1, HOUT[4])
	Vorm.bx(v, 3, 7, -7, 9, 1, 13, WIT[0])
	Vorm.ell(v, 8, 8.4, -4.8, 3.0, 1.4, 2.0, Palet.BLAUW[0])
	for z in range(-2, 6): Vorm.bx(v, 3, 8, z, 9, 1, 1, Palet.GEEL[3] if posmod(z, 3) else Palet.BLAUW[2])
	for z in range(-2, 6): Vorm.bx(v, 12, 5, z, 1, 4, 1, Palet.GEEL[4] if posmod(z, 3) else Palet.BLAUW[3])
	for q in [[-11, 1], [10, -1]]:                                                            # twee deurtjes, wijd open
		Vorm.bx(v, 12, 1, q[0], 8, 38, 1, Palet.BLAUW[2])
		Vorm.verf(v, 12, 19, 1, 1, q[0], q[0], Palet.BLAUW[3])
		Vorm.verf(v, 19, 19, 1, 38, q[0], q[0], Palet.BLAUW[1])
		Vorm.verf(v, 14, 17, 25, 32, q[0], q[0], Palet.BLAUW[1])
		for y in [27, 28, 29, 30]: Vorm.verf(v, 15, 16, y, y, q[0], q[0], S[0])
		Vorm.bx(v, 18, 18, q[0] + (1 if q[1] > 0 else 1), 1, 2, 1, Palet.GEEL[2])
	return v
