# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twee banen van de race: per baan een plaat van 540 breed met de lagen onder elkaar. Elke laag loopt rond: kolom 540 is kolom 0.
##   rij 0    verte, 100 hoog       rij 100  midden, 90 hoog       rij 190  de grond, 200 hoog: de baan zelf ligt op rij BAAN van de grond
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Dingen := preload("res://race/dingen.gd")
const B := 540
const VERTE := 100
const MIDDEN := 90
const GROND := 200
const BAAN := 46

static func maak(naam: String) -> Image:
	var uit := Image.create_empty(B, VERTE + MIDDEN + GROND, false, Image.FORMAT_RGBA8)
	var lagen: Array = [_tuin_verte(), _tuin_midden(), _tuin_grond()] if naam == "tuin" else [_zee_verte(), _zee_midden(), _zand()]
	var y := 0
	for l: Image in lagen:
		uit.blit_rect(l, Rect2i(0, 0, B, l.get_height()), Vector2i(0, y))
		y += l.get_height()
	return uit

static func _leeg(hoog: int) -> Image: return Image.create_empty(B, hoog, false, Image.FORMAT_RGBA8)

## Vloeiende ruis die na 540 pixels rondloopt; `mx` moet op 540 passen.
static func rond(x: float, y: float, mx: int, my: float, zaad: int) -> float:
	var n := B / mx
	var f := Vector2(x / mx, y / my)
	var i := f.floor()
	f -= i
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	var p := func(a: int, b: int) -> float: return Ruis.punt(posmod(int(i.x) + a, n), int(i.y) + b, zaad)
	return lerpf(lerpf(p.call(0, 0), p.call(1, 0), f.x), lerpf(p.call(0, 1), p.call(1, 1), f.x), f.y)

## Plakt een plaatje, ook over de naad heen.
static func _plak(op: Image, wat: Image, x: int, y: int) -> void:
	for dx: int in [-B, 0, B]:
		if x + dx < B and x + dx + wat.get_width() > 0: op.blend_rect(wat, Rect2i(Vector2i.ZERO, wat.get_size()), Vector2i(x + dx, y))

static func _nevel(img: Image, k: Color, t: float) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0: img.set_pixel(x, y, Color(c.lerp(k, t), c.a))
	return img

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if y >= 0 and y < img.get_height(): img.set_pixel(posmod(x, B), y, k)

# ------------------------------------------------------------------ de tuin

## Een krop sla, zo groot als een heuvel: buitenbladeren die openvallen, daarbinnen steeds lichtere, met krullende randen en een witte nerf.
static func _krop(breed: int, hoog: int, zaad: int) -> Image:
	var t := Penseel.new(breed + 8, hoog + 8)
	var m := Vector2(breed * 0.5 + 4, hoog + 5)
	# [opzij, omhoog, halve breedte, halve hoogte, schuin, toon], in delen van de krop
	for q: Array in [[-0.31, 0.34, 0.19, 0.34, -28, 4], [0.31, 0.34, 0.19, 0.34, 28, 3], [-0.16, 0.56, 0.21, 0.40, -12, 3], [0.17, 0.55, 0.21, 0.40, 13, 2],
			[0.0, 0.50, 0.23, 0.44, 0, 2], [-0.24, 0.24, 0.23, 0.27, -34, 2], [0.25, 0.24, 0.23, 0.27, 34, 1], [-0.07, 0.34, 0.20, 0.34, -8, 1], [0.10, 0.28, 0.19, 0.29, 12, 0]]:
		var c := m + Vector2(q[0] * breed, -q[1] * hoog)
		var draai := deg_to_rad(q[4])
		var rand: Array = []
		for j in 48:
			var h := j / 48.0 * TAU
			var g := 1.0 + (0.045 * sin(h * 11.0 + zaad) + 0.035 * sin(h * 17.0 + q[0] * 9.0)) * (1.0 if sin(h) < 0.4 else 0.3)
			var p := c + (Vector2(cos(h) * q[2] * breed, sin(h) * q[3] * hoog) * g).rotated(draai)
			rand.append([p.x, minf(p.y, m.y)])
		t.vh(rand, Palet.LOOF, {"toon": q[5]})
		var top := c + Vector2(0, -q[3] * hoog * 0.66).rotated(draai)
		var voet := c + Vector2(0, q[3] * hoog * 0.8).rotated(draai)
		var nerf: Array = [Palet.LOOF[maxi(0, q[5] - 1)].lerp(Color.WHITE, 0.34)]
		t.st([[voet.x, minf(voet.y, m.y - 1)], [top.x, top.y]], maxf(1.4, breed * 0.022), nerf, {"lijn": false, "toon": 0, "op": true})
		for j: int in [-1, 1]:
			for i in 2:
				var van := voet.lerp(top, 0.35 + i * 0.3)
				var naar := van + Vector2(j * q[2] * breed * 0.6, -q[3] * hoog * 0.30).rotated(draai)
				t.st([[van.x, van.y], [naar.x, naar.y]], 1.0, nerf, {"lijn": false, "toon": 0, "op": true})
	return t.klaar()

