# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van deze plek: naam -> functie(p) die voxels teruggeeft: [{x, y, z, k: Color}, ...].
## Bouwstenen staan in kern/vorm.gd. Beweegt het, kijk dan naar p["beeld"] (0, 1, 2 ...). Mag een gedeelde naam overschrijven.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")

static func tabel() -> Dictionary:
	return {"klok_slinger": klok_slinger}

## Klokje aan de linker muur (vlak x = 0), met een slinger die heen en weer gaat.
static func klok_slinger(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -6, 2, 13, 13, Palet.HOUT[3])
	Vorm.bx(v, 2, 2, -4, 1, 9, 9, Palet.WITHOUT[0])
	Vorm.bx(v, 3, 6, 0, 1, 4, 1, Palet.HOUT[6])
	Vorm.bx(v, 3, 6, 0, 1, 1, 4, Palet.HOUT[6])
	var z := -2 if int(p.get("beeld", 0)) == 0 else 2
	Vorm.tak(v, Vector3(1, 0, 0), Vector3(1, -7, z), 0.0, Palet.GEEL[3])
	Vorm.bx(v, 1, -10, z - 1, 1, 3, 3, Palet.GEEL[2])
	return v
