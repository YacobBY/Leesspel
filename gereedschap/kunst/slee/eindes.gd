# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij een einde op de plek zelf bij komt (het gat in het ijs, de open zak, de bolle tent ...), en de acht vakjes voor het plakboek.
## Een ding waar de slee in steekt heeft twee lagen: <naam> erachter en <naam>_voor eroverheen.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Top := preload("res://plekken/sneeuwtop/modellen.gd")
const Spullen := preload("res://slee/spullen.gd")
const Lagen := preload("res://slee/lagen.gd")
const S := Lagen.S
const OOG := Color("#4A3F47")

static func platen() -> Dictionary:
	var uit := {}
	_wak(uit)
	_bedden(uit)
	_zak(uit)
	_tent(uit)
	_ballen(uit)
	_vakjes(uit)
	var t := Penseel.new(40, 36)                                       # het knopje van het briefje
	t.vh([[7, 8], [31, 5], [34, 26], [10, 30]], Palet.WITHOUT, {"toon": 0})
	for i in 3: t.st([[12, 13 + i * 5], [26 - (i % 2) * 5, 11 + i * 5]], 1.8, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})
	t.slinger([[4, 20], [14, 24], [26, 17], [36, 19]], 2.0, Palet.ROOD, {"toon": 2})
	uit["briefje"] = Spullen.mid(t)
	return uit

static func _wak(uit: Dictionary) -> void:
	for laag in 2:
		var v: Array = []
		for x in range(-23, 24):
			for z in range(-17, 18):
				var d := Vector2(x / 21.0, z / 15.0).length() + (Ruis.punt(x >> 1, z >> 1, 4) - 0.5) * 0.14
				if d < 0.86: v.append({"x": x, "y": -2, "z": z, "k": Palet.WATER[5 if d < 0.6 else 4] if Ruis.vlek(x, z, 6.0, 3) < 0.66 else Palet.WATER[3]})
				elif d < 1.04: v.append({"x": x, "y": -1 + int(Ruis.punt(x >> 1, z >> 1, 8) > 0.6), "z": z, "k": S[0] if (x + z) % 3 else S[1]})
		if laag == 1: v = v.filter(func(q: Dictionary) -> bool: return q["x"] / 21.0 + q["z"] / 15.0 > 0.50)
		if laag == 0: for q: Array in [[-18, -9, 3], [15, -13, 2], [-10, 13, 2]]: Vorm.bx(v, q[0], 0, q[1], 5, q[2], 2, Palet.WATER[0])
		uit["einde/wak%s" % ["", "_voor"][laag]] = Top.zacht(v)

static func _bedden(uit: Dictionary) -> void:
	# het bed van Vries: een matras van sneeuw, een kussen en een dekentje
	var v: Array = []
	Vorm.ell(v, 0, 1, 0, 22, 5, 11, S[0], {"e": 3.0, "ymin": 0})
	Vorm.ell(v, -15, 6, 0, 5, 3, 7, Palet.LILA[1], {"e": 2.8})
	for x in range(6, 20): for z in range(-12, 13): Vorm.bx(v, x, 6 - absi(z) / 4 - int(x > 17) * 2, z, 1, 1, 1, Palet.BLAUW[1 if (x / 2 + z / 3) % 2 else 2])
	uit["einde/ovenbed"] = Top.zacht(v)
	v = []                                                            # een hele grote bol deeg, met meel erop
	Vorm.ell(v, 0, 2, 0, 24, 7, 13, Palet.PLEISTER[1], {"e": 2.6, "ymin": 0})
	Vorm.ell(v, -14, 6, 2, 9, 5, 8, Palet.PLEISTER[1], {"e": 2.4})
	for q: Dictionary in v: if Ruis.vlek(q["x"], q["z"], 6.0, 9) > 0.62: q["k"] = Palet.WITHOUT[0]
	uit["einde/deeg"] = Art.bak(v)
	# het logeerbed onder het ronde raam
	v = []
	for x: int in [-22, 20]:
		Vorm.bx(v, x, 0, -9, 3, 14 if x < 0 else 9, 19, Palet.HOUT[2])
		Vorm.bx(v, x, 14 if x < 0 else 9, -10, 3, 2, 21, Palet.HOUT[1])
	Vorm.bx(v, -19, 4, -9, 39, 4, 19, Palet.HOUT[3])
	Vorm.ell(v, 1, 7, 0, 20, 6, 10.5, S[0], {"e": 3.2, "ymin": 7})
	Vorm.ell(v, -13, 11, 0, 5, 3, 7, Palet.ROZE[1], {"e": 2.8})
	for z: int in [9, 10]: for i in 12: Vorm.bx(v, -14 + i * 3, 4 - Ruis.heel(i, z, 3) % 3, z, 2, 5, 1, S[0])
	uit["einde/logeerbed"] = Top.zacht(v)
	# het bed van blad van Brom, met een rand ervoor
	for laag in 2:
		v = []
		for x in range(-30, 31):
			for z in range(-20, 21):
				var d := Vector2(x / 29.0, z / 19.0).length()
				if d > 1.0: continue
				var hoog := 3 + int(7.0 * smoothstep(0.45, 0.85, d) * (1.0 - smoothstep(0.92, 1.0, d))) + Ruis.heel(x >> 1, z >> 1, 5) % 3
				if laag == 1 and (d < 0.66 or x / 29.0 + z / 19.0 < 0.55): continue
				for y in range(maxi(0, hoog - 4), hoog): v.append({"x": x, "y": y, "z": z, "k": Palet.HERFST[1 + Ruis.heel(x >> 1, (z >> 1) + y * 7, 6) % 4]})
		uit["einde/bed%s" % ["", "_voor"][laag]] = Art.bak(v)

