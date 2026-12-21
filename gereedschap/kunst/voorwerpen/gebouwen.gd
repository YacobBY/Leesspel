# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Huisjes voor buiten, van alle kanten af. Voetpunt = de voorste hoek is (breed / 2, diep / 2).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary:
	return {"huis": huis, "schuur": func(p := {}): return huis({"muur": Palet.HOUT.slice(2), "dak": Palet.HOUT.slice(3), "raam": false, "breed": p.get("breed", 30), "diep": p.get("diep", 26), "hoog": p.get("hoog", 20)})}

## Huis met zadeldak langs x. breed (x), diep (z), hoog (muur), muur en dak (rijen uit Palet), deur (Color), raam (true),
## deurkant "x" (rechts) of "z" (links). Ramen geven licht in de avondversie.
static func huis(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 40)
	var d: int = p.get("diep", 32)
	var h: int = p.get("hoog", 26)
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var x1 := b / 2 - 1
	var z1 := d / 2 - 1
	var x0 := x1 - b + 1
	var z0 := z1 - d + 1
	for y in h:
		for x in range(x0, x1 + 1): v.append({"x": x, "y": y, "z": z1, "k": _muur(muur, x, y, h)})
		for z in range(z0, z1): v.append({"x": x1, "y": y, "z": z, "k": _muur(muur, z, y, h)})
	# puntgevel aan de rechterkant en het dak
	var half := d / 2
	for j in half + 1:
		for z in range(z0 + j, z1 - j + 1): v.append({"x": x1, "y": h + j, "z": z, "k": muur[1]})
	for j in half + 3:
		for x in range(x0 - 2, x1 + 4):
			var c: Color = dak[1 + Ruis.heel(x / 4 + (j / 2 & 1) * 2, j / 2, 3) % 2] if j % 2 else dak[3]
			if x >= x1 + 2: c = dak[3]
			for k in 2:
				v.append({"x": x, "y": h - 2 + j, "z": z1 + 3 - j - k, "k": c})
				v.append({"x": x, "y": h - 2 + j, "z": z0 - 3 + j + k, "k": c})
	Vorm.bx(v, x0 + 6, h + half - 9, z1 - 9, 6, 16, 6, Palet.BAKSTEEN[2])
	Vorm.bx(v, x0 + 5, h + half + 7, z1 - 10, 8, 2, 8, Palet.STEEN[2])
	# deur en ramen
	var deur: Color = p.get("deur", Palet.MINT[3])
	if p.get("deurkant", "x") == "x":
		_deur(v, false, x1, 0, deur)
		if p.get("raam", true):
			if d >= 46:
				for a in [z0 + 5, z1 - 12]: _raam(v, false, x1, a, 9)
			for a in range(x0 + 5, x1 - 10, 15): _raam(v, true, z1, a, 9)
	else:
		_deur(v, true, z1, 0, deur)
		if p.get("raam", true):
			if b >= 46:
				for a in [x0 + 5, x1 - 12]: _raam(v, true, z1, a, 9)
			for a in range(z0 + 5, z1 - 10, 14): _raam(v, false, x1, a, 9)
	if p.get("raam", true): _raam(v, false, x1, -4, h + 1)
	return v

static func _muur(rij: Array, a: int, y: int, h: int) -> Color:
	if y < 3: return Palet.STEEN[2 if (a + 60) % 5 else 3]
	if y > h - 3: return rij[2]
	return rij[1] if Ruis.vlek(a, y, 9.0, 3) > 0.35 else rij[2]

static func _blok(v: Array, links: bool, diep: int, a: int, y: int, b: int, h: int, c: Color) -> void:
	if links: Vorm.bx(v, a, y, diep, b, h, 1, c)
	else: Vorm.bx(v, diep, y, a, 1, h, b, c)

static func _deur(v: Array, links: bool, diep: int, a: int, c: Color) -> void:
	_blok(v, links, diep + 1, a - 7, 0, 14, 23, Palet.WITHOUT[1])
	_blok(v, links, diep + 2, a - 5, 0, 10, 21, c)
	_blok(v, links, diep + 2, a - 3, 12, 6, 6, Palet.LICHT)
	_blok(v, links, diep + 2, a + (3 if links else -4), 9, 1, 2, Palet.GEEL[3])
	_blok(v, links, diep + 2, a - 6, 0, 12, 1, Palet.STEEN[2])
	_blok(v, links, diep + 3, a - 6, 0, 12, 1, Palet.STEEN[1])

static func _raam(v: Array, links: bool, diep: int, a: int, y: int) -> void:
	_blok(v, links, diep + 1, a - 1, y - 1, 10, 12, Palet.WITHOUT[1])
	_blok(v, links, diep + 2, a, y, 8, 10, Palet.LICHT)
	_blok(v, links, diep + 2, a + 3, y, 1, 10, Palet.WITHOUT[0])
	_blok(v, links, diep + 2, a, y + 5, 8, 1, Palet.WITHOUT[0])
	_blok(v, links, diep + 2, a - 1, y - 2, 10, 2, Palet.HOUT[2])
	for i in 4: _blok(v, links, diep + 3, a + i * 2, y, 2, 1 + i % 2, [Palet.ROZE[2], Palet.GRAS[3], Palet.GEEL[2], Palet.GRAS[2]][i])