## Een grasspriet als een boom: van voet (x, y) omhoog, buigend.
static func _spriet(img: Image, x: float, y: int, hoog: float, buig: float, dik: float, rij: Array, toon: int) -> void:
	for j in int(hoog):
		var u := j / hoog
		var b := dik * (1.0 - pow(u, 2.2)) + 0.6
		var cx := x + buig * u * u
		for i in range(floori(-b), ceili(b) + 1):
			if absf(i) > b: continue
			var k: Color = rij[clampi(toon + (1 if i < -b * 0.2 else 0 if i < b * 0.5 else -1), 0, rij.size() - 1)]
			_stip(img, roundi(cx) + i, y - j, k)

static func _bloem(img: Image, x: int, y: int, hoog: int, zaad: int) -> void:
	_spriet(img, x, y, hoog, 5.0 if zaad % 2 else -6.0, 1.4, Palet.LOOF, 4)
	var t := Penseel.new(40, 34)
	for i in 11:
		var a := i / 11.0 * TAU
		t.ov(20 + cos(a) * 10, 17 + sin(a) * 7.4, 5.0, 3.0, Palet.WITHOUT if zaad % 3 else Palet.ROZE, {"toon": 1, "hoek": rad_to_deg(a)})
	t.ov(20, 17, 5.4, 4.4, Palet.GEEL, {"bol": true})
	_plak(img, t.klaar(), x + (5 if zaad % 2 else -6) - 20, y - hoog - 17)

static func _tuin_verte() -> Image:
	var img := _leeg(VERTE)
	var nk := Color("#DDEFE6")
	for x in B:                                     # heel ver: een heg
		var top := 24.0 - 12.0 * rond(x, 0, 60, 9, 2) - 5.0 * rond(x, 4, 20, 9, 3)
		for y in range(int(top), VERTE): img.set_pixel(x, y, Palet.NAALD[2 if y < top + 3 else 3].lerp(nk, 0.66))
	for q: Array in [[36, 82], [148, 94], [330, 86], [452, 98]]:          # bonenstaken
		for s: int in [-1, 1]:
			for j in q[1]: for d in 2: _stip(img, q[0] + s * int((q[1] - j) * 0.30) + d - s * 2, VERTE - 1 - j, Palet.HOUT[3].lerp(nk, 0.52))
		for i in 24:
			var j := int(Ruis.punt(i, q[0], 5) * (q[1] - 8))
			var kx: int = q[0] + (1 if i % 2 else -1) * int((q[1] - j) * 0.30)
			for d: Array in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [3, 1], [1, 2], [2, 2]]: _stip(img, kx + d[0] - 1, VERTE - 1 - j + d[1], Palet.LOOF[2 + i % 2].lerp(nk, 0.52))
	for x in B: for y in range(60, VERTE): img.set_pixel(x, y, Palet.LOOF[3 if rond(x, y * 2.0, 20, 8.0, 6) > 0.5 else 4].lerp(nk, 0.52))
	for i in 9:
		var h := 40 + Ruis.heel(i, 5, 4) % 12
		_plak(img, _nevel(_krop(66 + Ruis.heel(i, 2, 4) % 22, h, i), nk, 0.44), i * 60 - 12 + Ruis.heel(i, 1, 4) % 16, 66 - h)
	return img