## Een zak meel, open van boven, met een grote hap lucht erin.
static func _zak(uit: Dictionary) -> void:
	for laag in 2:
		var v: Array = []
		for y in range(0, 34):
			var r := 19.0 + 2.6 * sin(y * 0.10) - 3.0 * maxf(0.0, y - 24.0) / 9.0 + (2.5 if y > 30 else 0.0)
			for x in range(-25, 26):
				for z in range(-25, 26):
					var d := Vector2(x, z).length() + 0.8 * sin(atan2(z, x) * 7.0) * float(y > 22)
					if d > r or d < r - 2.5 and y > 0: continue
					var k: Color = Palet.WITHOUT[1 if Ruis.punt((x + z) >> 1, y >> 1, 3) > 0.3 else 2]
					if y in [9, 10, 11]: k = Palet.BLAUW[2]
					if x + z > 18 and y in range(15, 24) and absi(x - z) < 9 and (absi(x - z) + y) % 4 < 2: k = Palet.GEEL[3]
					v.append({"x": x, "y": y, "z": z, "k": k})
			if y == 24 and laag == 0: for x in range(-17, 18): for z in range(-17, 18): if Vector2(x, z).length() < 17: v.append({"x": x, "y": 24 + int(Ruis.vlek(x, z, 6.0, 2) * 3), "z": z, "k": Palet.WITHOUT[0]})
		if laag == 1: v = v.filter(func(q: Dictionary) -> bool: return q["x"] + q["z"] > 2)
		uit["einde/zak%s" % ["", "_voor"][laag]] = Art.bak(v)
	var p: Array = []
	Vorm.ell(p, 0, 0, 0, 30, 3, 20, Palet.WITHOUT[0], {"e": 2.0, "ymin": 0})
	uit["einde/meel"] = Art.bak(p.filter(func(q: Dictionary) -> bool: return Vector2(q["x"] / 30.0, q["z"] / 20.0).length() < 0.75 + 0.3 * Ruis.vlek(q["x"], q["z"], 7.0, 4)))

## De slaaptent van Knol: blad op stokken, met een kier. 0 gewoon, 1 hij bolt, 2 twee ogen in de kier, 3 die ogen knipperen.
static func _tent(uit: Dictionary) -> void:
	for k in 4:
		var v: Array = []
		var bol: float = [0.0, 6.0, 1.5, 1.5][k]
		for y in 34:
			var r := (19.0 + bol * 0.4) * pow(1.0 - y / 36.0, 0.85) + bol * sin(y / 34.0 * PI)
			for x in range(-27, 28):
				for z in range(-27, 28):
					var d := Vector2(x, z).length() + 1.6 * (Ruis.punt(x >> 1, (z >> 1) + y / 2 * 7, 5) - 0.5)
					if d > r or d < r - 2.6 and y < 32: continue
					var c := Ruis.heel((x >> 1) + 3, (z >> 1) + (y / 2) * 9, 7) % 9
					v.append({"x": x, "y": y, "z": z, "k": Palet.HERFST[[1, 2, 2, 3, 2, 3, 4, 2, 0][c]]})
		for i in 4: Vorm.tak(v, Vector3(0, 30, 0), Vector3([-5, 4, 6, -3][i], 41, [3, 5, -5, -6][i]), 0.7, Palet.HOUT[4])
		# de kier: een punt van wit doek, donker van binnen
		var d := Penseel.new(40, 40)
		var br := 9.0 + bol * 0.4
		d.vh([[20, 5], [20 + br + 3, 35], [20 - br - 1, 35]], Palet.WITHOUT, {"toon": 0})
		d.vh([[20, 10], [20 + br, 36], [20 - br + 2, 36]], [Palet.GROT[5]], {"toon": 0, "glad": true})
		if k >= 2:
			for s: int in [-1, 1]:
				if k == 2:
					d.ov(20.5 + s * 3.6, 25, 2.9, 3.2, [Palet.LICHT], {"toon": 0, "glad": true, "lijn": false})
					d.bk(20 + s * 3.6 - 0.6, 24, 21.4 + s * 3.6, 27, [OOG], {"toon": 0, "glad": true, "lijn": false})
				else: d.st([[18 + s * 3.6, 25.5], [23 + s * 3.6, 25.5]], 1.4, [Palet.LICHT], {"toon": 0, "glad": true, "lijn": false})
		uit["einde/tent/%d" % k] = Top.op_elkaar([[Art.bak(v), 0, 0], [Art.Plaat.new(d.klaar(), -20, -36), 20 + int(bol * 1.6), 12 + int(bol * 0.7)]])

