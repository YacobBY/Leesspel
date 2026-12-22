# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de vijver: de dieren en dingen van de klikgrapjes. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Hout := preload("res://voorwerpen/hout.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")
const Maat := preload("res://kern/gasten_maat.gd")

const OOG := Color("#4A3F47")
const VACHT := [Color("#C9A184"), Color("#AD8467"), Color("#8D6752")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["eend", "kikker", "vis", "libel", "rimpel", "glans", "vlinder"]

static func tabel() -> Dictionary:
	return {"eend": func(p := {}): return _klein(eend(p)), "kikker": kikker, "vis": vis, "otterboot": otterboot, "schildpad": schildpad, "stronk_egel": stronk_egel, "stronk_blad": stronk_blad,
		"libel": libel, "rimpel": rimpel, "glans": glans, "vlinder": vlinder}

## De eend is even veel kleiner als de dieren van het spel.
static func _klein(v: Array) -> Array:
	for q in v:
		if q["k"] == OOG or q["k"] == Palet.GEEL[3]: q["vast"] = true      # oog en snavel blijven staan
	return Maat.bouw(v, Maat.om_nul())

## 0 drijft, 1 kop omhoog en snavel open, 2 duikt (staart omhoog), 3 schudt; 4 en 5 zoals 0 en 1, met een lelie als hoedje.
static func eend(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var hoed := k >= 4
	if hoed: k -= 4
	var wit: Array = Palet.WITHOUT
	if k == 2:
		Vorm.ell(v, 0, 0.5, 0, 3.4, 4.2, 2.9, wit[1], {"e": 2.4, "ymin": 0})
		Vorm.bx(v, 0, 4, -1, 2, 3, 2, wit[0])
		for z in [-3, 2]: Vorm.bx(v, 2, 1, z, 2, 2, 1, Palet.HERFST[2])
		return v
	Vorm.ell(v, 0, 1.0, 0, 5.0, 2.8, 3.4, wit[0], {"e": 2.4, "ymin": 0})
	Vorm.bx(v, -6, 2, -1, 2, 2, 2, wit[1])
	var op := 1.0 if k == 3 else 0.0
	for z in [-3.6, 3.6]: Vorm.ell(v, -0.8, 1.8 + op, z, 3.2, 1.6 + op, 0.8, wit[2], {"e": 2.4, "ymin": 1})
	var hy := 1 if k == 1 else 0
	Vorm.bx(v, 2, 3, -1, 2, 3 + hy, 2, Palet.MINT[4])
	Vorm.verf(v, 2, 4, 3, 3, -1, 1, wit[0])
	var n := v.size()
	Vorm.ell(v, 3.6, 7.0 + hy, -0.5, 2.4, 2.2, 2.3, Palet.MINT[3], {"e": 2.6})
	Vorm.oog(v, 7 + hy, 1, 1, OOG, n)
	Vorm.bx(v, 6, 6 + hy, -1, 2, 1, 2, Palet.GEEL[3])
	if k == 1: Vorm.bx(v, 6, 5, -1, 1, 1, 2, Palet.GEEL[4])
	if hoed:
		Vorm.cil(v, 3, 9 + hy, 0, 3.4, 1, Palet.GRAS[3])
		Vorm.cil(v, 3, 10 + hy, 0, 2.5, 2, Palet.ROZE[1])
		Vorm.cil(v, 3, 12 + hy, 0, 1.2, 1, Palet.GEEL[1])
	return v

## Kikker op een lelieblad. 0 zit, 1 knippert, 2 kwaakt met een bolle keel, 3 springt; 4 en 5 zoals 0 en 2, met een kroontje.
static func kikker(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var kroon := k >= 4
	if kroon: k = [0, 2][k - 4]
	var v := Natuur.lelie({"maat": 5.0})
	var d := 8 if k == 3 else 1
	var g: Array = Palet.GRAS
	for z in [-3, 2]:
		if k == 3: Vorm.tak(v, Vector3(-1, d, z), Vector3(-4, d - 5, z), 0.4, g[4])
		else: Vorm.bx(v, -3, d, z, 5, 2, 2, g[4])
	var n := v.size()
	Vorm.ell(v, 0.2, d + 1.6, 0, 3.0, 2.2, 2.6, g[3], {"e": 2.6, "ymin": d})
	Vorm.ell(v, 1.4, d + 3.4, 0, 2.4, 1.7, 2.8, g[2], {"e": 2.8})
	if k == 2: Vorm.ell(v, 3.6, d + 1.6, 0, 1.8, 1.8, 2.0, Palet.GEEL[0], {"e": 2.4, "ymin": d})
	else: Vorm.verf(v, 2, 5, d, d + 2, -2, 2, Palet.WEI[0])
	for z in [-2, 2]:
		Vorm.bx(v, 1, d + 5, z, 2, 2, 1, g[2] if k != 1 else g[3])
		if k != 1: Vorm.oog(v, d + 5, z, 1, OOG, n)
	if kroon:
		Vorm.bx(v, 0, d + 5, -1, 3, 2, 3, Palet.GEEL[3])
		for q in [[0, -1], [2, -1], [0, 1], [2, 1]]: Vorm.bx(v, q[0], d + 7, q[1], 1, 2, 1, Palet.GEEL[2])
	return v

## Een visje dat uit het water springt. 0 kringen, 1 .. 5 de boog, 6 plons.
static func vis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijf := {"a": Palet.HERFST[2], "b": Palet.HERFST[1], "c": Palet.HERFST[3], "d": Palet.WITHOUT[0], "e": OOG, "n": Palet.HERFST[4]}
	match k:
		0: return Teken.vel(["...cccccc...", "cc........cc", "...cccccc..."], {"c": Palet.WATER[1]})
		1: return Teken.vel(["....nn....", "...nbbn...", "...nbebn..", "...nabbn..", "...naddn..", "....nadn..", "..w.nan.w.", ".w..w.w..w", "wccccccccw"], lijf.merged({"c": Palet.WATER[0], "w": Palet.WITHOUT[0]}, true), -5, -8)
		2: return Teken.vel(["......nnnn..", "....nnbbbbn.", "...nabbbebbn", "n..nabdddbn.", "nnnaaddnnn..", ".nccann.....", "..nnn.......", "............", "............", "............", "............", "............", "............", "....w..w...."], lijf, -5, -19)
		3: return Teken.vel(["nn....nnnnn...", "ncn.nnabbbbnn.", ".nccaabbbbebbn", ".nccaadddddbn.", "ncn.nnddddnn..", "nn....nnnn...."], lijf, -4, -26)
		4: return Teken.vel(["..nnn.......", ".nccann.....", "nnnaabbnnn..", "n..nabbbbbn.", "...nadbbbebn", "....nnddbbn.", "......nnnn.."], lijf, 0, -20)
		5: return Teken.vel(["....nn....", "..nncn....", "...ncan...", "....nabn..", "....nabbn.", "....ndbbn.", "..w..nden.", ".w..w.nn.w", "wccccccccw"], lijf.merged({"c": Palet.WATER[0], "w": Palet.WITHOUT[0]}, true), 5, -8)
	return Teken.vel(["..w....w..", "w...ww...w", "..wc..cw..", "cc......cc", "..cccccc.."], {"c": Palet.WATER[1], "w": Palet.WITHOUT[0]}, 5, -4)

## Het roeibootje, met een otter die erin ligt te slapen. 0 niets te zien, 1 oortjes, 2 kop, 3 staat en zwaait.
static func otterboot(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v := Hout.roeiboot({"kleur": Palet.ROOD})
	if k == 0: return v
	var y: int = [0, 3, 8, 12][k]
	Vorm.ell(v, 0, y, 0, 3.6, 5.5, 3.6, VACHT[1], {"e": 2.6, "ymin": 3})
	Vorm.verf(v, 2, 5, 3, y + 3, -2, 2, VACHT[0])
	Vorm.ell(v, 0.5, y + 6, 0, 4.2, 3.6, 4.2, VACHT[1], {"e": 2.8, "ymin": 4})
	Vorm.ell(v, 4.2, y + 5, 0, 1.8, 1.8, 2.6, VACHT[0], {"e": 2.6, "ymin": 4})
	for z in [-4, 3]: Vorm.bx(v, -1, y + 9, z, 2, 2, 2, VACHT[2])
	if k > 1:
		Vorm.bx(v, 6, y + 6, -1, 1, 1, 2, OOG)
		for z in [-3, 2]: Vorm.oog(v, y + 7, z)
	if k == 3:
		Vorm.tak(v, Vector3(0, y + 1, 4), Vector3(2, y + 8, 9), 0.8, VACHT[1])
		Vorm.tak(v, Vector3(2, y + 1, -4), Vector3(5, y - 1, -5), 0.8, VACHT[2])
	return v

## Een kei, of toch niet? 0 kei, 1 oogjes, 2 kop, 3 loopt.
static func schildpad(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var y := 2 if k == 3 else 0
	Vorm.ell(v, 0, 0 + y, 0, 6.2, 5.6, 5.4, Palet.MOS[3], {"e": 2.4, "ymin": y})
	for q in v:
		var a: int = q["x"] + (3 if q["y"] / 3 % 2 else 0)
		if posmod(a, 6) == 0 or posmod(q["z"], 6) == 0: q["k"] = Palet.MOS[4]
		elif posmod(a, 6) == 3: q["k"] = Palet.MOS[2]
		if q["y"] <= y: q["k"] = Palet.MOS[1]
	if k == 0: return v
	var kx := 6 if k == 1 else 8
	Vorm.ell(v, kx, 3 + y, 0, 3.0, 2.8, 2.6, Palet.WEI[2], {"e": 2.6, "ymin": y})
	for z in [-1, 1]: Vorm.oog(v, 4 + y, z, 1)
	if k == 3:
		for q in [[-4, -4], [3, -4], [-4, 2], [3, 2]]: Vorm.bx(v, q[0], 0, q[1], 3, 3, 3, Palet.WEI[3])
		Vorm.bx(v, -8, 2, 0, 3, 1, 1, Palet.WEI[3])
	return v

## Holle stronk waar een egel uit komt. 0 leeg, 1 stekels, 2 snuit, 3 helemaal.
## De stronk onder een hoop blad (aflevering 2). 0 stil, 1 twee oogjes, 2 hij knippert, 3 de hoop staat op en heeft pootjes en een neus, 4 hij schudt.
static func stronk_blad(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var op: int = 3 if k >= 3 else 0
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length() / 8.6
			var h := roundi((1.0 - d * d) * 14.0 + (Ruis.punt(x, z, 6) - 0.5) * 2.6)
			if d > 1.0: h = 1 if op == 0 and Ruis.punt(x, z, 9) < 0.3 else 0
			for y in range(maxi(0, h - 4), h): v.append({"x": x, "y": y + op, "z": z, "k": Jaar.BLADHOOP[Ruis.heel((x + (1 if k == 4 else 0)) >> 1, (z >> 1) + y * 7, 3) % 6]})
	if k == 0: return v
	for z in [-2, 3]:                                          # oogjes, naar ons toe
		if k != 2: Vorm.bx(v, 7, 5 + op, z, 1, 2, 1, OOG)
		else: Vorm.bx(v, 7, 5 + op, z, 1, 1, 1, OOG)
	if op > 0:
		Vorm.ell(v, 7.6, 4 + op, 0.5, 2.4, 1.9, 2.2, Palet.PLEISTER[1], {"e": 2.4})
		Vorm.bx(v, 10, 4 + op, 0, 1, 1, 2, OOG)
		for q in [[4, 5], [4, -5], [-4, 5], [-4, -4]]: Vorm.bx(v, q[0], 0, q[1], 2, 4, 2, Palet.PLEISTER[3])
	return v

static func stronk_egel(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v := Natuur.stronk({})
	for q in v:
		if q["y"] == 9 and Vector2(q["x"], q["z"]).length() < 4.4: q["k"] = Palet.HOUT[6]
	if k == 0: return v
	var y: int = [0, 8, 10, 13][k]
	var n := v.size()
	Vorm.ell(v, 0, y, 0, 4.3, 4.6, 4.3, VACHT[2], {"e": 2.4, "ymin": 9})
	for i in range(n, v.size()):
		if (v[i]["x"] + v[i]["y"] + v[i]["z"]) % 3 == 0: v[i]["k"] = VACHT[0]
	if k > 1:
		Vorm.ell(v, 3.4, y - 0.5, 0, 2.4, 2.4, 3.0, Palet.PLEISTER[1], {"e": 2.6, "ymin": 9})
		Vorm.bx(v, 6, y - 1, 0, 2, 1, 1, OOG)
		for z in [-2, 2]: Vorm.oog(v, y + 1, z, 1)
	return v

## Een libel, 2 beeldjes: vleugels op en neer.
static func libel(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["cc...cc", ".cc.cc.", "BbBbBbB", ".cc.cc."], {}, -3, -3)
	return Teken.vel([".......", "ccc.ccc", "BbBbBbB", "ccc.ccc"], {}, -3, -3)

static func vlinder(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["oo..oo", "oyoOyo", ".oOOo.", ".o..o."], {}, -3, -3)
	return Teken.vel(["......", ".oOo..", ".yOy..", "..O..."], {}, -3, -3)

## Kringen op het water die groter worden en verdwijnen, 6 beeldjes.
static func rimpel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(45, 23, false, Image.FORMAT_RGBA8)
	for q: Array in [[4.0 + k * 3.2, k], [4.0 + (k - 3) * 3.2, k - 3]]:
		if q[1] < 0: continue
		for x in range(-22, 23):
			for y in range(-11, 12):
				# een platte ring; alleen de boven- en onderkant blijven staan als hij groter wordt
				var d := Vector2(x, y * 2.0).length()
				if absf(d - q[0]) > 0.8 or absf(x) > q[0] * (1.0 - 0.11 * q[1]): continue
				img.set_pixel(x + 22, y + 11, Palet.WATER[1] if q[1] < 4 else Palet.WATER[2])
	return Art.Plaat.new(img, -22, -11)

## Zonnetjes op het water, 4 beeldjes.
static func glans(p := {}) -> Art.Plaat:
	return Teken.vel([["......", "..ww..", "......"], ["...w..", ".wwww.", "..w..."], ["......", "ww..ww", "..ww.."], ["......", "......", ".cc.c."]][int(p.get("beeld", 0)) % 4], {}, -3, -1)
