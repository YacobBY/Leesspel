# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat onderweg op de slee belandt en tot het eind blijft zitten. Voetpunt = waar het rust: op het kussen, op een schoot of op een kop.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://slee/spullen.gd")
const OOG := Color("#4A3F47")

static func platen() -> Dictionary:
	var uit := {}
	uit["mee/pakje"] = Art.bak(_pakje())
	for k in 2:
		uit["mee/broek/%d" % k] = _broek(k)
		uit["mee/vis/%d" % k] = _vis(k)
		uit["mee/egel/%d" % k] = Art.bak(_egel(k))
	var t := Penseel.new(40, 40)                                        # een bord met een blauw randje, onder een arm
	t.ov(20, 20, 11, 12, Palet.WITHOUT, {"toon": 1})
	t.ring(20, 20, 9, 10, 1.6, [Palet.BLAUW[2]], {"lijn": false, "glad": true, "toon": 0})
	t.ov(20, 20, 5, 6, [Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.WITHOUT[2]], {"lijn": false, "toon": 1})
	uit["mee/bord"] = Spullen.mid(t)
	var v: Array = []
	Vorm.ell(v, 0, 3, 0, 8, 3.4, 7, Palet.BLAUW[2], {"e": 3.0, "ymin": 0})
	for q: Dictionary in v: if (q["x"] + q["z"] + 20) % 5 == 0: q["k"] = Palet.BLAUW[1]
	for q: Array in [[-8, -7], [7, -7], [-8, 6], [7, 6]]: Vorm.bx(v, q[0], 2, q[1], 2, 2, 2, Palet.GEEL[2])
	uit["mee/kussen"] = Art.bak(v)
	v = []                                                               # het bakblik waar Komma achteraan glijdt
	for x in range(-12, 13):
		for z in range(-9, 10):
			var rand := absi(x) == 12 or absi(z) == 9
			for y in (4 if rand else 1): v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[1 if rand and y == 3 else 2 if rand else 3]})
	uit["mee/blik"] = Art.bak(v)
	for k in 3: uit["mee/klok/%d" % k] = _klok(k)
	uit.merge(load("res://slee/krul_steil.gd").platen())                # Krul nadat zijn rollen eruit waaiden, en de drie rollen zelf
	for k in 4: uit["rol/%d" % k] = _rol(k)
	if FileAccess.file_exists("res://kern/figuren2.gd"):                  # het kuiken van aflevering 2: hij reist, met zijn rugzak
		var f = load("res://kern/figuren2.gd")
		for k in 2: uit["mee/kuiken/%d" % k] = f.kuiken_p({"beeld": k})
	return uit

## Een krulspeld die door de lucht tolt, in vier standen.
static func _rol(k: int) -> Art.Plaat:
	var t := Penseel.new(24, 24)
	var r: Array = [Palet.ROZE, Palet.MINT][k % 2]
	var u := Vector2.from_angle([0.2, 0.95, 1.75, 2.5][k])
	var w := u.orthogonal()
	var q := func(a: float, b: float) -> Array: return [12 + u.x * a + w.x * b, 12 + u.y * a + w.y * b]
	t.st([q.call(-5, 0), q.call(5, 0)], 7.4, r, {"toon": 2, "bol": true})
	for a: int in [-3, 0, 3]: t.st([q.call(a, -3), q.call(a, 3)], 1.2, [r[3]], {"lijn": false, "glad": true, "toon": 0})
	t.ov(q.call(6, 0)[0], q.call(6, 0)[1], 2.6, 2.6, [r[0]], {"toon": 0, "glad": true})
	return Spullen.mid(t)

static func _pakje() -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 11, 8, 10, Palet.HOUT[1])
	for q: Dictionary in v:
		if q["x"] in [0, 1] or q["z"] in [-1, 0]: q["k"] = Palet.ROOD[2]
		elif Ruis.punt(q["x"], q["y"] + q["z"] * 3, 4) > 0.9: q["k"] = Palet.HOUT[2]
	for s: int in [-1, 1]:
		Vorm.ell(v, 0.5 + s * 2.6, 9.4, -0.5 + s * 1.0, 2.4, 1.7, 1.6, Palet.ROOD[2], {"e": 2.2})
	Vorm.bx(v, 0, 8, -1, 2, 2, 2, Palet.ROOD[3])
	Vorm.bx(v, 6, 3, 1, 1, 3, 4, Palet.WITHOUT[0])                      # het briefje
	return v