static func _ballen(uit: Dictionary) -> void:
	var t := Penseel.new(48, 48)                          # een sneeuwbal waar een kop uit steekt: alleen de voorkant
	t.ov(24, 26, 15, 14, [S[0], S[0], S[1], S[3], S[4]], {"bol": true, "toon": 1})
	for q: Array in [[18, 32], [28, 34], [31, 25]]: t.ov(q[0], q[1], 3, 1.8, [S[2]], {"lijn": false, "glad": true, "toon": 0})
	uit["einde/balletje"] = Spullen.mid(t)
	for k in 2: _bol(uit, k)

## Een sneeuwbal met een kuil erin waar een kop uit komt: `bol/k` ligt erachter, `bol/k_voor` eroverheen. De rand van de kuil is laag in het midden (daar komt
## de kin) en loopt opzij omhoog. 0 gewoon, 1 voor een brede kop. Voetpunt = het midden van de rand.
static func _bol(uit: Dictionary, k: int) -> void:
	var rx: float = [21.0, 27.0][k]
	var ry: float = [18.0, 21.0][k]
	var c := Vector2(36, 32)
	var rij: Array = [S[0], S[0], S[1], S[3], S[4]]
	var t := Penseel.new(72, 64)
	t.ov(c.x, c.y, rx, ry, rij, {"bol": true, "toon": 1})
	for q: Array in [[-9, 9], [5, 12], [13, 5], [-2, 5]]: t.ov(c.x + q[0], c.y + q[1], 3.2, 1.8, [S[2]], {"lijn": false, "glad": true, "toon": 0})
	var heel: Image = t.klaar()
	var achter: Image = heel.duplicate()
	var voor: Image = heel.duplicate()
	for x in 72:
		var u := absf(x - c.x) / rx
		var rand := c.y - 1.0 - (ry * 0.62) * pow(minf(u, 1.0), 2.4) + roundf(sin(x * 0.9 + k) * 0.9)
		for y in 64:
			if voor.get_pixel(x, y).a == 0.0: continue
			if y < rand:
				voor.set_pixel(x, y, Color(0, 0, 0, 0))
				if u < 0.86 and y > c.y - ry * sqrt(maxf(0.0, 1.0 - u * u)) + 4.0: achter.set_pixel(x, y, S[4] if y < rand - 5.0 else S[5])      # in de kuil is het donkerder
			elif y < rand + 1.0: voor.set_pixel(x, y, Color("#8D9CCB"))
			elif y < rand + 3.0: voor.set_pixel(x, y, S[0])
	for q: Array in [["", achter], ["_voor", voor]]:
		var r: Rect2i = q[1].get_used_rect()
		uit["einde/bol/%d%s" % [k, q[0]]] = Art.Plaat.new(q[1].get_region(r), r.position.x - int(c.x), r.position.y - int(c.y))

# ------------------------------------------------------------------ acht vakjes voor het plakboek, 40 x 30

