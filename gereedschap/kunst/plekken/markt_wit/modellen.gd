# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De witte markt: gevels met lege borden, de put met de vliegerlijn, de kaastafel, de kar, de volle brievenbus, de krant en de verfpot.
## Alles waar woorden op stonden staat in borden.gd, wat er al was in oud.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Tex := preload("res://plekken/markt_wit/texturen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Klein := preload("res://plekken/markt_zaal/klein.gd")
const B := preload("res://plekken/markt_wit/borden.gd")
const Oud := preload("res://plekken/markt_wit/oud.gd")
const Hol := preload("res://plekken/hol/modellen.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const S: Array = Palet.SNEEUW
const DAKHOOG := 26

static func tabel() -> Dictionary:
	return {"gevel": gevel, "opschrift": opschrift, "put": put, "put_ballon": put_ballon, "haan": Markt.haan, "vliegerlijn": vliegerlijn,
		"lijn": B.lijn, "bord": B.bord, "groepje": B.groepje, "spandoek": B.spandoek, "slingers": B.slingers,
		"kaastafel": kaastafel, "kazen": Markt.kazen, "kaartjes": kaartjes, "kar": kar, "karkaart": karkaart, "brievenbus": brievenbus, "bankje": bankje, "krant": krant, "verf": verf,
		"luiken": Markt.luiken, "vlinder": Markt.vlinder, "molentje": Markt.molentje, "halmen": halmen, "schoof": schoof,
		"mat": Oud.mat, "stenen": Oud.stenen, "kiezels": Oud.kiezels, "stoeltje": Oud.stoeltje, "stoeltje_s": Oud.stoeltje_s, "hoopje": Oud.hoopje, "niets": Oud.niets,
		"zonnebloem": zonnebloem, "belboom": belboom, "mussennest": Oud.mussennest, "zak": Hol.zak, "stoet": stoet}

static func _nieuw(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)
static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Oud.niets() if r.size.x == 0 else Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

# ------------------------------------------------------------------ gevels

## Een huis, de voorkant op z = 0. ramen [[x, y, b, h, luiken], ...], deur (x of -1), wit [[x, y, b, h], ...] = een bord zonder woorden, krakeling, nacht.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 26)
	var h: int = p.get("hoog", 30)
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var vorm: String = p.get("top", "tuit")
	var zaad: int = p.get("zaad", 1)
	var nacht: bool = p.get("nacht", false)
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		tops.append(h + Markt._top(vorm, x, b))
		hoogst = maxi(hoogst, tops[x])
	var nok := hoogst - 3
	for z in range(-15, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2])
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 3 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.28: k = muur[1].lerp(muur[2], 0.45)
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	if int(p.get("deur", -1)) >= 0: Markt._deur(v, p.deur, luik, nacht, 12)
	for r: Array in p.get("ramen", []): Markt._raam(v, r[0], r[1], r[2], r[3], luik if r[4] else null, nacht)
	for r: Array in p.get("wit", []):
		Vorm.bx(v, r[0] - 1, r[1] - 1, 1, int(r[2]) + 2, int(r[3]) + 2, 1, H[3])
		Vorm.bx(v, r[0], r[1], 2, r[2], r[3], 1, WIT[1] if nacht else S[0])
	if hoogst - h > 7 and not p.has("top_dicht"):
		for x in b: for y in range(h, hoogst):
			var d := Vector2(x - c, y - h - 4.0).length()
			if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, Markt._glas(nacht, x, y))
			elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.has("krakeling"): Markt._krakeling(v, p.krakeling[0], p.krakeling[1], 1)
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
	return Vorm.draai(v) if p.get("om", false) else v

## De woorden die weer op die borden staan: [[x, y, breed], ...] op dezelfde gevel.
static func opschrift(p := {}) -> Array:
	var v: Array = []
	for r: Array in p.woord: Vorm.bx(v, r[0], r[1], 3, r[2], 1 if r.size() < 5 else r[4], 1, r[3])
	return Vorm.draai(v) if p.get("om", false) else v