## De groene lange broek op een kop: de band over het voorhoofd, de pijpen als twee slappe oren. 0 hangt, 1 waait op.
static func _broek(k: int) -> Art.Plaat:
	var t := Penseel.new(80, 60)
	var m: Array = Palet.MINT
	for s: int in [-1, 1]:
		var a := Vector2(40 + s * 8, 24)
		var pt: Array = [[a.x, a.y], [a.x + s * 10, a.y + (-1 if k == 0 else -8)], [a.x + s * 14, a.y + (11 if k == 0 else -12)], [a.x + s * (13 if k == 0 else 20), a.y + (20 if k == 0 else -12)]]
		t.slinger(pt, 9, m, {"toon": 2})
		var e: Array = pt[3]
		t.ov(e[0], e[1], 5, 4 if k == 0 else 5, [Palet.WITHOUT[0], Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.WITHOUT[2]], {"toon": 1})
	t.bk(27, 20, 53, 31, m, {"rond": 5, "toon": 1})
	t.bk(27, 28, 53, 32, Palet.WITHOUT, {"rond": 2, "toon": 1})
	for i in 6: t.stip([[29 + i * 4, 30], [29 + i * 4, 31]], Palet.WITHOUT[2])
	for q: Array in [[32, 24], [39, 23], [46, 25], [36, 27], [43, 27]]: t.stip([[q[0], q[1]], [q[0] + 1, q[1]]], m[0])
	var pl := Spullen.mid(t)
	pl.dy += 0
	return pl

static func _vis(k: int) -> Art.Plaat:
	var t := Penseel.new(40, 36)
	var r: Array = Palet.HERFST
	var h: float = [-14.0, 16.0][k]
	var staart := Vector2(8, 18) + Vector2(0, [5, -5][k])
	t.vh([[staart.x + 6, 18 + [2, -2][k]], [staart.x - 3, staart.y - 6], [staart.x - 1, staart.y], [staart.x - 3, staart.y + 6]], r, {"toon": 3})
	t.ov(20, 18, 10, 6.4, r, {"toon": 2, "bol": true, "hoek": h})
	t.vh([[18, 12], [23, 7], [25, 13]], r, {"toon": 3})
	t.ov(19, 21, 3.4, 2, [r[1], r[1], r[0]], {"toon": 1, "hoek": h})
	t.ov(25, 16 + [-1, 2][k], 2.4, 2.4, [Color.WHITE], {"toon": 0, "glad": true})
	t.stip([[25, 15 + [-1, 2][k]], [26, 15 + [-1, 2][k]], [25, 16 + [-1, 2][k]], [26, 16 + [-1, 2][k]]], OOG)
	t.ov(30, 19 + [-2, 3][k], 1.6, 2.0 - k * 0.8, [Palet.ROOD[4]], {"toon": 0, "glad": true})
	var pl := Spullen.mid(t)
	pl.dy = -pl.img.get_height() + 2
	return pl

## Een hoop blad met een snuit eronderuit; 1 = hij kijkt.
static func _egel(k: int) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 1, 0, 9, 8, 8, Palet.HERFST[2], {"e": 2.1, "ymin": 0})
	Vorm.spikkel(v, 0, [Palet.HERFST[1], Palet.HERFST[3], Palet.HERFST[4], Palet.HERFST[0]], 0.7, 6)
	for i in 14: Vorm.bx(v, int(Ruis.punt(i, 1, 3) * 16) - 8, 5 + Ruis.heel(i, 2, 3) % 5, int(Ruis.punt(i, 3, 3) * 14) - 7, 2, 1, 1, Palet.HERFST[1 + i % 3])
	Vorm.ell(v, 7.5, 3, 0, 3.2, 2.6, 2.8, Palet.HOUT[1], {"e": 2.2, "ymin": 0})
	Vorm.bx(v, 11, 3, 0, 1, 1, 1, OOG)
	for z: int in [-3, 3]:
		Vorm.bx(v, 9, 5, z, 1, 2, 1, OOG if k == 1 else Palet.HERFST[4])
		if k == 0: Vorm.bx(v, 9, 6, z, 1, 1, 1, Palet.HERFST[2])
	return v

## De klok van Tinus aan een veer: 0 in rust, 1 naar links, 2 naar rechts.
static func _klok(k: int) -> Art.Plaat:
	var t := Penseel.new(64, 64)
	var x: float = [32.0, 21.0, 43.0][k]
	for i in 7:
		var q := i / 6.0
		t.ring(lerpf(32, x, q * q), 60 - i * 4.4, 5, 2.6, 1.5, Palet.STEEN, {"toon": 2, "lijn": false, "glad": true})
	t.ov(x, 20, 13, 13, Palet.GEEL, {"toon": 3})
	t.ov(x, 20, 10, 10, Palet.WITHOUT, {"toon": 0, "glad": true})
	t.st([[x, 20], [x - 5, 16]], 1.8, [OOG], {"lijn": false, "glad": true, "toon": 0})
	t.st([[x, 20], [x, 12]], 1.8, [OOG], {"lijn": false, "glad": true, "toon": 0})
	for s: int in [-1, 1]: t.ov(x + s * 7, 7, 4, 3, Palet.GEEL, {"toon": 2, "hoek": s * 30})
	var img: Image = t.klaar()
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 32, r.position.y - 62)
