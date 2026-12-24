# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles van de woordstenen, naam -> Art.Plaat. Maten in kunstpixels. De la, de vakjes en de stenen hebben hun hoek linksboven als punt; wat in de
## wereld verschijnt (soep put kaas kar gat hoed) staat op zijn voetpunt.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")

const OOG := Color("#4A3F47")
const ROND := [Color("#FFF7E2"), Color("#FBEBCB"), Color("#F3DCB4"), Color("#DDBE93"), Color("#B99770")]
const HOEK := [Color("#EEF4FB"), Color("#DAE6F2"), Color("#C5D6E8"), Color("#9DB3CC"), Color("#758CAB")]
const KLEI := [Color("#FFFDF6"), Color("#F6EFE6"), Color("#E8DED8"), Color("#C9BCC0"), Color("#A092A0")]
const POOT := [Color("#FFD0D2"), Color("#F9B9BF"), Color("#F2A5AF"), Color("#D98494"), Color("#B9667C")]
const VEL := [Color("#A9A1BE"), Color("#8E86A6"), Color("#77708E"), Color("#655E7E"), Color("#565070")]
const NAGEL := [Color("#FFFFFF"), Color("#FFE3DE"), Color("#F3CFCB")]

static func platen() -> Dictionary:
	var uit := {}
	_la(uit)
	_stenen(uit)
	_dingen(uit)
	_aan(uit)
	_poten(uit)
	uit["brief_klein"] = _brief()
	return uit

static func _hoekpunt(t: Penseel, omlijn := false) -> Art.Plaat: return Art.Plaat.new(t.klaar(omlijn), 0, 0)

static func _voet(img: Image, x: int, y: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - x, r.position.y - y)

# ------------------------------------------------------------------ de la en de vakjes

## De brillenla van Oma Dons: een plank van hout waar de vakjes in zitten (PLANK hoog), en daaronder paars fluweel. Breder dan een telefoon: het midden telt.
const LA_B := 420
const LA_H := 240
const PLANK := 56

static func _la(uit: Dictionary) -> void:
	var img := Image.create_empty(LA_B, LA_H, false, Image.FORMAT_RGBA8)
	var h: Array = Palet.HOUT
	for y in LA_H:
		for x in LA_B:
			var k: Color
			if y < PLANK:                                                # de voorkant van de la: licht hout met lange nerven
				var nerf := Ruis.wolk(x * 0.06, y * 0.55, 3)
				k = h[1] if nerf < 0.42 else h[2]
				if nerf > 0.66: k = h[2].lerp(h[3], 0.45)
				if y == 0: k = Color("#6B5876")
				elif y <= 2: k = h[0]
				elif y >= PLANK - 3: k = h[4] if y < PLANK - 1 else h[5]
				elif y == PLANK - 4: k = h[3]
			else:                                                        # fluweel, met een schaduw van de plank erop en een ruitje erin gestikt
				var d := y - PLANK
				k = Palet.LILA[2].lerp(Palet.LILA[1], 0.35)
				var a := posmod(x - LA_B / 2 + d, 30)
				var b := posmod(x - LA_B / 2 - d, 30)
				if a == 0 or b == 0: k = Palet.LILA[2].lerp(Palet.LILA[3], 0.30)
				elif a == 1 or b == 29: k = Palet.LILA[1].lerp(Palet.LILA[2], 0.25)
				if a in [0, 1] and b in [0, 1]: k = Palet.LILA[3]
				if d < 3: k = Palet.LILA[4]
				elif d < 7: k = k.lerp(Palet.LILA[4], 0.42)
				elif d < 9 and (x + d) % 2 == 0: k = k.lerp(Palet.LILA[4], 0.3)
			img.set_pixel(x, y, k)
	uit["la"] = Art.Plaat.new(img, 0, 0)
	for k in 2:
		uit["vak_wie#%d" % k] = _vak(68, 44, _kei(68, 44, 0.5), k == 1)
		uit["vak_doet#%d" % k] = _vak(78, 44, _brok(78, 44, 0.5, 0), k == 1)
		uit["vak_letter#%d" % k] = _vak(44, 48, _tegel(44, 48, 0.5), k == 1)
	var t := Penseel.new(20, 20)                                         # het koperen knopje
	t.ov(10, 11, 8.4, 8.2, [Color("#E9A86E"), Color("#CF8655"), Color("#A96649"), Color("#814C44")], {"toon": 2})
	t.ov(10, 9.4, 6.4, 6.0, [Color("#FFE3BE"), Color("#F8C893"), Color("#E9A86E"), Color("#CF8655"), Color("#A96649")], {"bol": true})
	uit["knopje"] = _hoekpunt(t, true)