# ------------------------------------------------------------------ de put

## Dezelfde put met zijn puntdak, een maat smaller. beeld: 0 de emmer hangt, 1 hij zakt, 2 plons, 3 er komt iets paars boven, 4 en 5 de inktvis op de rand, die zwaait.
static func put(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 12.0, 1, Palet.PLEISTER[3])
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d > 9.6: continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			if d < 7.0:
				Vorm.bx(v, x, 6, z, 1, 1, 1, Palet.WATER[4] if (x + z * 2 + 40) % 9 > 1 else Palet.WATER[2])
				continue
			for y in range(1, 12):
				var laag := (y - 1) / 4
				var voeg := (y - 1) % 4 == 3 or fposmod(a + laag * 17.0, 34.0) < 5.0
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][Ruis.heel(int((a + laag * 17.0) / 34.0), laag, 5) % 3]})
			Vorm.bx(v, x, 12, z, 1, 1, 1, Palet.STEEN[0] if int(a) % 36 > 5 else Palet.STEEN[2])
	for q in [[-8, -1], [7, -1], [-1, -8], [-1, 7]]: Vorm.bx(v, q[0], 12, q[1], 2, DAKHOOG - 11, 2, H[3])
	Vorm.bx(v, -7, DAKHOOG - 2, -1, 15, 2, 2, H[4])
	for j in 11:
		var r := 11.6 - j * 1.02
		for x in range(-13, 14):
			for z in range(-13, 14):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.6: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 11.0
				var naad := fposmod(a, 22.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				Vorm.bx(v, x, DAKHOOG + j, z, 1, 1, 1, Palet.DAKPAN[3] if naad else Palet.DAKPAN[1 if Ruis.heel(int(a / 22.0), j / 2, 4) % 4 == 0 else 2])
	Vorm.cil(v, 0, DAKHOOG + 11, 0, 1.4, 2, Palet.GEEL[3])
	var y0: int = [15, 8, 6, 13, 13, 13][k]
	Vorm.bx(v, 0, y0 + 4, 0, 1, DAKHOOG - y0 - 5, 1, Palet.ZAND[3])
	if k == 2: for q in [[4, 13, 4], [6, 15, 5], [5, 16, 6], [6, 18, 4], [4, 17, 6], [5, 13, 6]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, Palet.WATER[0])
	if k in [1, 2]: return v
	Vorm.cil(v, 0, y0 - 1, 0, 3.2, 5, H[2])
	Vorm.cil(v, 0, y0 + 1, 0, 3.4, 1, Palet.STEEN[3])
	if k == 3:
		Vorm.ell(v, 0, y0 + 5, 0, 4.0, 4.0, 4.0, Palet.LILA[2], {"e": 2.4, "ymin": y0 + 3})
		for q in [[4, 1], [1, 4]]: Vorm.bx(v, q[0], y0 + 5, q[1], 1, 2, 1, OOG)
	if k > 3:
		Vorm.ell(v, 6, 16.4, 6, 5.0, 5.4, 5.0, Palet.LILA[2], {"e": 2.4, "ymin": 12})
		Markt._ogen(v, 11, 6, 3, 14, 4, 1)
		for q in [[10, 12], [11, 11], [12, 10]]: Vorm.bx(v, q[0] - 1, 12, q[1] - 1, 1, 1, 1, Palet.ROZE[3])
		for q in [[10, 3], [3, 10], [11, 7], [7, 11]]:
			Vorm.bx(v, q[0], 8 if q[0] + q[1] > 15 else 10, q[1], 2, 5, 2, Palet.LILA[3])
			Vorm.bx(v, q[0], 8 if q[0] + q[1] > 15 else 10, q[1], 2, 1, 2, Palet.ROZE[2])
		for kant in 2:
			var hoog := kant == k - 4
			var a := Vector3(10, 14, 3) if kant else Vector3(3, 14, 10)
			var b := (Vector3(16, 22, -2) if hoog else Vector3(16, 12, 0)) if kant else (Vector3(-2, 22, 16) if hoog else Vector3(0, 12, 16))
			Vorm.tak(v, a, b, 0.9, Palet.LILA[3])
			Vorm.bx(v, roundi(b.x) - 1, roundi(b.y), roundi(b.z) - 1, 2, 2, 2, Palet.ROZE[2])
	return v

## De inktvis houdt een lege tekstballon omhoog.
static func put_ballon(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(50, 38)
	t.bk(3, 2, 47, 26, WIT, {"rond": 7, "toon": 0})
	t.vh([[28, 24], [38, 24], [34, 35]], WIT, {"toon": 0, "lijn": false})
	t.stip([[17, 14], [18, 14], [25, 14], [26, 14], [33, 14], [34, 14]] if k == 1 else [], WIT[3])
	return Oud.samen([[Art.bak(put({"beeld": 4 + k})), 0, 0], [Art.Plaat.new(t.klaar(), -34, -36), -36 if k == 0 else 36, -38]])

## De lijn van je bed: rood met wit, strak omhoog het beeld uit, met een knoop aan het dakje en vier strikjes. Voetpunt: de knoop. beeld 0 tot 3: hij trilt.
static func vliegerlijn(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var hoog: int = p.hoog
	var img := _nieuw(24, hoog + 8)
	for y in hoog:
		var t := float(y) / hoog
		var x := 12 + roundi(t * 3.0 + sin(PI * t) * [0.0, 1.2, 0.0, -1.2][k])
		_stip(img, x, hoog - y, Palet.ROOD[2] if (y / 3) % 3 else WIT[0])
		_stip(img, x + 1, hoog - y, Palet.ROOD[3])
	var i := 0
	for y in [34, 66, 98, 130]:
		var t := float(y) / hoog
		var x := 12 + roundi(t * 3.0 + sin(PI * t) * [0.0, 1.2, 0.0, -1.2][k])
		var rij: Array = [Palet.BLAUW, Palet.GEEL, Palet.MINT, Palet.LILA][i]
		var pl := Teken.vel([["aa.....aa", "abba.abba", "abbbcbbba", "abbacabba", "aa.....aa"], ["a.......a", "aba...aba", "abbacabba", "abbbcbbba", "aaa...aaa"]][(k / 2 + i) % 2], {"a": rij[3], "b": rij[1], "c": rij[4]}, 0, 0)
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(x - 4, hoog - y - 2))
		i += 1
	for q in [[-1, 0], [0, 0], [1, 0], [2, 0], [-1, 1], [0, 1], [1, 1], [2, 1], [-2, 2], [3, 3], [-2, 3]]: _stip(img, 12 + q[0], hoog + q[1], Palet.ROOD[2 if q[1] == 0 else 3])
	return Art.Plaat.new(img, -12, -hoog)

# ------------------------------------------------------------------ de kaas

## Een lage toonbank met een gestreept kleed, zonder dak: anders zag je de borden niet.
static func kaastafel(p := {}) -> Array:
	var v: Array = []
	for x in range(-14, 15):
		for z in range(-5, 6):
			var streep := posmod(x + 14, 8) < 4
			var k: Color = Palet.GEEL[2] if streep else WIT[0]
			Vorm.bx(v, x, 9, z, 1, 1, 1, k)
			if z == 5 or absi(x) == 14 or z == -5:
				Vorm.bx(v, x, 3 + (1 if posmod(x + z, 3) == 0 else 0), z, 1, 6, 1, k if z == 5 or z == -5 else (Palet.GEEL[2] if posmod(z + 5, 5) < 3 else WIT[0]))
	for q in [[-13, -4], [13, -4], [-13, 4], [13, 4]]: Vorm.bx(v, q[0], 0, q[1], 1, 4, 1, H[4])
	for j in 3: Markt._kaasje(v, -10, 10 + j * 3, -1, [Palet.GEEL, Palet.ROOD, Palet.GEEL][j])
	Markt._kaasje(v, 10, 10, 0, Palet.HERFST)
	Markt._kaasje(v, 10, 13, 0, Palet.GEEL)
	return Vorm.draai(v) if p.get("om", false) else v

## Drie kaartjes op een prikker. vol: er staat weer een prijs op; beeld 1, 2: het middelste draait zich om (een hart).
static func kaartjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(76, 74)
	var i := 0
	for q: Array in [[10, 48], [37, 63], [62, 25]]:
		if i == 1: t.st([[q[0] - 4, q[1] - 5], [q[0], q[1] - 9], [q[0] + 4, q[1] - 5]], 1, [H[4]], {"lijn": false, "glad": true})
		else: t.st([[q[0], q[1] + 4], [q[0], q[1] + 13]], 1, [H[4]], {"lijn": false, "glad": true})
		var half := 6.5
		if i == 1 and k == 1: half = 2.0
		t.bk(q[0] - half, q[1] - 5, q[0] + half, q[1] + 5, [S[0], S[0], S[0], S[2], S[3]], {"rond": 1.4, "toon": 1})
		if i == 1 and k == 2: t.zet(q[0] - 3, q[1] - 3, ["rr.rr", "rrrrr", ".rrr.", "..r.."].map(func(r): return r), {"r": Palet.ROOD[2]})
		elif p.get("vol", false):
			for x in range(-4, 1): for y in 2: t.stip([[q[0] + x, q[1] - 2 + y]], Palet.HOUT[5])
			for x in range(-4, 4): t.stip([[q[0] + x, q[1] + 2]], Palet.ROOD[3])
		i += 1
	return Art.Plaat.new(t.klaar(), -37, -52)

# ------------------------------------------------------------------ de kar, de brievenbus

## De kar met hoeden, op vier vijfde. 0 tot 5 zoals altijd (2 tot 5: de mol past hoeden).
static func kar(p := {}) -> Array: return Klein.klein(Markt.hoedenkar(p), 0.86)

## Het kaartje aan de kar: aan een touwtje over de rand. vol: de woorden staan erop; anders een krasje.
static func karkaart(p := {}) -> Art.Plaat:
	var t := Penseel.new(26, 26)
	t.st([[8, 1], [13, 5], [18, 2]], 1, [H[4]], {"lijn": false, "glad": true})
	t.vh([[3, 5], [22, 5], [23, 21], [4, 22]], [S[0], S[0], S[0], S[2], S[3]], {"toon": 1})
	if p.get("vol", false):
		B._streepjes(t, 7, 9, [4, 6], Palet.LILA[5])
		B._streepjes(t, 7, 13, [8], Palet.LILA[5])
	else: t.stip(B.KRAS.map(func(k): return [6 + k[0], 8 + k[1]]), Palet.STEEN[3])
	B._streepjes(t, 7, 17, [5, 5], Palet.LILA[5])
	return Art.Plaat.new(t.klaar(), -13, -22)

static func _brief(b: int, h: int, hoek: float) -> Image:
	var t := Penseel.new(24, 22)
	t.bk(12 - b / 2.0, 11 - h / 2.0, 12 + b / 2.0, 11 + h / 2.0, [S[0], S[0], S[1], S[2], S[4]], {"hoek": hoek, "toon": 1})
	var r := Vector2.from_angle(deg_to_rad(hoek))
	var o := Vector2(-r.y, r.x)
	var m := Vector2(12, 11)
	for z in [-1.0, 1.0]:
		var a: Vector2 = m + r * z * (b / 2.0 - 1.0) - o * (h / 2.0 - 1.0)
		t.st([[a.x, a.y], [m.x + o.x, m.y + o.y]], 1, [S[4]], {"lijn": false, "glad": true, "op": true})
	return t.klaar()

## De rode brievenbus, tot de klep vol witte brieven; ze puilen eruit en liggen om zijn voet. beeld 0 tot 5 zoals altijd: ogen, hap, kauw, dikke wangen, boer.
static func brievenbus(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var l: Array = []
	for q in [[-16, -4, 12, 8, 14.0], [6, -2, 13, 8, -20.0], [-9, -1, 12, 8, 30.0]]: l.append([Art.Plaat.new(_brief(q[2], q[3], q[4]), -12, -11), q[0], q[1]])
	l.insert(1, [Art.bak(Markt.gulzig(p)), 0, 0])
	if k in [0, 1, 4]:
		for q in [[-10, -28, 11, 8, 62.0], [-4, -25, 11, 8, 95.0], [-13, -22, 11, 8, 30.0]]: l.append([Art.Plaat.new(_brief(q[2], q[3], q[4]), -12, -11), q[0], q[1] + (2 if k == 1 else 0)])
	return Oud.samen(l)

# ------------------------------------------------------------------ vooraan: de krant op het bankje, en de verf

static func bankje(p := {}) -> Array:
	var v: Array = []
	for x in [-11, 10]:
		Vorm.bx(v, x, 0, -4, 2, 15, 2, H[4])
		Vorm.bx(v, x, 0, 3, 2, 9, 2, H[4])
		Vorm.bx(v, x, 8, -3, 2, 1, 8, H[3])
	for z in [-2, 1, 4]: Vorm.bx(v, -12, 6, z, 25, 1, 2, Palet.BLAUW[2 if z == 1 else 1])
	for y in [9, 12]: Vorm.bx(v, -12, y, -2, 25, 2, 1, Palet.BLAUW[1 if y > 9 else 2])
	return Vorm.draai(v) if p.get("om", false) else v

## De krant hangt open over de leuning en de zitting. vol: kolommen en een plaatje. slak 1 tot 5: zij kruipt eroverheen en laat een streep na.
static func krant(p := {}) -> Art.Plaat:
	var vol: bool = p.get("vol", false)
	var slak := int(p.get("slak", 0))
	var t := Penseel.new(52, 48)
	var r := [S[0], S[0], S[1], S[2], S[3]]
	# links over de leuning, rechts op de zitting: een vouw in het midden
	t.vh([[8, 14], [24, 6], [30, 20], [14, 28]], r, {"toon": 1})
	t.vh([[14, 28], [30, 20], [44, 27], [28, 35]], r, {"toon": 0})
	t.st([[14, 28], [30, 20]], 1, [S[3]], {"lijn": false, "glad": true})
	if vol:
		for j in 3:
			for w in [[0, 5], [7, 6]]:
				for i in w[1]: t.stip([[12 + j * 2 + w[0] + i, 17 + j * 4 - (w[0] + i) / 2]], Palet.STEEN[5])
		for j in 3: for i in 11: t.stip([[20 + j * 4 + i, 27 + j * 2 - i / 2]], Palet.STEEN[5] if (i + j) % 5 else S[0])
	if slak > 0:
		var baan := [Vector2(20, 29), Vector2(25, 28), Vector2(30, 28), Vector2(35, 27), Vector2(38, 27)]
		for j in range(0, slak * 4):
			var q: Vector2 = Vector2(17, 30).lerp(baan[slak - 1], float(j) / (slak * 4))
			t.stip([[int(q.x), int(q.y) + 1]], Palet.BLAUW[2])
		var m: Vector2 = baan[slak - 1]
		t.ov(m.x + 1, m.y - 1, 5.0, 2.0, Palet.PLEISTER, {"toon": 2})
		t.ov(m.x - 1, m.y - 4, 3.6, 3.6, Palet.ROZE, {"toon": 2, "bol": true})
		t.stip([[int(m.x) - 1, int(m.y) - 4], [int(m.x), int(m.y) - 4], [int(m.x), int(m.y) - 5]], Palet.ROZE[4])
		t.st([[m.x + 5, m.y - 2], [m.x + 6, m.y - 6]], 1, [Palet.PLEISTER[3]], {"lijn": false})
		t.stip([[int(m.x) + 6, int(m.y) - 7]], OOG)
	return Art.Plaat.new(t.klaar(), -24, -38)

## Een pot gele verf met een kwast erop. beeld 1 tot 3: het deksel wipt op; 4: de pot kijkt je aan.
static func verf(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.3, 7, WIT[1])
	Vorm.cil(v, 0, 6, 0, 4.6, 1, Palet.STEEN[2])
	Vorm.cil(v, 0, 6, 0, 3.4, 1, Palet.GEEL[2])
	for q in v:
		var d := Vector2(q["x"], q["z"]).length()
		if q["y"] in [2, 3] and d > 3.0: q["k"] = Palet.GEEL[2]
		if d > 3.4 and q["y"] > 3 and (int(q["x"]) == 4 and int(q["z"]) == 1 or int(q["z"]) == 4 and int(q["x"]) == 0): q["k"] = Palet.GEEL[2]
	for q in [[6, 2], [5, 3], [6, 3]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 2, Palet.GEEL[2])
	var y: int = [7, 9, 13, 9, 11][k]
	Vorm.cil(v, 0, y, 0, 4.6, 1, Palet.STEEN[1])
	Vorm.bx(v, -3, y + 1, 0, 7, 1, 1, H[2])
	Vorm.bx(v, 4, y + 1, -1, 1, 2, 3, Palet.STEEN[3])
	Vorm.bx(v, 5, y + 1, -1, 3, 2, 3, Palet.GEEL[2])
	if k > 0:
		Vorm.cil(v, 0, 7, 0, 3.4, 1 if k in [1, 3] else 2, Palet.GEEL[1])
		if k in [2, 4]: for q in [[3, 1], [1, 3]]: Vorm.bx(v, q[0], 7, q[1], 1, 2, 1, OOG)
	return Art.bak(v)

# ------------------------------------------------------------------ het koren

static func _halm(img: Image, x: int, y: int, hoog: int, zaad: int, s := 1.0, buig := 0.0) -> void:
	var k: Array = Tex.KOREN
	var licht := Ruis.heel(zaad, 5, 1) % 3
	var aar := 6 if s > 0.7 else (4 if s > 0.35 else 3)
	var scheef := (Ruis.heel(zaad, 6, 1) % 3 - 1) * 1.5 * s + buig
	for j in hoog:
		var t := float(j) / hoog
		var px := x + roundi(scheef * t * t)
		if j < hoog - aar: _stip(img, px, y - j, k[4 if t < 0.35 else 3])
		else:
			var i := j - (hoog - aar)
			_stip(img, px, y - j, k[(0 if licht == 0 else 1) if i % 2 else 1 + (1 if licht == 2 else 0)])
			if s > 0.35 and i < aar - 1: _stip(img, px + 1, y - j, k[1 if i % 2 else 0])
			if s > 0.7 and i < aar - 1: _stip(img, px - 1, y - j, k[2 if i % 2 else 3])

## Een pol koren die wiegt (4 beeldjes); b breed, h hoog.
static func halmen(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 34)
	var h: int = p.get("h", 34)
	var img := _nieuw(b + 20, h + 10)
	var w: float = [0.0, 1.6, 2.6, 1.4][int(p.get("beeld", 0))]
	var n := b * 3 / 4
	for i in n:
		var x := 10 + int(Ruis.punt(i, 2, p.get("zaad", 1)) * b)
		_halm(img, x, h + 9 - int((1.0 - float(i) / n) * 7.0), int(h * (0.62 + 0.36 * Ruis.punt(i, 3, 4)) * (0.6 + 0.4 * sin(PI * clampf(float(x - 10) / b, 0.08, 0.92)))), i * 7 + int(p.get("zaad", 1)), p.get("s", 1.0), w)
	return _snij(img, -b / 2 - 10, -h - 9)

## Een korenschoof: een bos halmen, in het midden gebonden, met twee klaprozen erin.
static func schoof(p := {}) -> Art.Plaat:
	var img := _nieuw(44, 46)
	var z0: int = p.get("zaad", 1)
	for i in 46:
		var u := (Ruis.punt(i, 1, z0) - 0.5) * 2.0
		var hoog := int(27.0 + 7.0 * Ruis.punt(i, 2, z0) - absf(u) * 5.0)
		var k: Array = Tex.KOREN
		for j in hoog:
			var t := float(j) / hoog
			var br := lerpf(7.5, 3.6, t / 0.42) if t < 0.42 else lerpf(3.6, 12.0, (t - 0.42) / 0.58)
			var x := 21 + roundi(u * br)
			var y := 43 - j + int(absf(u) * 1.6)
			if j < hoog - 7: _stip(img, x, y, k[[3, 2, 4][i % 3]])
			else:
				_stip(img, x, y, k[(j + i) % 3])
				_stip(img, x + 1, y, k[1 - j % 2])
	for x in range(-4, 5): for y in 3: _stip(img, 21 + x, 28 + y + absi(x) / 4, [Palet.BLAUW[2], Palet.BLAUW[3], Palet.BLAUW[4]][y])
	for q in [[13, 14], [28, 10], [22, 17]]:
		for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [1, -1], [-1, -1]]: _stip(img, q[0] + d[0], q[1] + d[1], Palet.ROOD[2 if d[0] < 1 else 1])
		_stip(img, q[0], q[1], Palet.LILA[5])
	B._omlijn(img, Tex.KOREN[5])
	return _snij(img, -21, -43)

# ------------------------------------------------------------------ wat uit je sneeuwdier kwam, een maat kleiner

static func _half(pl: Art.Plaat, f: float) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	img.resize(roundi(img.get_width() * f), roundi(img.get_height() * f), Image.INTERPOLATE_NEAREST)
	return Art.Plaat.new(img, roundi(pl.dx * f), roundi(pl.dy * f))
static func zonnebloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(50, 72)
	var top := Vector2([26, 19, 12][k], [17, 19, 25][k])
	t.slinger([[26, 68], [27, 50], [26 - k, 34], [top.x + 1, top.y + 6]], 3.4, Palet.LOOF, {"toon": 4})
	for q in [[27, 57, 12, -1], [26, 48, 12, 1], [26 - k, 38, 9, -1]]:
		var s: float = q[3]
		t.vh([[q[0], q[1]], [q[0] + s * q[2] * 0.5, q[1] - 6], [q[0] + s * q[2], q[1] - 2], [q[0] + s * q[2] * 0.7, q[1] + 3]], Palet.LOOF, {"toon": 2 if s > 0 else 3})
	for i in 12:
		var h := TAU * i / 12.0
		t.ov(top.x + cos(h) * 9.6, top.y + sin(h) * 9.6, 5.0, 3.0, Palet.GEEL, {"toon": 2 + i % 2, "hoek": rad_to_deg(h)})
	for i in 12:
		var h := TAU * (i + 0.5) / 12.0
		t.ov(top.x + cos(h) * 7.6, top.y + sin(h) * 7.6, 4.2, 2.4, Palet.GEEL, {"toon": 1, "hoek": rad_to_deg(h)})
	t.ov(top.x, top.y, 6.8, 6.8, Palet.AARDE, {"toon": 4, "bol": true})
	t.verf(Rect2i(int(top.x) - 6, int(top.y) - 6, 13, 13), func(x: int, y: int, c: Color): return Palet.AARDE[2] if (x + y) % 3 == 0 and (x - y) % 3 == 0 and Vector2(x - top.x, y - top.y).length() < 5.5 else c)
	t.bk(18, 60, 35, 70, Palet.HERFST, {"toon": 3, "rond": 2})
	t.bk(16, 58, 37, 62, Palet.HERFST, {"toon": 2, "rond": 1})
	return Art.Plaat.new(t.klaar(), -26, -68)
static func belboom(p := {}) -> Art.Plaat: return Oud.belboom(p)

## De stoet, in spiegelbeeld: hij loopt van rechts naar links, Tinus voorop.
static func stoet(p := {}) -> Art.Plaat:
	var pl := Oud.stoet(p)
	var img: Image = pl.img.duplicate()
	img.flip_x()
	return Art.Plaat.new(img, -(pl.dx + img.get_width()), pl.dy)
