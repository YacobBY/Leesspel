# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De gevels van de markt na de storm: dezelfde huizen, met dichte luiken en scheve borden; en wat er aan de lucht hangt.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const M := preload("res://erbij/_modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const _RAND := 0.62

static func _om(v: Array, p: Dictionary) -> Array:
	return Vorm.draai(v) if p.get("om", false) else v

static func _plat(v: Array, rijen: Array, x: int, y: int, z: int, kl: Dictionary) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			var k = kl.get(r[i])
			if k == null: continue
			if k is Array: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z + k[1], 1, 1, k[2], k[0])
			else: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z, 1, 1, 1, k)

static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 28)
	var h: int = p.get("hoog", 40)
	var vorm: String = p.get("top", "trap")
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var nacht: bool = p.get("nacht", false)
	var zaad: int = p.get("zaad", 1)
	var diep := 15
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		var y := h + _top(vorm, x, b)
		tops.append(y)
		hoogst = maxi(hoogst, y)
	# het dak achter de gevel, met de nok naar achteren
	var nok := hoogst - 4
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	# de voorkant
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 3 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.55)
			elif y % 4 == 1 and Ruis.punt(x / 3, y, zaad) < 0.10: k = muur[2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
		# witte rand op de top, een voxel naar voren
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	# een klein rond raampje boven in de top
	if hoogst - h > 9:
		for x in b:
			for y in range(h, hoogst):
				var d := Vector2(x - c, y - h - 4.0).length()
				if p.get("soort", "") == "post":                    # het zolderraam: groot, rond en wijd open
					d = Vector2(x - c, y - h - 6.0).length()
					if d < 4.7: Vorm.bx(v, x, y, 1, 1, 1, 1, (Palet.LICHT_D if d < 3.0 else Palet.HERFST[2]) if nacht else (Palet.HOUT[6] if y > h + 4 else Palet.HOUT[5]))
					elif d < 5.8: Vorm.bx(v, x, y, 1, 1, 1, 2, WIT[0])
					continue
				if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, _glas(nacht, x, y))
				elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.has("muis"):                                       # een deurtje voor de muizen, met een eigen stoepje
		Vorm.bx(v, p["muis"], 4, 1, 5, 8, 1, WIT[0])
		Vorm.bx(v, int(p["muis"]) + 1, 4, 1, 3, 6, 1, Palet.ROOD[2])
		Vorm.bx(v, int(p["muis"]) + 3, 6, 2, 1, 1, 1, Palet.GEEL[2])
		Vorm.bx(v, int(p["muis"]) - 1, 2, 1, 7, 2, 2, Palet.STEEN[1])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
	match p.get("soort", ""):
		"bakker": _bakker(v, b, nacht)
		"post": _post(v, b, luik, nacht)
		"uil": _uilhuis(v, b, luik, nacht)
		_:
			_deur(v, b - 14, luik, nacht)
			_raam(v, 6, 9, 8, 10, luik, nacht)
			_raam(v, 7, 27, 7, 9, luik, nacht)
			if b > 24: _raam(v, b - 12, 27, 7, 9, luik, nacht)
	return _om(v, p)

static func _top(vorm: String, x: int, b: int) -> int:
	var r := mini(x, b - 1 - x)
	match vorm:
		"trap": return mini(r / 3, (b / 2 - 3) / 3) * 4
		"klok":
			var t := (r + 1.0) / (b / 2.0)
			if t < 0.34: return roundi(1 + t * 6.0)
			return roundi(4.0 + 11.0 * sqrt(clampf((t - 0.34) / 0.60, 0.0, 1.0)))
		"tuit": return mini(r + 1, b / 2 - 2)
	return 0

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Palet.BLAUW[0] if posmod(x - y, 7) in [0, 1] else Palet.BLAUW[1]