## Een holte in het hout, in de vorm van de steen die erin past. `aan`: de rand gloeit.
static func _vak(b: int, h: int, vorm: Array, aan: bool) -> Art.Plaat:
	var t := Penseel.new(b, h)
	var om := func(krimp: float, dy: float) -> Array:
		var m := Vector2(b, h) * 0.5
		return vorm.map(func(q: Array) -> Array: return [m.x + (q[0] - m.x) * (1.0 - krimp / b * 2.0), m.y + (q[1] - m.y) * (1.0 - krimp / h * 2.0) + dy])
	t.vh(om.call(0.0, 0.0), [Palet.GEEL[1], Palet.GEEL[1], Palet.GEEL[2]] if aan else [Palet.HOUT[0], Palet.HOUT[0], Palet.HOUT[0]], {"glad": true})
	t.vh(om.call(1.0, -1.0), [Palet.VUUR, Palet.VUUR, Palet.VUUR] if aan else [Palet.HOUT[4], Palet.HOUT[4], Palet.HOUT[4]], {"glad": true, "lijn": false})
	t.vh(om.call(2.4, 0.0), [Palet.HOUT[6], Palet.HOUT[6], Palet.HOUT[6]], {"glad": true, "lijn": false})
	t.vh(om.call(3.4, 2.0), [Palet.HOUT[5], Palet.HOUT[5], Palet.HOUT[5]], {"glad": true, "lijn": false})
	return _hoekpunt(t)

# ------------------------------------------------------------------ de stenen

## Een kei uit de beek: een ovaal met volle wangen.
static func _kei(b: float, h: float, rand: float) -> Array:
	var uit := []
	for i in 40:
		var a := TAU * i / 40.0
		var c := Vector2(cos(a), sin(a))
		uit.append([b * 0.5 + signf(c.x) * pow(absf(c.x), 0.72) * (b * 0.5 - rand), h * 0.5 + signf(c.y) * pow(absf(c.y), 0.78) * (h * 0.5 - rand)])
	return uit

## Een afgebroken stuk leisteen: rechte kanten, scheve hoeken; elke soort net anders.
static func _brok(b: float, h: float, r: float, soort: int) -> Array:
	var s: Array = [[8, 6, 7, 9], [10, 5, 9, 6], [6, 9, 5, 10]][soort]
	return [[r + s[0], r], [b - r - s[1], r], [b - r, r + s[1] * 0.8], [b - r, h - r - s[2] * 0.8], [b - r - s[2], h - r], [r + s[3], h - r], [r, h - r - s[3] * 0.8], [r, r + s[0] * 0.8]]

static func _tegel(b: float, h: float, r: float) -> Array:
	return [[r + 4, r], [b - r - 5, r], [b - r, r + 5], [b - r, h - r - 4], [b - r - 4, h - r], [r + 5, h - r], [r, h - r - 5], [r, r + 4]]