static func _tuin_midden() -> Image:
	var img := _leeg(MIDDEN)
	var nk := Color("#DDEFE6")
	for i in 46:
		var h := Ruis.heel(i, 7, 9)
		_spriet(img, i * 540.0 / 46.0 + h % 9, MIDDEN, 26 + h % 38, float(h / 7 % 30 - 15), 2.2, [Palet.LOOF[1].lerp(nk, 0.2), Palet.LOOF[2].lerp(nk, 0.2), Palet.LOOF[3].lerp(nk, 0.2), Palet.LOOF[4].lerp(nk, 0.2)], 1 + i % 2)
	for q: Array in [[20, 96, 60, 1], [196, 108, 66, 4], [382, 100, 58, 7]]: _plak(img, _krop(q[1], q[2], q[3]), q[0], MIDDEN - q[2] - 4)
	for q: Array in [[150, 66, 1], [330, 74, 3], [512, 62, 2]]: _bloem(img, q[0], MIDDEN, q[1], q[2])
	var p := Penseel.new(50, 60)                    # een paddenstoel als een huis
	p.bk(19, 26, 31, 59, Palet.WITHOUT, {"rond": 4, "toon": 1})
	p.vh([[3, 30], [6, 17], [15, 8], [25, 5], [35, 8], [44, 17], [47, 30], [36, 34], [14, 34]], Palet.ROOD, {"toon": 2, "bol": true})
	for q: Array in [[14, 20, 4], [27, 13, 4.6], [38, 23, 3.4], [23, 27, 2.6]]: p.ov(q[0], q[1], q[2], q[2] * 0.8, Palet.WITHOUT, {"toon": 0, "lijn": false, "op": true})
	_plak(img, p.klaar(), 304, MIDDEN - 52)
	for i in 30:
		var h := Ruis.heel(i, 3, 12)
		_spriet(img, i * 18.0 + h % 12, MIDDEN, 9 + h % 14, float(h / 5 % 16 - 8), 2.0, Palet.LOOF, 2 + i % 3)
	return img

const AARDE := [Color("#EBCDA2"), Color("#DEBB8E"), Color("#CDA67B"), Color("#B68D68")]

static func _tuin_grond() -> Image:
	var img := _leeg(GROND)
	var diep: Array = [Color("#A87C5E"), Color("#97694F"), Color("#875B47"), Color("#744C3F")]
	for x in B:
		var voor := 76.0 + 3.0 * rond(x, 1, 36, 9, 21)                   # hier houdt het pad op en begint wat eronder zit
		for y in range(8, GROND):
			var n := rond(x, y * 1.4, 36, 15.0, 31) * 0.66 + rond(x, y * 2.0, 12, 8.0, 32) * 0.34
			var k: Color
			if y < voor:
				k = AARDE[0 if n > 0.64 else 1 if n > 0.36 else 2]
				if Ruis.heel(x / 2, y, 41) % 97 == 0: k = AARDE[3]
				if absf(y - BAAN) < 9.0 and (n > 0.44): k = AARDE[0]             # het glimmende slakkenspoor van alle vorige races
			else:
				var t := (y - voor) / 34.0 + (n - 0.5) * 0.9
				k = diep[clampi(int(t), 0, 3)]
				if y < voor + 2.0: k = diep[3]
				elif Ruis.heel(x / 2, y / 2, 43) % 61 == 0: k = diep[0]
			img.set_pixel(x, y, k)
	for i in 34:                                    # steentjes op het pad
		var h := Ruis.heel(i, 1, 51)
		var x := i * 16 + h % 11
		var y := 14 + h / 13 % 56
		if absi(y - BAAN) < 7: continue
		for d: Array in [[0, 0, 0], [1, 0, 0], [2, 0, 1], [0, 1, 1], [1, 1, 2], [2, 1, 2], [3, 1, 3]]: _stip(img, x + d[0], y + d[1], Palet.ROTS[d[2]])
	for i in 60:
		var h := Ruis.heel(i, 2, 61)
		_spriet(img, i * 9.0 + h % 7, 14, 7 + h % 9, float(h / 5 % 12 - 6), 1.6, Palet.LOOF, 2 + i % 3)
	for i in 90:                                    # de graskant vooraan
		var h := Ruis.heel(i, 4, 62)
		_spriet(img, i * 6.0 + h % 5, 82, 7 + h % 10, float(h / 5 % 12 - 6), 1.5, Palet.GRAS, 2 + i % 4)
	for x in B: for y in range(80, 84): if rond(x, y, 12, 5, 8) > 0.24: _stip(img, x, y, Palet.GRAS[5])
	# wat er onder de grond zit
	for q: Array in [[58, 84, 40], [92, 84, 30], [334, 84, 46], [366, 84, 34]]:
		var t := Penseel.new(26, 60)
		t.vh([[5, 4], [21, 4], [23, 9], [15, 4 + q[2]], [12, 8 + q[2]], [3, 9]], [Color("#F7B577"), Color("#F0A05C"), Color("#E28A4C"), Color("#C97440")], {"toon": 1})
		for j in 4: t.st([[8 + j, 12 + j * 7], [14 + j % 2, 12 + j * 7]], 1.2, [Color("#D57F46")], {"lijn": false, "toon": 0, "op": true})
		_plak(img, t.klaar(), q[0], q[1])
		for i in 7: _spriet(img, q[0] + 9.0 + i, 87, 16 + i % 3 * 4, (i - 3) * 3.4, 0.9, Palet.LOOF, 2 + i % 3)          # en zijn loof boven de grond
	for q: Array in [[180, 104, 0], [470, 120, 1]]:
		var w := Penseel.new(60, 34)
		w.slinger([[5, 24], [16, 12], [28, 22], [40, 12], [52, 15]] if q[2] == 0 else [[6, 12], [18, 22], [30, 12], [42, 22], [53, 12]], 7.0, Palet.ROZE, {"toon": 2})
		for a: Array in [[50, 12], [54, 12]]: w.zet(a[0], a[1] + (2 if q[2] == 0 else -1), ["k", "k"])
		_plak(img, w.klaar(), q[0], q[1])
	for q: Array in [[250, 112, 9, 6], [138, 128, 12, 8], [420, 100, 8, 6], [300, 148, 14, 9], [40, 152, 11, 7], [520, 164, 12, 8], [210, 168, 9, 6], [398, 160, 8, 5]]:
		var s := Penseel.new(34, 24)
		s.ov(17, 12, q[2], q[3], Palet.ROTS, {"toon": 3, "bol": true})
		_plak(img, s.klaar(), q[0], q[1])
	var kn := Penseel.new(24, 24)                    # een knoop die iemand kwijt is
	kn.ov(12, 12, 8, 8, Palet.BLAUW, {"toon": 2})
	kn.ov(12, 12, 5.6, 5.6, Palet.BLAUW, {"toon": 1, "lijn": false})
	for q: Array in [[9, 9], [13, 9], [9, 13], [13, 13]]: kn.zet(q[0], q[1], ["BB", "BB"])
	_plak(img, kn.klaar(), 276, 100)
	return img