static func _raam(v: Array, x: int, y: int, b: int, h: int, luik, nacht: bool, _bloem := false) -> void:
	# na de storm zitten alle luiken dicht: twee panelen met een ruitje erin, waar 's avonds licht door valt
	var rij: Array = luik if luik != null else Palet.HOUT
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, WIT[0])
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, WIT[1])
	for kant in 2:
		var hb := b / 2 if kant == 0 else b - b / 2
		_luik(v, x if kant == 0 else x + b / 2, y, hb, h, rij)
	Vorm.bx(v, x + b / 2, y, 1, 1, h, 1, rij[4])
	for q in [x + b / 4, x + b / 2 + b / 4]: for j in 2: Vorm.bx(v, q, y + h - 4 + j, 1, 1, 1, 1, Palet.LICHT_D if nacht else rij[1])
	for q in [[-1, 2], [b - 1, h - 3]]: Vorm.bx(v, x + q[0], y + q[1], 2, 2, 1, 1, Palet.STEEN[4])

static func _luik(v: Array, x: int, y: int, b: int, h: int, rij: Array) -> void:
	Vorm.bx(v, x, y, 1, b, h, 1, rij[3])
	for i in range(1, b - 1):
		for j in range(1, h - 1):
			if j != h / 2: Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, rij[2])

static func _deur(v: Array, x: int, rij: Array, nacht: bool, b := 12) -> void:
	Vorm.bx(v, x, 0, 1, b, 25, 1, WIT[0])
	Vorm.bx(v, x + 1, 0, 1, b - 2, 19, 1, rij[3])
	for i in range(1, b - 3):
		for j in range(2, 17):
			if j in [8, 9] or i == (b - 2) / 2: continue
			Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, rij[2])
	for i in b - 2:                                         # bovenlicht
		for j in 3: Vorm.bx(v, x + 1 + i, 20 + j, 1, 1, 1, 1, _glas(nacht, i, j))
	Vorm.bx(v, x + b - 4, 9, 2, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, x - 1, 0, 1, b + 2, 1, 4, Palet.STEEN[1])