static func _steen(b: int, h: int, vorm: Callable, rij: Array, zaad: int) -> Art.Plaat:
	var t := Penseel.new(b, h)
	var dik := 5
	t.schuif = Vector2(0, dik)
	t.vh(vorm.call(b, h - dik), [rij[3], rij[3], rij[3], rij[4]], {"toon": 2})                          # de zijkant
	t.schuif = Vector2.ZERO
	t.vh(vorm.call(b, h - dik), rij, {"toon": 1, "lijn": false})
	t.verf(Rect2i(0, 0, b, h), func(x: int, y: int, k: Color) -> Color:                                 # korrel, en een paar aders langs de rand
		if y > h - dik - 1 or not (k == rij[1] or k == rij[0]): return k
		var r := Ruis.punt(x, y, zaad)
		var w := Ruis.wolk(x * 0.12 + zaad * 7, y * 0.2, zaad)
		if w > 0.68: return rij[1].lerp(rij[2], 0.55)
		if absf(Ruis.wolk(x * 0.05 + zaad * 3, y * 0.11, zaad + 9) - 0.5) < 0.012: return rij[2].lerp(rij[1], 0.3)
		return rij[2].lerp(rij[1], 0.5) if r > 0.955 else rij[0] if r < 0.03 else k)
	for q: Array in [[[8, 5], [14, 4]], [[17, 4], [19, 4]]]: t.st(q, 1.2, [Color.WHITE, Color.WHITE, Color.WHITE], {"glad": true, "lijn": false, "op": true})
	return _hoekpunt(t, true)

static func _stenen(uit: Dictionary) -> void:
	for k in 3:
		uit["steen_rond#%d" % k] = _steen(60, 36, func(b: float, h: float) -> Array: return _kei(b, h, 1.2), ROND, 3 + k)
		uit["steen_hoek#%d" % k] = _steen(70, 36, func(b: float, h: float) -> Array: return _brok(b, h, 1.2, k), HOEK, 11 + k)
	for l: String in ["S", "t", "o", "e", "r"]:                                                              # de vijf van zijn naam: de rand van hun bord, en licht in het midden voor de inkt
		var q := Penseel.new(36, 40)
		load("res://tas/afl6.gd").bordstuk(q, l, 1.2, 1.2, 34.8, 35.4, true)
		uit["lettertegel_" + l] = _hoekpunt(q, true)
	uit["lettertegel"] = _steen(36, 40, func(b: float, h: float) -> Array: return _tegel(b, h, 1.2), KLEI, 21)

# ------------------------------------------------------------------ wat er gebeurt: losse plaatjes, zo groot als Komma

static func _dingen(uit: Dictionary) -> void:
	for k in 3: uit["soep#%d" % k] = _damp(Art.bak(_pan()), k)
	uit["put#0"] = Art.bak(_putje())
	for k in 3: uit["kaas#%d" % k] = Art.bak(_kaas(k))
	uit["kar#0"] = Art.bak(_kar())
	uit["gat#0"] = _gat()
	uit["gat_los"] = _gat_los()
	uit["gat_hap"] = _gat_hap()
	for k in 2: uit["hoed#%d" % k] = Art.bak(_hoed(k))

static func _pan() -> Array:
	var v: Array = []
	var r: Array = Palet.ROOD
	Vorm.cil(v, 0, 0, 0, 6.2, 1, r[3])
	for y in range(1, 8): Vorm.cil(v, 0, y, 0, 7.0, 1, r[2] if y not in [4] else Palet.WITHOUT[0])
	Vorm.cil(v, 0, 8, 0, 7.4, 1, Palet.STEEN[1])
	for q: Dictionary in v:
		if q["y"] == 8 and Vector2(q["x"], q["z"]).length() < 6.0:                    # warme soep, met iets erin
			var w := Ruis.heel(int(q["x"]) + 20, int(q["z"]) + 20, 5) % 9
			q["k"] = Palet.HERFST[1] if w > 2 else [Palet.HERFST[0], Palet.LOOF[2], Palet.HERFST[3]][w]
	for z in [-9, 8]:
		Vorm.bx(v, -2, 5, z, 5, 2, 2, Palet.HOUT[4])
	for x in [-9, 8]:
		Vorm.bx(v, x, 5, -2, 2, 2, 5, Palet.HOUT[4])
	return v