# ------------------------------------------------------------------ het strand

static func _zee_verte() -> Image:
	var img := _leeg(VERTE)
	const EINDER := 44
	for x in B:
		for y in range(EINDER, VERTE):
			var u := float(y - EINDER) / (VERTE - EINDER)
			var n := rond(x, y * 3.0, 45, 10.0, 71)
			var k: Color = Palet.ZEE[clampi(int(1.0 + u * 2.6 + (n - 0.5) * 1.2), 1, 3)]
			if y == EINDER: k = Palet.ZEE[0]
			elif rond(x, y * 4.0, 15 if u < 0.5 else 30, 4.0, 72) > 0.80: k = Palet.ZEE[0 if u < 0.4 else 1]
			img.set_pixel(x, y, k)
	for q: Array in [[70, 15, 0], [262, 20, 1], [410, 12, 2], [500, 17, 0]]:           # bootjes
		var g: int = q[1]
		var t := Penseel.new(g * 2 + 8, g * 2 + 8)
		var m := g + 4.0
		t.vh([[m + 1, 3], [m + 1, g * 1.3 + 2], [m + g * 0.8, g * 1.3 + 2]], [Palet.WITHOUT, Palet.GEEL, Palet.ROZE][q[2]], {"toon": 1})
		t.vh([[m - 1, 6], [m - 1, g * 1.3 + 2], [m - g * 0.6, g * 1.3 + 2]], [Palet.WITHOUT, Palet.GEEL, Palet.ROZE][q[2]], {"toon": 2})
		t.vh([[m - g * 0.8, g * 1.4 + 3], [m + g * 0.9, g * 1.4 + 3], [m + g * 0.6, g * 1.75 + 3], [m - g * 0.5, g * 1.75 + 3]], [Palet.ROOD, Palet.BLAUW, Palet.HOUT][q[2]], {"toon": 2})
		_plak(img, _nevel(t.klaar(), Color("#D6F2EC"), 0.18), q[0], EINDER + 6 - int(g * 1.75))
	var v := Penseel.new(70, 64)                      # de vuurtoren op zijn eilandje
	v.ov(35, 56, 32, 9, Palet.ZAND, {"toon": 2})
	v.ov(24, 51, 12, 6, Palet.LOOF, {"toon": 3})
	v.vh([[35, 24], [45, 24], [48, 52], [32, 52]], Palet.WITHOUT, {"toon": 1})
	for i in 2: v.bk(31, 29 + i * 11, 49, 34 + i * 11, Palet.ROOD, {"op": true, "toon": 2})
	v.bk(35, 18, 45, 25, Palet.GEEL, {"toon": 1})
	v.vh([[32, 19], [40, 11], [48, 19]], Palet.ROOD, {"toon": 3})
	_plak(img, _nevel(v.klaar(), Color("#D6F2EC"), 0.26), 160, EINDER - 54)
	return img