static func _bakker(v: Array, b: int, nacht: bool) -> void:
	# de deur staat open: warm licht van de oven, en de deur zelf hangt tegen de muur
	var x := b - 14
	Vorm.bx(v, x - 1, 0, 1, 14, 28, 1, WIT[0])
	for i in 12:
		for j in 26:
			var t := absf(i - 5.5) / 6.0 + j / 40.0
			var k: Color = Palet.LICHT_D if t < 0.42 else (Palet.HERFST[1] if t < 0.75 else (Palet.HERFST[2] if t < 1.0 else Palet.HERFST[3]))
			Vorm.bx(v, x + i, j, 1, 1, 1, 1, k)
	for q in [[1, 12, 10], [1, 17, 10]]: Vorm.bx(v, x + q[0], q[1], 1, q[2], 1, 1, Palet.HOUT[4])          # planken met brood
	for i in 3:
		for j in [13, 18]: Vorm.bx(v, x + 1 + i * 3 + int(j == 18), j, 1, 2, 2, 1, Palet.HERFST[4 if i % 2 else 3])
	Vorm.bx(v, x - 2, 0, 1, 16, 1, 5, Palet.STEEN[1])
	for z in range(2, 11):                                  # de deur, naar buiten open
		for j in range(1, 26):
			var k: Color = Palet.ROZE[3]
			if z in [4, 5, 7, 8] and j in range(3, 11): k = Palet.ROZE[2]
			elif z in range(4, 9) and j in range(14, 23): k = Palet.LICHT if nacht else Palet.BLAUW[1]
			Vorm.bx(v, x - 1, j, z, 1, 1, 1, k)
	# de etalage zit dicht, en er is een luifeltje blijven hangen
	_raam(v, 2, 8, 9, 13, Palet.ROZE, nacht)
	# de krakeling hangt nog aan een spijker
	var n := v.size()
	_plat(v, ["...ooo...ooo...", "..oOwOo.oOwOo..", ".oOO.OOoOO.OOo.", ".oO...OwO...Oo.", "oOO...OOO...OOo", "oO...OO.OO...Oo", "oOw.OO...OO.wOo", "oOOOO.....OOOOo",
		".oOOO.....OOOo.", "..OOwOOOOOwOO..", "....OOOOOOO...."], b / 2 - 7, 31, 1, {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": WIT[0]})
	_scheef(v, n, b / 2 + 3.0, 38.0, 0.42)

## Draai alles vanaf voxel `van` in het vlak van de muur om (x0, y0): een bord dat nog aan een spijker hangt.
static func _scheef(v: Array, van: int, x0: float, y0: float, hoek: float) -> void:
	var oud := {}
	for i in range(van, v.size()): oud[Vector3i(v[i]["x"], v[i]["y"], v[i]["z"])] = v[i]["k"]
	v.resize(van)
	var c := cos(hoek)
	var s := sin(hoek)
	for z in range(0, 5):
		for x in range(int(x0) - 26, int(x0) + 27):
			for y in range(int(y0) - 26, int(y0) + 27):
				var a := x - x0
				var b := y - y0
				var q := Vector3i(roundi(x0 + a * c + b * s), roundi(y0 - a * s + b * c), z)
				if oud.has(q): v.append({"x": x, "y": y, "z": z, "k": oud[q]})

static func _post(v: Array, b: int, luik: Array, nacht: bool) -> void:
	_deur(v, 4, luik, nacht, 13)
	_raam(v, 21, 9, 6, 11, null, nacht)
	Vorm.bx(v, 0, 26, 1, b, 1, 2, WIT[1])
	var n := v.size()
	Vorm.bx(v, 5, 29, 1, 19, 12, 1, Palet.BLAUW[4])
	Vorm.bx(v, 6, 30, 2, 17, 10, 1, WIT[0])
	for i in 9:                                             # de klep van de brief
		for x in [6 + i, 22 - i]:
			var y := 39 - i * 2 / 3
			Vorm.bx(v, x, y, 2, 1, 40 - y, 1, WIT[1])
			Vorm.bx(v, x, y, 2, 1, 1, 1, WIT[4])
	_plat(v, ["r.r", "rrr", ".r."], 13, 32, 3, {"r": Palet.ROOD[2]})
	_scheef(v, n, 22.0, 38.0, 0.20)

static func _uilhuis(v: Array, b: int, luik: Array, nacht: bool) -> void:
	_deur(v, b - 14, luik, nacht)
	Vorm.bx(v, 0, 26, 1, b, 1, 1, WIT[1])

static func haan(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var g: Array = Palet.GEEL
	var kl := {"w": [g[2], -1, 3], "v": [g[3], -2, 5], "r": Palet.ROOD[2], "t": g[3], "T": g[2], "o": [OOG, -1, 3], "b": Palet.HERFST[3], "p": [g[3], -1, 2]}
	if k >= 4: kl = {"w": [WIT[0], -1, 3], "v": [Palet.HERFST[2], -2, 5], "r": Palet.ROOD[2], "t": Palet.MINT[4], "T": Palet.BLAUW[3], "o": [OOG, -1, 3], "b": g[3], "p": [g[3], -1, 2]}
	var kop: Array = ["..ttt.....r.r.r", ".tTTTt....rrrr.", "tTt.tTt...wwww.", "tt...tT...wwow.", ".ttt.tTt..wwwwb", "tTTTt.TT..wwwwb", "tt.tTtTT.wwwwr.", "t..tTTTwwwwwr.."]
	if k == 5: kop = ["..........r.rbb", "..ttt.....rrrwb", ".tTTTt....wwow.", "tTt.tTt...wwwwb", "tt...tT...wwwrb", ".ttt.tTt..wwww.", "tTTTt.TT..wwww.", "tt.tTtTT.wwwww.", "t..tTTTwwwwww.."]
	var lijf: Array = ["....wwwvvwwww..", "....wwvvvwwww..", ".....wvvvwww...", "......wwwww....", ".......ww......"]
	var y := 3 if k != 6 else 1
	if k < 4:                                               # een windhaan is plat, een echte haan niet
		for c in kl: if kl[c] is Array: kl[c] = kl[c][0]
	_plat(v, kop + lijf, -7, y, 0, kl)
	Vorm.bx(v, 0, 0, 0, 1, y, 1, g[3])
	for i in range(-6, 8): Vorm.bx(v, i, 0, 0, 1, 1, 1, g[4])
	for q in [[5, 1], [6, 1], [-6, 1], [-5, 1]]: Vorm.bx(v, q[0], q[1], 0, 1, 1, 1, g[4])
	for _i in (1 + int(p.get("om", 0)) + k if k < 4 else 3): v = Art.kwartslag(v)      # van goud kijkt hij naar de molen, wakker kijkt hij jou aan
	# het ei: rolt over het dak naar rechts, valt op de klinkers en breekt
	if k == 7: Vorm.ell(v, 4.5, -1, -3.5, 1.9, 2.4, 1.9, Palet.PLEISTER[0], {"e": 2.0})
	if k == 8: Vorm.ell(v, 10, -9, -6, 2.1, 2.1, 2.4, Palet.PLEISTER[0], {"e": 2.0})
	if k == 9: Vorm.ell(v, 15, -24, -8, 1.9, 2.4, 1.9, Palet.PLEISTER[0], {"e": 2.0})
	if k >= 10:
		var grond := -46
		var ei: Array = []
		Vorm.ell(ei, 17, grond + 3, -8, 2.8, 3.2, 2.8, Palet.PLEISTER[0], {"e": 2.0, "ymin": grond})
		if k == 10:
			for q in ei:
				if q["y"] == grond + 3 + (int(q["x"]) + int(q["z"]) & 1): q["k"] = Palet.HOUT[4]
			return v + ei
		v.append_array(ei.filter(func(q): return q["y"] <= grond + 2 + (int(q["x"]) + int(q["z"]) & 1)))
		Vorm.ell(v, 17, grond + 5, -8, 2.3, 2.6, 2.3, g[2], {"e": 2.4, "ymin": grond + 2})
		Vorm.ell(v, 17, grond + 9, -8, 2.4, 2.2, 2.4, g[1], {"e": 2.4})
		Vorm.bx(v, 19, grond + 8, -6, 2, 1, 2, Palet.HERFST[2])
		for q in [[19, -8], [17, -6]]: Vorm.bx(v, q[0], grond + 9, q[1], 1, 2, 1, OOG)
		Vorm.ell(v, 17, grond + 11, -8, 2.4, 1.6, 2.4, Palet.PLEISTER[0], {"e": 2.4, "ymin": grond + 11})     # de schaal als hoedje
	return v

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _omlijn(img: Image) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a < 0.5: continue
				img.set_pixel(x, y, Color(c.r * _RAND, c.g * _RAND, c.b * (_RAND + 0.04)))
				break

static func molentje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(37, 45, false, Image.FORMAT_RGBA8)
	for y in range(17, 44):
		var half := 3.0 + (y - 17) * 0.17
		for x in range(-9, 10):
			if absf(x) > half: continue
			var c: Color = WIT[0] if x > -1 else WIT[2]
			if y > 38: c = Palet.BAKSTEEN[1 if x > -1 else 2]
			if y > 37 and absi(x) < 2: c = Palet.HOUT[4]
			if y in [25, 26, 27] and absi(x - 1) < 1: c = Palet.BLAUW[3]
			_zet(img, 18 + x, y, c)
	for y in range(11, 17):
		for x in range(-6, 7):
			if absi(x) <= 1 + (y - 11): _zet(img, 18 + x, y, Palet.DAKPAN[2 if x > -1 else 3])
	_omlijn(img)
	var m := Vector2(18, 17)
	for i in 4:
		var a := PI / 4.0 + i * PI / 2.0 + k * PI / 8.0
		var r := Vector2(cos(a), sin(a))
		var opzij := Vector2(-r.y, r.x)
		for s in range(2, 17):
			for q in 5:
				var pt := (m + r * s + opzij * q).round()
				if s < 5 and q > 0: continue
				_zet(img, int(pt.x), int(pt.y), Palet.HOUT[4] if q == 0 else (WIT[1] if (s + q) % 4 else Palet.HOUT[2]))
	_zet(img, 18, 17, Palet.GEEL[3])
	return Art.Plaat.new(img, -18, -43)

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(16, 44, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.6 + sin(t * PI) * 3.4
		var m := Vector2(8 + sin(i * 2.2) * 1.2, 42 - t * 38.0)
		for y in 44:
			for x in 16:
				var d := Vector2(x - m.x, y - m.y).length()
				if d < r: _zet(img, x, y, WIT[0] if x - m.x + (m.y - y) > -1.0 else WIT[2])
	return Art.Plaat.new(img, -8, -43)


## Het gordijn waait uit het zolderraam: het zit rechts vast en golft naar links. 4 beeldjes, voetpunt = midden van het raam.
static func gordijn(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(44, 34, false, Image.FORMAT_RGBA8)
	for i in 30:
		var t := i / 29.0
		var golf := sin(t * 7.0 - k * PI / 2.0) * 3.2 * t
		var hoog := 13.0 - t * 3.0
		for j in int(hoog):
			var c: Color = Palet.ROZE[1] if posmod(j + int(golf * 0.3), 5) else WIT[0]
			if cos(t * 7.0 - k * PI / 2.0) > 0.35: c = Palet.ROZE[2] if c == Palet.ROZE[1] else WIT[2]
			if j == int(hoog) - 1: c = Palet.ROZE[3]
			_zet(img, 38 - i, 5 + j + roundi(golf + t * 8.0), c)
	_omlijn(img)
	return Art.Plaat.new(img, -44, -10)

## Een halve sliert vlaggetjes: aan de rechterkant zit hij vast, de rest wappert los in de wind. 4 beeldjes, voetpunt = waar hij vastzit.
static func sliert(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lang: int = p.get("lang", 62)
	var img := Image.create_empty(lang + 16, 60, false, Image.FORMAT_RGBA8)
	var kl := [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2]]
	var pt := func(t: float) -> Vector2i: return Vector2i(roundi(lang + 8 - lang * t), roundi(8 + 30.0 * sqrt(t) - t * t * 16.0 + sin(t * 8.0 - k * PI / 2.0) * 3.0 * t))
	var n := lang / 12
	for i in n:
		var t := (i + 0.6) / n
		var q: Vector2i = pt.call(t)
		var zw := roundi(sin(t * 8.0 - k * PI / 2.0 + 1.0) * 1.4 + t * 2.0)
		for y in 9:
			for x in range(-4 + y / 2, 5 - y / 2): _zet(img, q.x + x - y * zw / 6, q.y + 1 + y, kl[i % 4] if y else (kl[i % 4] as Color).lightened(0.25))
	_omlijn(img)
	for s in lang * 2 + 1:
		var q: Vector2i = pt.call(s / (lang * 2.0))
		_zet(img, q.x, q.y, Palet.HOUT[4])
	return Art.Plaat.new(img, -lang - 8, -8)

## Blad dat over het plein waait: vijf blaadjes in een boog. 6 beeldjes. De kleur komt uit de rijen van de herfst, dus ze kleurt later mee.
static func waaiblad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var jaar := load("res://kern/jaargetijde.gd")
	var img := Image.create_empty(150, 40, false, Image.FORMAT_RGBA8)
	for i in 6:
		var t := fposmod(i * 0.17 + k / 6.0, 1.0)
		var q := Vector2i(roundi(144 - t * 138.0), roundi(26 + sin(t * 9.0 + i) * 7.0 - t * 8.0))
		var rij: Array = [jaar.GOUD, jaar.ORANJE, jaar.ROOD, jaar.GOUD, jaar.ORANJE, jaar.ORANJE][i]
		var vorm_: Array = [["..2.", ".223", "2234", "..5."], [".22", "223", ".34", "5.."], ["22..", "2233", ".344", "...5"]][(i + k) % 3]
		for y in vorm_.size(): for x in (vorm_[y] as String).length(): if vorm_[y][x] != ".": _zet(img, q.x + x, q.y + y, rij[int(vorm_[y][x])])
	return Art.Plaat.new(img, -75, -20)