static func _damp(pl: Art.Plaat, k: int) -> Art.Plaat:
	var hoog := 20
	var img := Image.create_empty(pl.img.get_width(), pl.img.get_height() + hoog, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, hoog))
	var m := pl.img.get_width() / 2
	for s in 3:
		for j in 18:
			var f := j / 17.0
			var y := hoog + 7 - s % 2 * 3 - j
			var x := m + (s - 1) * 9 + roundi(sin(j * 0.55 + s * 2.1 + k * TAU / 3.0) * (0.8 + f * 1.8))
			var dik := 3 if f < 0.35 else 2 if f < 0.75 else 1
			for i in dik: if y >= 0 and (img.get_pixel(x + i, y).a < 0.5): img.set_pixel(x + i, y, Color(1, 1, 1, 0.78 * (1.0 - f * 0.75)))
	return Art.Plaat.new(img, pl.dx, pl.dy - hoog)

static func _putje() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 8.4, 1, Palet.STEEN[2])
	for y in range(1, 8):
		for x in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(x, z).length()
				if d > 7.2: continue
				if d < 4.8:
					if y == 5: v.append({"x": x, "y": y, "z": z, "k": Palet.WATER[4] if (x + z * 2 + 40) % 7 > 1 else Palet.WATER[1]})
					continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
				var laag := (y - 1) / 3
				var voeg := (y - 1) % 3 == 2 or fposmod(a + laag * 21.0, 42.0) < 7.0
				var k: Color = Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][Ruis.heel(int((a + laag * 21.0) / 42.0), laag, 5) % 3]
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[0] if y == 7 else k})
	for q: Array in [[-7, 0], [6, 0]]: Vorm.bx(v, q[0], 8, q[1], 1, 11, 1, Palet.HOUT[4])
	Vorm.bx(v, 0, 9, 0, 1, 10, 1, Palet.ZAND[3])
	Vorm.cil(v, 0, 8, 0, 2.0, 3, Palet.HOUT[2])
	for j in 7:
		var r := 9.2 - j * 1.3
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.4: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j % 2) * 15.0
				v.append({"x": x, "y": 19 + j, "z": z, "k": Palet.DAKPAN[3] if fposmod(a, 30.0) < 5.0 else Palet.DAKPAN[2]})
	Vorm.cil(v, 0, 26, 0, 1.0, 1, Palet.GEEL[3])
	return v

## De ronde kaas met gaten, rechtop. 0 gewoon, 1 de gaten doen hun ogen open, 2 ze zingen.
static func _kaas(k: int) -> Array:
	var v: Array = []
	const R := 9.0
	for x in range(-9, 10):
		for y in range(0, 19):
			var d := Vector2(x, y - 9.0).length()
			if d > R + 0.2: continue
			Vorm.bx(v, -2, y, x, 5, 1, 1, Palet.GEEL[3])
			if d < R - 1.4: Vorm.bx(v, 3, y, x, 1, 1, 1, Palet.GEEL[1])
	var gaten := [[-6, 9, 4, 4], [2, 11, 4, 4], [-1, 4, 4, 3]]
	for g: Array in gaten:
		for a in g[2]:
			for b in g[3]:
				if (a in [0, g[2] - 1]) and (b in [0, g[3] - 1]): continue
				Vorm.bx(v, 3, g[1] + b, g[0] + a, 1, 1, 1, Palet.GEEL[5] if k == 0 or b < 1 else Palet.GEEL[4])
		if k == 0: continue
		for a: int in [0, g[2] - 1]:
			Vorm.bx(v, 3, g[1] + g[3] - 2, g[0] + a, 1, 2, 1, Palet.WITHOUT[0])
			Vorm.bx(v, 3, g[1] + g[3] - 2, g[0] + a, 1, 1, 1, OOG)
		if k == 2: Vorm.bx(v, 3, g[1], g[0] + 1, 1, 1, 2, Color("#C2505C"))
	for q: Array in [[-3, 14], [-2, 14], [5, 6], [5, 7], [-5, 5], [2, 1], [3, 1]]: Vorm.bx(v, 3, q[1], q[0], 1, 1, 1, Palet.GEEL[3])
	return v

