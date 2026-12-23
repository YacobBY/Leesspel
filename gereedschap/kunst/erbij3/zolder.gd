# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kist op zolder waar het blijft sneeuwen (dal.sneeuw = kist), met een eigen wolk. In aflevering 3 staat hij in plekken/zolder_helling, later op de gewone zolder.
const N := preload("res://erbij3/_modellen.gd")
const Zolder := preload("res://plekken/zolder/modellen.gd")
const Bed := preload("res://erbij/zolder.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const LEVEND := ["sneeuwkist", "sneeuwwolk"]
const KIST := ["en", "sneeuw_buiten", ["dal", "sneeuw", "kist"]]

static func tabel() -> Dictionary: return {"sneeuwkist": sneeuwkist, "sneeuwwolk": N.sneeuwwolk}

static func bouw(e) -> void:
	e.ding("sneeuwplek", [["sneeuwkist", "sneeuwkist", {}]], 55, 12, {"atlas": "dal3", "d": 1, "schaduw": false, "als": KIST})
	var l: Array = []
	for i in 3: l.append(["sneeuwwolk_kist#%d" % i, "sneeuwwolk", {"beeld": i, "b": 34, "val": 46}])
	e.ding("sneeuwwolk", l, 56, 11, {"atlas": "dal3", "y": 42, "d": 2, "lus": 3, "ms": 420, "schaduw": false, "als": KIST})

static func gegevens() -> Dictionary: return {"niet_samen": ["sneeuwplek", "sneeuwwolk"]}

const STANDEN := [
	{"naam": "in de kist blijft het sneeuwen", "jaar": "winter", "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast2"]]}]

## De blauwe kist wijd open, tot de rand vol sneeuw: het deksel staat als een dak rechtop, met pegels eraan. Een klein raampje in de sneeuw brandt altijd.
static func sneeuwkist(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.BLAUW
	const B := 13
	Vorm.bx(v, -B, 0, -6, B * 2, 10, 13, r[3])
	for y in [3, 6]: Vorm.verf(v, -B, B, y, y, -6, 6, r[4])
	Vorm.verf(v, -B, B, 0, 0, -6, 6, Palet.HOUT[4])
	for x in [-8, 7]: Vorm.verf(v, x, x + 1, 0, 10, -6, 6, Palet.HOUT[2])
	for x in [-B, B - 2]: for y in [0, 8]: Vorm.verf(v, x, x + 1, y, y + 1, 5, 6, Palet.GEEL[3])
	Vorm.verf(v, -4, 0, 2, 5, 6, 6, Palet.GEEL[1])
	Vorm.verf(v, -3, -1, 3, 4, 6, 6, Palet.ROOD[1])
	Vorm.verf(v, B - 1, B - 1, 3, 7, -3, 1, S[0])                                          # een stempel met een vlok
	Vorm.verf(v, B - 1, B - 1, 5, 5, -2, 0, r[2])
	Vorm.verf(v, B - 1, B - 1, 4, 6, -1, -1, r[2])
	for x in range(-B, B):                                                                       # het deksel achteraan rechtop, een beetje naar voren
		for y in 12:
			var c: Color = Palet.HOUT[1] if x in [-8, -7, 7, 8] else (r[2] if x % 5 else r[3])
			if x < -B + 2 or x > B - 3: c = Palet.GEEL[3] if y > 8 else r[3]
			Vorm.bx(v, x, 9 + y, -7 + y / 6, 1, 1, 2, c)
		Vorm.bx(v, x, 21, -5, 1, 1, 4, r[3])
		Vorm.bx(v, x, 22, -6, 1, 1 + int(Ruis.punt(x >> 1, 4, 3) > 0.4), 5, S[0])
		if Ruis.heel(x, 2, 6) % 3 == 0: for i in 2 + Ruis.heel(x, 5, 6) % 3: Vorm.bx(v, x, 20 - i, -2, 1, 1, 1, Palet.WATER[i % 2])
	for x in [-B, B - 1]:                                                                        # een beugel aan elke kant: het deksel zit aan de bak vast
		for i in 8: Vorm.bx(v, x, 10 + i, 2 - i, 1, 2, 1, Palet.GEEL[2 if i % 2 else 3])
	for x in range(-B, B):                                                                       # de sneeuw
		for z in range(-6, 7):
			var h := 2.0 + 5.0 * sqrt(maxf(0.0, 1.0 - pow(x / 13.5, 2) - pow(z / 8.0, 2))) + Ruis.vlek(x, z, 5.0, 4) * 2.0
			for y in roundi(h): Vorm.bx(v, x, 10 + y, z, 1, 1, 1, S[0 if y >= roundi(h) - 1 else 1])
			if (z == 6 or x == B - 1) and Ruis.vlek(x, z, 3.0, 9) > 0.45: Vorm.bx(v, x + (1 if x == B - 1 else 0), 8, z + (1 if z == 6 else 0), 1, 3, 1, S[0])
	Vorm.bx(v, 1, 12, 5, 6, 5, 3, S[1])                                                    # een deurtje en een raampje: hier woont iemand
	Vorm.bx(v, 1, 17, 5, 6, 1, 4, S[0])
	Vorm.verf(v, 2, 3, 12, 14, 7, 7, Palet.ROOD[3])
	Vorm.verf(v, 5, 5, 14, 15, 7, 7, Palet.LICHT)
	return v