static func _zee_midden() -> Image:
	var img := _leeg(MIDDEN)
	for x in B:
		var golf := 34.0 + 4.0 * sin(x * TAU / 180.0) + 5.0 * rond(x, 0, 45, 9, 81)         # een golf die komt aanrollen
		var rand := 66.0 + 6.0 * sin(x * TAU / 270.0 + 1.0) + 5.0 * rond(x, 3, 30, 9, 82)    # tot hier komt het water
		for y in range(12, MIDDEN):
			var n := rond(x, y * 2.0, 30, 11.0, 83)
			var k: Color
			if y < 16.0 + 3.0 * n: continue
			if y < golf - 6.0: k = Palet.ZEE[3 if n > 0.4 else 2]
			elif y < golf: k = Palet.ZEE[1 if n > 0.3 else 2]
			elif y < golf + 4.0 + 3.0 * n: k = Color("#FFFFFF") if n > 0.22 else Palet.ZEE[0]
			elif y < rand - 5.0: k = Palet.ZEE[1 if n > 0.55 else 2] if y < golf + 16.0 else Palet.ZEE[0 if n > 0.6 else 1]
			elif y < rand: k = Color("#FFFFFF") if rond(x, y * 3.0, 10, 6.0, 84) > 0.26 else Palet.ZEE[0]
			else: k = [Color("#D9BC92"), Color("#CFAF85")][0 if n > 0.42 else 1]
			img.set_pixel(x, y, k)
	return img

const NAT := [Color("#D9BC92"), Color("#CFAF85")]

static func _zand() -> Image:
	var img := _leeg(GROND)
	var Z: Array = Dingen.ZAND
	for x in B:
		var nat := 14.0 + 6.0 * rond(x, 2, 45, 9, 91)
		for y in GROND:
			var n := rond(x, y * 1.8, 54, 20.0, 92) * 0.65 + rond(x + y, y * 2.4, 18, 8.0, 93) * 0.35
			var k: Color = NAT[0 if n > 0.42 else 1] if y < nat else Z[0 if n > 0.60 else 1]
			if y >= nat and y < nat + 2.0: k = Z[2]
			elif y > 84.0 and int(y + 5.0 * rond(x, 7, 54, 9, 94) + 4.0 * sin(x * TAU / 135.0)) % 13 == 0 and n < 0.56: k = Z[2]            # ribbels
			elif y > nat + 3.0 and Ruis.heel(x, y, 95) % 160 == 0: k = Z[2]
			img.set_pixel(x, y, k)
	for i in 26:                                                                             # schelpen, zeesterren en wier
		var h := Ruis.heel(i, 5, 96)
		var y: int = [24, 88, 100, 112, 126, 142, 160, 178][h % 8]
		var x := i * 21 + h / 9 % 14
		var t := Penseel.new(24, 22)
		match h / 17 % 4:
			0: 
				for a in 5: t.st([[12, 11], [12 + cos(a * 1.257 - 1.57) * 8, 11 + sin(a * 1.257 - 1.57) * 6.4]], 4.2, Palet.HERFST, {"toon": 2, "lijn": false})
			1:
				t.vh([[4, 12], [7, 5], [12, 3], [17, 5], [20, 12], [12, 17]], Palet.BLOESEM, {"toon": 2})
				for a: int in [-4, 0, 4]: t.st([[12, 15], [12 + a, 5]], 1.0, [Palet.BLOESEM[4]], {"lijn": false, "toon": 0, "op": true})
			2: t.slinger([[4, 15], [9, 9], [13, 14], [19, 7]], 2.6, Palet.MOS, {"toon": 4})
			3: t.ov(12, 11, 5.5, 3.6, Palet.STEEN, {"toon": 2, "bol": true})
		_plak(img, t.klaar(), x, y - (6 if y > 30 else 8))
	return img