## Een klein mijnkarretje. Hij slaapt altijd.
static func _kar() -> Array:
	var v: Array = []
	var kar := [Color("#D5F0E4"), Color("#B0DFCC"), Color("#86C3B1"), Color("#64A394"), Color("#4B8379")]
	for x in [-4, 4]:
		for z in [-5, 4]:
			for a in range(-2, 3):
				for b in range(-2, 3):
					if Vector2(a, b).length() < 2.5: Vorm.bx(v, x + a, 2 + b, z, 1, 1, 2, Palet.STEEN[2] if a == 0 and b == 0 else Palet.STEEN[5])
	Vorm.bx(v, -7, 3, -3, 14, 1, 7, Palet.STEEN[4])
	for y in 8:
		var u := 0 if y < 3 else 1
		for x in range(-7 - u, 8 + u):
			for z in range(-5 - u, 6 + u):
				var rand := x in [-7 - u, 7 + u] or z in [-5 - u, 5 + u]
				if not rand and y > 0: continue
				v.append({"x": x, "y": 4 + y, "z": z, "k": kar[0] if y == 7 else Palet.GEEL[2] if y == 2 and rand else kar[3] if y == 0 else kar[2]})
	for z in [-3, 3]:                                                    # twee lampen met de deksels dicht
		for a in range(-2, 3):
			for b in range(-2, 3):
				var d := Vector2(a, b).length()
				if d < 2.5: Vorm.bx(v, 9, 8 + b, z + a, 1, 1, 1, Palet.GEEL[4] if d > 1.9 else OOG if b == -1 else kar[1])
	for z in range(-1, 2): Vorm.bx(v, 9, 5 + (1 if z != 0 else 0), z, 1, 1, 1, OOG)
	return v

## Een gat: plat, zwart en rond, met een randje losse aarde. Van opzij gezien, zoals het op de grond ligt.
static func _gat() -> Art.Plaat:
	var t := Penseel.new(54, 34)
	t.ov(27, 17.4, 24.4, 13.0, Palet.AARDE, {"toon": 3})
	for i in 15:
		var a := TAU * i / 15.0
		t.ov(27 + cos(a) * 22.0, 17.2 + sin(a) * 11.4, 3.0 + i % 3 * 0.7, 2.4, Palet.AARDE, {"toon": 1 + i % 2, "lijn": false})
	t.ov(27, 17.0, 18.6, 9.0, [Color("#5B4A5E"), Color("#4A3D52"), Color("#3A3046")], {"toon": 1, "glad": true})
	t.ov(27, 19.0, 16.4, 6.4, [Color("#2E2540"), Color("#2E2540"), Color("#2E2540")], {"glad": true, "lijn": false})
	return _voet(t.klaar(), 27, 17)

## Het gat van de tunnel zit in een berg aarde (erbij6/tunnel.gd). Hier zit het los: `gat_los` is alleen het gat, met zijn voet onderaan, en `gat_hap` is
## het stukje berg dat eroverheen gaat als het gat even weg is. Zelfde maten en zelfde ruis als daar; punt: het voetpunt van de berg.
const BERG := [Color("#C99B78"), Color("#B38366"), Color("#9A6D59"), Color("#80584D"), Color("#694844"), Color("#543B3E")]