static func _vakjes(uit: Dictionary) -> void:
	var lucht := func(k: Color, onder: Color, rij := 20) -> Penseel:
		var t := Penseel.new(40, 30)
		t.bk(0, 0, 40, 30, [k], {"glad": true, "toon": 0})
		t.bk(0, rij, 40, 30, [onder], {"glad": true, "toon": 0, "lijn": false})
		return t
	var slee := func(t: Penseel, x: float, y: float, h := 0.0) -> void:
		var r := Vector2.from_angle(deg_to_rad(h))
		var o := r.orthogonal()
		var q := func(a: float, b: float) -> Array: return [x + r.x * a + o.x * b, y + r.y * a + o.y * b]
		t.st([q.call(-9, -4), q.call(8, -4)], 3, Palet.ROOD, {"lijn": false})
		t.st([q.call(-9, 0), q.call(9, 0), q.call(12, -4)], 1.6, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})
	var t: Penseel = lucht.call(Palet.LILA[1], S[1])                  # wak
	t.ov(20, 23, 15, 5, [Palet.WATER[3]], {"toon": 0})
	slee.call(t, 18, 20, 24.0)
	t.ov(30, 11, 4, 2.6, Palet.HERFST, {"toon": 2})
	t.vh([[34, 11], [38, 8], [38, 14]], Palet.HERFST, {"toon": 2})
	uit["vakje/wak"] = _af(t)
	t = lucht.call(Palet.LILA[1], S[1])                               # hut
	t.vh([[6, 24], [18, 4], [30, 24]], [S[0], S[0], S[1], S[3]], {"toon": 1})
	t.vh([[12, 24], [18, 11], [24, 24]], Palet.HOUT, {"toon": 2})
	t.bk(16, 17, 21, 24, Palet.ROOD, {"toon": 2})
	slee.call(t, 28, 26)
	uit["vakje/hut"] = _af(t)
	t = lucht.call(Palet.MINT[1], Palet.HOUT[1])                      # oven
	t.ov(18, 20, 14, 13, Palet.BAKSTEEN, {"toon": 2, "bol": true})
	t.bk(3, 24, 34, 30, Palet.BAKSTEEN, {"toon": 3})
	t.ov(20, 21, 6, 5, [Palet.GROT[4]], {"toon": 0})
	slee.call(t, 27, 23, 12.0)
	for q: Array in [[30, 9, 4], [35, 5, 3], [26, 5, 2.4]]: t.ov(q[0], q[1], q[2], q[2], [Palet.GROT[1]], {"toon": 0, "glad": true, "lijn": false})
	uit["vakje/oven"] = _af(t)
	t = lucht.call(Palet.HOUT[4], Palet.HOUT[3], 24)                  # zolder
	t.ov(23, 11, 9, 9, Palet.WITHOUT, {"toon": 1})
	t.ov(23, 11, 7, 7, [Palet.BLAUW[1]], {"toon": 0, "glad": true})
	t.slinger([[26, 12], [18, 18], [24, 24], [36, 25]], 1.8, Palet.ROOD, {"toon": 2, "lijn": false, "glad": true})
	slee.call(t, 13, 24, -18.0)
	uit["vakje/zolder"] = _af(t)
	t = lucht.call(Palet.BLAUW[1], Palet.STEEN[2], 23)                # troon
	t.bk(11, 6, 29, 25, Palet.STEEN, {"toon": 1})
	t.vh([[11, 7], [11, 1], [15, 4], [20, 0], [25, 4], [29, 1], [29, 7]], Palet.GEEL, {"toon": 2})
	t.stip([[17, 11], [23, 11], [18, 11], [24, 11]], OOG)
	slee.call(t, 20, 21)
	uit["vakje/troon"] = _af(t)
	t = lucht.call(Palet.HOUT[4], Palet.HOUT[1], 22)                  # meel
	t.ov(20, 26, 17, 4, [Palet.WITHOUT[0]], {"toon": 0})
	t.vh([[10, 27], [8, 14], [32, 14], [30, 27]], Palet.WITHOUT, {"toon": 1})
	t.bk(9, 20, 31, 23, Palet.BLAUW, {"toon": 2, "lijn": false})
	slee.call(t, 21, 12, -28.0)
	for q: Array in [[8, 6, 3], [33, 8, 3.4], [15, 3, 2]]: t.ov(q[0], q[1], q[2], q[2], [Palet.WITHOUT[0]], {"toon": 0, "glad": true, "lijn": false})
	uit["vakje/meel"] = _af(t)
	t = lucht.call(Palet.BLAUW[0], Palet.GRAS[2], 20)                 # tent
	t.ov(16, 21, 14, 15, Palet.HERFST, {"toon": 2, "bol": true})
	t.vh([[12, 28], [16, 13], [21, 28]], [Palet.GROT[4]], {"toon": 0})
	t.stip([[15, 21], [18, 21]], Palet.LICHT)
	slee.call(t, 29, 24, -14.0)
	uit["vakje/tent"] = _af(t)
	t = lucht.call(Palet.HOUT[4], Palet.HOUT[2], 20)                  # bed
	t.ov(20, 24, 17, 6, Palet.HERFST, {"toon": 2})
	t.ov(12, 18, 6, 5.4, Palet.HOUT, {"toon": 4, "bol": true})
	t.stip([[10, 18], [11, 19], [13, 19], [14, 18]], OOG)
	slee.call(t, 25, 20, 8.0)
	t.zet(29, 3, ["wwww", "..w.", ".w..", "wwww"])
	uit["vakje/bed"] = _af(t)

static func _af(t: Penseel) -> Art.Plaat:
	var img: Image = t.klaar(false)
	for x in 40: for y in 30: if x in [0, 39] or y in [0, 29]: img.set_pixel(x, y, Color("#6B5876"))
	return Art.Plaat.new(img, 0, 0)