static func _gat_los() -> Art.Plaat:
	var t := Penseel.new(40, 40)
	t.ov(20, 20, 11.6, 12.0, BERG, {"toon": 3})
	t.ov(20, 20, 8.6, 9.0, [Color("#40304F"), Color("#40304F"), Color("#40304F")], {"toon": 1, "glad": true})
	for i in 11:
		var h := TAU * i / 11.0
		t.ov(20 + cos(h) * 10.6, 20 + sin(h) * 10.6, 2.4, 1.9, BERG, {"toon": 1 + i % 2})
	return _voet(t.klaar(), 20, 32)

static func _gat_hap() -> Art.Plaat:
	var t := Penseel.new(76, 74)
	t.vh([[2, 66], [0, 40], [6, 22], [18, 10], [32, 5], [46, 9], [58, 22], [66, 42], [72, 66], [60, 70], [30, 71], [10, 70]], BERG, {"toon": 2})
	t.verf(Rect2i(0, 0, 76, 74), func(x: int, y: int, _c: Color):
		if Vector2(x + 0.5 - 33.0, y + 0.5 - 58.0).length() > 15.0 or y > 70: return null
		var n := Ruis.vlek(x, y * 1.4, 9.0, 6)
		var b := Ruis.vlek(x + 2.0, (y - 2.0) * 1.4, 9.0, 6)
		if Ruis.heel(x >> 1, y >> 1, 9) % 37 == 0: return Palet.ROTS[2]
		return BERG[clampi(int(2.1 + (n - b) * 5.0 + (y - 30) * 0.018 - (x - 30) * 0.014 + (0.3 if (x + y) % 2 else 0.0)), 0, 5)])
	return _voet(t.klaar(false), 36, 68)

## De paarse hoge hoed van de kraam. 1: hij klapt open, en binnenin is hij roze.
static func _hoed(k: int) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 8.2, 1, Palet.LILA[4])
	Vorm.cil(v, 0, 1, 0, 7.8, 1, Palet.LILA[3])
	Vorm.cil(v, 0, 2, 0, 5.2, 3, Palet.GEEL[2])
	Vorm.cil(v, 0, 5, 0, 5.1, 8, Palet.LILA[3], 5.7)
	if k == 0:
		Vorm.cil(v, 0, 13, 0, 5.8, 1, Palet.LILA[2])
		return v
	for q: Dictionary in v: if q["y"] == 12 and Vector2(q["x"], q["z"]).length() < 4.6: q["k"] = Palet.ROZE[4]
	Vorm.cil(v, -3, 16, -3, 5.8, 1, Palet.LILA[2])
	for q: Dictionary in v: if q["y"] == 16: q["y"] += int((q["x"] + q["z"]) / -3.0)
	return v

# ------------------------------------------------------------------ wat een ding krijgt als het iets doet

static func _aan(uit: Dictionary) -> void:
	for k in 3:                                                          # een vleugel, rechts; links is gespiegeld. Punt: waar hij vastzit
		var t := Penseel.new(40, 44)
		var h: float = [-34.0, 4.0, 40.0][k]
		var om := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
			var w := Vector2(q[0], q[1]).rotated(deg_to_rad(h))
			return [6.0 + w.x, 22.0 + w.y])
		var r := [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F0EAF6"), Color("#D6CCE6"), Color("#B9ABD2")]
		t.vh(om.call([[4, 2], [28, 3], [26, 8], [21, 9], [20, 12], [14, 11], [12, 13], [5, 8]]), r, {"toon": 3})
		t.vh(om.call([[0, -2], [8, -7], [20, -6], [30, -1], [29, 4], [22, 3], [16, 6], [9, 5], [2, 4]]), r, {"toon": 1})
		for q: Array in [[[12, 1], [22, 0]], [[8, 4], [14, 4]]]: t.st(om.call(q), 1.2, [r[3], r[3], r[3]], {"glad": true, "op": true, "lijn": false})
		uit["vleugel#%d" % k] = _voet(t.klaar(), 6, 22)
	for k in 2:                                                          # een pootje met een laarsje: 0 staat, 1 zwaait
		var t := Penseel.new(20, 18)
		var s := k * 3
		t.st([[8, 1], [8 + s, 9]], 3.0, Palet.HERFST, {"toon": 1})
		t.vh([[5 + s, 8], [11 + s, 8 - k], [16 + s, 12 - k * 2], [16 + s, 15 - k * 2], [5 + s, 15]], Palet.HERFST, {"toon": 3})
		t.st([[5 + s, 14.6], [15 + s, 14.6 - k * 2]], 1.6, [Palet.HOUT[5], Palet.HOUT[5], Palet.HOUT[5]], {"glad": true, "lijn": false})
		uit["pootje#%d" % k] = _voet(t.klaar(), 8, 16)
	for k in 3:                                                          # een vleermuis aan de balk: slaapt, kijkt, zingt mee
		var t := Penseel.new(26, 30)
		var r := [Color("#A79BC4"), Color("#8B7FAC"), Color("#6F6592"), Color("#584F78"), Color("#453D61")]
		var open := 3.0 if k == 2 else 0.0
		t.st([[13, 1], [13, 5]], 2.6, r, {"toon": 3})
		t.vh([[13, 4], [18, 6], [21 + open, 13], [18, 22], [13, 18]], r, {"toon": 3})
		t.vh([[13, 4], [8, 6], [5 - open, 13], [8, 22], [13, 18]], r, {"toon": 3})
		t.ov(13, 13, 5.0, 7.0, r, {"toon": 2, "bol": true})
		t.ov(13, 20.5, 5.4, 4.8, r, {"toon": 1, "bol": true})
		t.vh([[8.4, 22], [11, 24.4], [7.6, 27.6]], r, {"toon": 2})
		t.vh([[17.6, 22], [15, 24.4], [18.4, 27.6]], r, {"toon": 2})
		if k == 0: t.stip([[10, 20], [11, 21], [14, 21], [15, 20]], OOG)
		else:
			for q: Array in [[10, 20], [15, 20]]:
				t.stip([[q[0], q[1]], [q[0], q[1] + 1]], OOG)
			if k == 2: t.stip([[12, 17], [13, 17], [12, 16], [13, 16], [11, 17], [14, 17]], Color("#C2505C"))
		uit["vleermuis#%d" % k] = _voet(t.klaar(), 13, 1)
	for k in 3:                                                          # drie noten: laag, midden, hoog
		var t := Penseel.new(18, 20)
		var r: Array = [Palet.BLAUW, Palet.GEEL, Palet.ROZE][k]
		t.st([[10, 14], [10, 3]], 2.0, r, {"toon": 4})
		t.st([[10, 3.4], [14.6, 6.4]], 2.6, r, {"toon": 4})
		t.ov(7, 14.4, 4.2, 3.4, r, {"toon": 2, "hoek": -18, "bol": true})
		uit["noot#%d" % k] = _voet(t.klaar(), 9, 10)

# ------------------------------------------------------------------ poten en de brief

## De graafpoot van Stoer, van rechts. Punt: tussen zijn duim en zijn nagels, daar zit de steen. 0 open, 1 hij houdt vast, 2 een vinger voelt.
static func _poten(uit: Dictionary) -> void:
	for k in 3:                                                          # de arm loopt rechts het plaatje uit: het scherm trekt hem door tot de rand
		var t := Penseel.new(120, 64)
		t.vh([[60, 13], [84, 9], [130, 5], [130, 50], [86, 47], [60, 44]], VEL, {"toon": 2})
		for i in 9: t.st([[66 + i * 6, 15 + i % 3 * 9], [70 + i * 6, 14 + i % 3 * 9]], 1.2, [VEL[1], VEL[1], VEL[1]], {"glad": true, "op": true, "lijn": false})
		var vingers: Array = [
			[[40, 17, 26, 12], [36, 25, 20, 23], [37, 34, 22, 34]],
			[[40, 17, 29, 14], [36, 25, 25, 24], [37, 34, 27, 33]],
			[[40, 17, 32, 17], [36, 25, 15, 25], [38, 34, 32, 33]]][k]
		for q: Array in vingers:                                             # eerst de nagels, dan de vingers erover: kort en rond
			var r := Vector2(q[2] - q[0], q[3] - q[1]).normalized()
			t.ov(q[2] + r.x * 5.0, q[3] + r.y * 5.0, 3.6, 3.2, NAGEL, {"toon": 1})
			t.st([[q[0] + 8, q[1]], [q[2], q[3]]], 11.4, POOT, {"toon": 1})
		var d := Vector2(43, 49) if k != 1 else Vector2(35, 46)
		t.ov(d.x - 5.0, d.y + 0.6, 3.6, 3.2, NAGEL, {"toon": 1})
		t.st([[53, 40], [d.x, d.y]], 10.4, POOT, {"toon": 2})                  # de duim
		t.ov(52, 28, 18, 16.0, POOT, {"bol": true, "toon": 1, "lijn": false})
		uit["poot#%d" % k] = _voet(t.klaar(), 22, 30)
	var t := Penseel.new(26, 18)                                         # de poot van Komma: hij wijst schuin omhoog
	var r := [Color("#F4EFEA"), Color("#DAD3DC"), Color("#BDB4C2"), Color("#9C92A6")]
	t.st([[25, 16], [16, 11]], 6.0, r, {"toon": 2})
	t.ov(13, 9.6, 5.0, 4.6, POOT, {"toon": 1, "bol": true})
	t.st([[11, 7.4], [4, 3.4]], 3.4, POOT, {"toon": 1})
	uit["wijspoot"] = _voet(t.klaar(), 3, 2)

## Een open brief met een rode zegel en vijf krullen: S t o e r, zoals iemand ze schrijft.
static func _brief() -> Art.Plaat:
	var t := Penseel.new(112, 70)
	var p: Array = Palet.PLEISTER
	t.vh([[5, 8], [104, 4], [108, 60], [8, 66]], p, {"toon": 0})
	t.vh([[5, 8], [104, 4], [104.6, 12], [5.4, 16]], [p[2], p[2], p[2]], {"glad": true, "lijn": false})          # de vouw
	t.st([[6, 17], [105, 13]], 1.0, [p[3], p[3], p[3]], {"glad": true, "lijn": false})
	var ink := [Palet.BLAUW[5], Palet.BLAUW[5], Palet.BLAUW[5]]
	for l: Array in [
			[[31, 24], [25, 20], [18, 23], [18, 30], [25, 34], [30, 39], [27, 46], [19, 47], [14, 43]],
			[[33, 46], [41, 32], [44, 20], [40, 32], [39, 43], [43, 47], [49, 42]],
			[[58, 33], [52, 33], [50, 40], [54, 46], [60, 43], [60, 36], [57, 33], [62, 35], [66, 34]],
			[[66, 41], [73, 38], [74, 33], [70, 32], [66, 38], [68, 45], [73, 46], [79, 41]],
			[[80, 45], [84, 33], [85, 35], [90, 34], [89, 40], [91, 46], [97, 42]]]:
		t.slinger(l, 2.2, ink, {"glad": true, "lijn": false})
	t.st([[34, 31], [48, 29]], 1.8, ink, {"glad": true, "lijn": false})
	t.ov(95, 57, 8.6, 7.4, Palet.ROOD, {"toon": 2, "bol": true})
	t.zet(92, 54, [".r.r.", "rrrrr", ".rrr.", "..r.."], {"r": Palet.ROOD[4]})
	return Art.Plaat.new(t.klaar(), 0, 0)
