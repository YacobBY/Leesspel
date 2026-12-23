# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de stuurhut. Wat aan een wand hangt is getekend (tas/penseel.gd) om een nulpunt heen; wat op de vloer staat is van blokjes.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")

const OOG := Color("#4A3F47")
const HR := Palet.HERFST
const Jaar := preload("res://kern/jaargetijde.gd")
const GEEL := Palet.GEEL
const ROOD := Palet.ROOD
const HOUT := Palet.HOUT
const WIT := Palet.WITHOUT
const IJZER := [Color("#B5A6A6"), Color("#917F82"), Color("#716066"), Color("#584A51"), Color("#463A42")]
const KOPER := [Color("#FFD9AE"), Color("#F8BC8A"), Color("#EC9F70"), Color("#D98560"), Color("#BC6C54"), Color("#985648")]
const DAMP := [Color("#FFFFFF"), Color("#FBF8F4"), Color("#EFEBEE"), Color("#DDD8E2")]

static func tabel() -> Dictionary:
	return {"ketelvat": ketelvat, "ruit": ruit, "blaadjes": blaadjes, "fluit": fluit, "ketel": ketel, "meter": meter, "theepot": theepot, "plankje": plankje,
		"streepjes": streepjes, "watten": watten, "hoorntje": hoorntje, "hendel": hendel, "rem": rem, "stoeltje": stoeltje, "deurtje": deurtje, "kolenkit": kolenkit, "lampje": lampje}

## Een vel waarin (0, 0) het nulpunt is: links, boven, rechts en onder zoveel ruimte.
static func _vel(l: int, bo: int, r: int, on: int) -> Penseel:
	var t := Penseel.new(l + r, bo + on)
	t.schuif = Vector2(l, bo)
	return t

static func _af(t: Penseel, omlijn := true) -> Art.Plaat:
	var img := t.klaar(omlijn)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - int(t.schuif.x), u.position.y - int(t.schuif.y))

static func _samen(lijst: Array) -> Art.Plaat:
	var k := Rect2i()
	for i in lijst.size():
		var q: Art.Plaat = lijst[i]
		var r := Rect2i(q.dx, q.dy, q.img.get_width(), q.img.get_height())
		k = r if i == 0 else k.merge(r)
	var img := Image.create_empty(k.size.x, k.size.y, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in lijst:
		var bron: Image = q.img.duplicate()
		bron.convert(Image.FORMAT_RGBA8)
		img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(q.dx, q.dy) - k.position)
	return Art.Plaat.new(img, k.position.x, k.position.y)

static func _wolkje(t: Penseel, x: float, y: float, r: float) -> void:
	t.ov(x - r * 0.7, y + r * 0.25, r * 0.7, r * 0.6, DAMP, {"bol": true, "toon": 1, "lijn": false})
	t.ov(x + r * 0.7, y + r * 0.2, r * 0.75, r * 0.65, DAMP, {"bol": true, "toon": 1, "lijn": false})
	t.ov(x, y - r * 0.15, r * 0.9, r * 0.85, DAMP, {"bol": true, "toon": 1, "lijn": false})

static func _ogen(t: Penseel, x: int, y: int, wijd: int, dicht := false) -> void:
	for s in [-1, 1]:
		var ox: int = x + s * wijd - (1 if s < 0 else 0)
		if dicht: t.stip([[ox, y + 1], [ox + 1, y + 1]], OOG)
		else:
			t.stip([[ox, y], [ox + 1, y], [ox, y + 1], [ox + 1, y + 1]], OOG)
			t.stip([[ox + 1, y]], Color.WHITE)

# ------------------------------------------------------------------ de ketel

## Een liggende trommel die met zijn bolle voorkant naar je toe komt: u = x - z loopt langs de wand, d = x + z naar voren.
static func ketelvat(_p := {}) -> Array:
	var v: Array = []
	var cy := 35
	for u in range(-24, 25):
		for d in range(0, 24):
			if (u + d) & 1: continue
			var x := (d + u) / 2
			var z := (d - u) / 2
			for y in range(0, 60):
				var r := Vector2(u, y - cy).length()
				if r > 21.4: continue
				var voor := 13.0 + 6.0 * (1.0 - pow(r / 21.4, 2.0))
				if r > 19.4: voor = 15.0
				if d > voor or (d < voor - 4.0 and r < 18.6): continue
				var k: Color = KOPER[2]
				if r > 19.4 and d > 11: k = GEEL[2]
				elif d in [3, 4] and r > 19: k = GEEL[2]
				elif d > voor - 3.0:
					var h := atan2(y - cy, u)
					if r > 15.6 and r < 17.4 and absf(fposmod(h / (TAU / 20.0) + 0.5, 1.0) - 0.5) < 0.16: k = KOPER[0]
					elif Vector2(u, y - 29).length() < 13.0: k = Palet.VUUR.lerp(KOPER[1], 0.45)
					elif r > 15.0 and r < 18.2: k = KOPER[3]
					else:
						var gl := Vector2(u - 5.0, (y - cy) - 5.0).length()
						if u * 0.6 + (y - cy) > 9.5 and r > 11: k = KOPER[0] if r > 12.4 else KOPER[1]
						elif gl > 19.5: k = KOPER[4]
						elif gl > 15.0: k = KOPER[3]
				v.append({"x": x, "y": y, "z": z, "k": k})
	# het onderstel, met een asla
	for u in range(-15, 16):
		for d in range(0, 15):
			if (u + d) & 1: continue
			for y in range(0, 15):
				if d < 11 and y < 13: continue
				var k: Color = IJZER[3]
				if y >= 13: k = GEEL[2]
				elif y < 2: k = IJZER[4]
				elif absi(u) < 8 and y in [4, 5, 6, 7, 8, 9]: k = IJZER[2] if y != 7 or absi(u) > 2 else GEEL[2]
				v.append({"x": (d + u) / 2, "y": y, "z": (d - u) / 2, "k": k})
	# een pijp naar de wand, links en rechts
	for s in [-1, 1]:
		for y in range(40, 58): Vorm.bx(v, (20 * s + 6) / 2, y, (6 - 20 * s) / 2, 2, 1, 2, KOPER[1] if y % 9 else GEEL[2])
	return v

## Het vuurdeurtje: 0 en 1 gloed achter het rooster, 2 feller, 3 en 4 blaast, 5 open, 6 een kooltje kijkt boos, 7 en roept.
static func ketel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(34, 34, 40, 30)
	var vuur := [Palet.LICHT, Palet.LICHT_D, Palet.VUUR, HR[3], HR[4]]
	t.ov(0, 0, 21, 21, IJZER, {"bol": true, "toon": 1})
	for i in 10:
		var h := TAU * i / 10.0 + 0.3
		t.stip([[int(cos(h) * 18.5), int(sin(h) * 18.5)]], IJZER[0])
	if k < 5:
		t.ov(0, 0, 16, 16, IJZER, {"bol": true, "toon": 2})
		for i in 4:
			var y := -10 + i * 5
			var w := int(sqrt(maxf(0.0, 12.5 * 12.5 - (y + 1) * (y + 1))))
			for x in range(-w, w + 1):
				var n := Ruis.punt(x >> 1, i, 3 + (k if k < 2 else 0))
				var c: Color = Palet.VUUR if n < 0.45 else (Palet.LICHT_D if n < 0.85 else Palet.LICHT)
				if k == 2 or k == 3: c = Palet.LICHT_D if n < 0.4 else Palet.LICHT
				t.stip([[x, y], [x, y + 1], [x, y + 2]], c)
				t.stip([[x, y + 3]], HR[4])
		t.bk(13, -3, 20, 2, GEEL, {"rond": 2})
	else:
		t.ov(0, 0, 16, 16, [HR[4]], {"toon": 0})
		t.ov(0, 3, 14, 12, [Palet.VUUR], {"toon": 0, "lijn": false, "op": true})
		for i in 7:
			var x := -12 + i * 4
			var hoog := 6 + Ruis.heel(i, k, 4) % 7
			t.vh([[x - 3, 12], [x, 6 - hoog], [x + 3, 12]], [Palet.LICHT_D], {"toon": 0, "lijn": false, "op": true})
		t.ov(0, 11, 9, 5, [Palet.LICHT], {"toon": 0, "lijn": false, "op": true})
		if k > 5:
			var y0 := 1 if k == 6 else -1
			t.ov(0, y0 + 2, 9, 8, IJZER, {"bol": true, "toon": 3})
			t.stip([[-7, y0 + 8], [-3, y0 + 9], [2, y0 + 9], [6, y0 + 8]], Palet.VUUR)
			for s in [-1, 1]:
				t.bk(s * 4 - 2, y0 - 1, s * 4 + 2, y0 + 3, [Color.WHITE], {"toon": 0, "lijn": false})
				t.stip([[s * 3 - (1 if s < 0 else 0), y0 + 1], [s * 3 - (1 if s < 0 else 0), y0 + 2]], OOG)
				t.st([[s * 7, y0 - 4], [s * 2, y0 - 1]], 1.6, [Palet.VUUR], {"toon": 0, "lijn": false})
			if k == 6: t.st([[-2, y0 + 7], [0, y0 + 6], [2, y0 + 7]], 1.2, [Palet.LICHT_D], {"toon": 0, "lijn": false})
			else: t.ov(0, y0 + 7, 3, 2.2, [Palet.LICHT_D], {"toon": 0, "lijn": false})
		# het deurtje staat open, naar links
		t.ov(-23, 1, 6, 17, IJZER, {"bol": true, "toon": 2})
		t.ov(-22, 1, 3.4, 12, IJZER, {"toon": 3})
	t.bk(-22, -9, -17, -5, GEEL)
	t.bk(-22, 5, -17, 9, GEEL)
	if k == 3: _wolkje(t, 17, 4, 7)
	if k == 4:
		_wolkje(t, 14, 6, 8)
		_wolkje(t, 27, -3, 9)
	return _af(t)

## De drukmeter: 0 op vier uur, 1 en 2 wiebelt, 3 kijkt, 4 rood, 5 roder, 6 er komt damp uit.
static func meter(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(24, 26, 24, 16)
	var plaat: Color = [WIT[0], WIT[0], WIT[0], WIT[0], Palet.ROZE[1], ROOD[0], ROOD[0]][k]
	t.ov(0, 0, 11.5, 11.5, GEEL, {"bol": true, "toon": 2})
	t.ov(0, 0, 8.6, 8.6, [plaat], {"toon": 0})
	for i in 9:
		var h := deg_to_rad(150.0 + i * 30.0)
		t.stip([[roundi(cos(h) * 7.0 - 0.5), roundi(sin(h) * 7.0 - 0.5)]], ROOD[3] if i > 6 else HOUT[5])
	var hoek: float = [30, 8, 52, 30, -30, -78, -100][k]
	var r := Vector2.from_angle(deg_to_rad(hoek)) * 6.5
	t.st([[0, 0], [r.x, r.y]], 1.8, [ROOD[3] if k < 4 else ROOD[4]], {"toon": 0, "lijn": false})
	if k > 2:
		_ogen(t, 0, -4, 3)
		if k > 3: t.stip([[-6, 1], [-5, 1], [5, 1], [6, 1]], ROOD[2])
		t.stip([[-1, 3], [0, 3]], OOG)
	t.bk(-1.5, -1.5, 1.5, 1.5, GEEL, {"lijn": false})
	if k == 5: _wolkje(t, 9, -13, 4)
	if k == 6:
		_wolkje(t, 11, -16, 6)
		_wolkje(t, -11, -14, 5)
	return _af(t)

# ------------------------------------------------------------------ de voorruit

## 76 x 32. stand: boom (de kruin en de stam voor de ruit, de scheve hoorn erachter), licht (met een lichtbundel), vrij (leeg spoor, hoorn recht).
static func ruit(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "boom")
	var t := Penseel.new(76, 32)
	var o := {"toon": 0, "lijn": false}
	var l: Array = Palet.LUCHT["dag"]
	for i in 4: t.bk(0, i * 5, 76, 32, [l[2 + i]], o)
	t.ov(12, 24, 26, 13, [Jaar.ORANJE[1]], o)
	t.ov(62, 25, 30, 12, [Jaar.ORANJE[0]], o)
	t.ov(38, 26, 22, 9, [GEEL[2]], o)
	t.bk(0, 19, 76, 32, [Palet.WEI[2]], o)
	t.vh([[33, 19], [43, 19], [66, 33], [10, 33]], [Palet.ROTS[1]], o)
	for i in 5: t.bk(36 - i * i * 1.3 - 2, 20 + i * 2.6, 40 + i * i * 1.3 + 2, 21.4 + i * 2.6 + i * 0.3, [HOUT[4]], o)
	t.st([[36, 19], [20, 33]], 1.7, [IJZER[1]], o)
	t.st([[40, 19], [56, 33]], 1.7, [IJZER[1]], o)
	# de grote hoorn op zijn paal: scheef zolang de boom ertegen leunt
	if stand == "vrij":
		t.st([[62, 31], [62, 11]], 3, HOUT, {"toon": 4})
		_hoorn(t, 61, 9, 0.0)
	else:
		t.st([[64, 31], [68, 12]], 3, HOUT, {"toon": 4})
		_hoorn(t, 66, 10, 38.0)
	if stand != "vrij":
		t.st([[18, 21], [73, 25]], 7, HOUT, {"toon": 4})
		t.st([[18, 19], [73, 23]], 1.4, [HOUT[2]], o)
		t.st([[44, 21], [50, 13]], 3, HOUT, {"toon": 4})
		for y in 32:
			for x in 58:
				var d := 99.0
				for q: Array in [[6, 22, 14], [18, 12, 12], [28, 22, 11], [40, 14, 8], [3, 8, 9]]: d = minf(d, Vector2(x - q[0], (y - q[1]) * 1.15).length() / q[2])
				d += (Ruis.vlek(x * 1.0, y * 1.0, 3.5, 5) - 0.5) * 0.5
				if d > 1.0: continue
				var n := Ruis.vlek(x * 1.0 + 40, y * 1.0, 3.0, 8) + (x * 0.4 - y) * 0.012
				var c: Color = Jaar.ORANJE[1].lerp(WIT[1], 0.3) if n > 0.66 else (Jaar.ORANJE[1] if n > 0.52 else (Jaar.ORANJE[2] if n > 0.36 else (Jaar.ORANJE[3] if n > 0.22 else Jaar.ORANJE[4])))
				if d > 0.9: c = Jaar.ORANJE[3]
				t.stip([[x, y]], c)
		for q in [[[10, 26], [22, 22], [44, 22]], [[22, 22], [30, 13]], [[14, 25], [12, 14]]]: t.st(q, 1.6, [HOUT[5]], o)
	# de lamp van de trein schijnt van onderaf op de boom
	if stand == "licht":
		for y in 32:
			for x in 76:
				var a := absf(x - 35.0 + (31 - y) * 0.10) / (5.0 + (31 - y) * 0.75)
				if a < 1.0: t._stip(x, y, (t._haal(x, y) as Color).lerp(Palet.LICHT, 0.72 if a < 0.55 else (0.45 if a < 0.85 or (x + y) % 2 else 0.2)))
	# glans op het glas, en de ronde hoeken
	for y in 32:
		for x in 76:
			var hoek := mini(x, 75 - x) + mini(y, 31 - y)
			if hoek < 2: t._stip(x, y, GEEL[3])
			elif posmod(x + y, 47) in [6, 7, 8, 11]: t._stip(x, y, (t._haal(x, y) as Color).lerp(Color.WHITE, 0.35))
	return Art.Plaat.new(t.klaar(false), 0, 0)

static func _hoorn(t: Penseel, x: float, y: float, graden: float) -> void:
	var h := deg_to_rad(graden)
	var q := func(a: float, c: float) -> Array:
		var w := Vector2(a, c).rotated(h) + Vector2(x, y)
		return [w.x, w.y]
	t.vh([q.call(9, -2), q.call(9, 2), q.call(-3, 3), q.call(-10, 8), q.call(-10, -8), q.call(-3, -3)], GEEL, {"toon": 2})
	var m: Array = q.call(-10, 0)
	t.ov(m[0], m[1], 2.6, 8, [GEEL[4]], {"toon": 0, "hoek": graden, "lijn": false})

## Blad dat voorbij dwarrelt, van rechtsboven naar links. b en h = de maat van het raam, n = hoeveel blaadjes.
static func blaadjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var b: int = p.get("b", 70)
	var h: int = p.get("h", 30)
	var n: int = p.get("n", 2)
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for i in n:
		var f := fposmod(k / 10.0 + float(i) / n, 1.0) if h < 50 else fposmod(k / 12.0 + float(i) / n, 1.0)
		var x := int(b * (0.92 - 0.8 * f) + sin(f * TAU * 1.5 + i) * 3.0)
		var y := int(2 + (h - 8) * f + sin(f * TAU * 2.0) * 2.0)
		var c: Color = [HR[2], GEEL[3], ROOD[2]][i % 3]
		var vorm: Array = [["..#", "##.", "#.."], ["##.", ".##", "..."], [".#.", "##.", ".#."], ["#..", ".##", "..#"]][(k + i) % 4]
		for yy in 3:
			for xx in 3:
				if vorm[yy][xx] == "#" and x + xx < b and y + yy < h and x + xx >= 0 and y + yy >= 0: img.set_pixel(x + xx, y + yy, c if yy else c.lightened(0.15))
	return Art.Plaat.new(img, 0, 0)

# ------------------------------------------------------------------ links en rechts van de ketel

## De fluit met zijn koord: 1 het koord zakt, 2 en 3 een heel klein wolkje, 4 twee oren, 5 een muis met oorwarmers, 6 en die doet zijn ogen dicht.
static func fluit(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(18, 32, 22, 72)
	var trek: int = [0, 4, 6, 5, 0, 0, 0][k]
	if k > 3:
		var y := -10 if k == 4 else -17
		var gr := [Palet.STEEN[1], Palet.STEEN[2], Palet.STEEN[3], Palet.STEEN[4]]
		for s in [-1, 1]: t.ov(s * 6, y - 4, 4, 4, gr, {"bol": true, "toon": 1})
		t.ov(0, y + 3, 7.5, 7, gr, {"bol": true, "toon": 1})
		t.ring(0, y + 1, 9, 9.5, 2, Palet.ROZE, {"van": 190, "tot": 350})
		for s in [-1, 1]: t.ov(s * 8, y + 3, 3, 4, Palet.ROZE, {"bol": true, "toon": 2})
		_ogen(t, 0, y + 2, 3, k == 6)
		t.stip([[-1, y + 5], [0, y + 5]], Palet.ROZE[4])
		if k > 4: t.stip([[-1, y + 7], [0, y + 7]], OOG)
	# een lange koperen fluit op een voetje
	t.bk(-5.5, -6, 5.5, 5, GEEL, {"rond": 3, "toon": 2})
	if k < 4: t.ov(0, -7, 4.5, 3, GEEL, {"bol": true, "toon": 3})
	else: t.bk(-5.5, -7, 5.5, -4, GEEL, {"toon": 3})
	t.bk(-3, -1, 3, 2, [GEEL[5]], {"toon": 0})
	t.bk(-4, 5, 4, 12, GEEL, {"toon": 3})
	t.bk(-7, 11, 7, 15, HOUT, {"toon": 4, "rond": 1})
	for y in range(15, 47 + trek): t.stip([[0 if posmod(y, 4) < 2 else -1, y]], WIT[1] if posmod(y, 4) < 2 else WIT[3])
	t.ov(-0.5, 50 + trek, 4, 5.5, ROOD, {"bol": true, "toon": 1})
	t.bk(-2.5, 44 + trek, 1.5, 46 + trek, GEEL)
	if k == 2: _wolkje(t, 9, -9, 3)
	if k == 3: _wolkje(t, 13, -14, 4)
	return _af(t)

static func plankje(_p := {}) -> Art.Plaat:
	var t := _vel(14, 4, 14, 12)
	t.vh([[-8, 3], [-4, 3], [-8, 9]], GEEL, {"toon": 3})
	t.vh([[8, 3], [4, 3], [8, 9]], GEEL, {"toon": 3})
	t.bk(-12, 0, 11, 4, HOUT, {"toon": 1})
	return _af(t)

static func theepot(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(16, 34, 16, 2)
	var m := Palet.PLEISTER
	t.ring(7, -7, 5, 5, 2, m, {"toon": 2})
	t.vh([[-5, -4], [-12, -11], [-9, -12], [-3, -8]], m, {"toon": 2})
	t.ov(0, -6, 7.5, 6, m, {"bol": true, "toon": 1})
	t.bk(-6, -7, 6, -5, ROOD, {"toon": 1, "op": true, "glad": true})
	t.ov(0, -12, 4.5, 2, m, {"toon": 2})
	t.ov(0, -14.5, 1.6, 1.6, ROOD, {"toon": 1})
	var d := _vel(26, 40, 6, 0)
	for i in 9:
		var y := -13 - i * 2
		var x := -12 + roundi(sin(i * 0.9 - k * TAU / 5.0) * (0.8 + i * 0.25))
		if i > 5 and (k + i) % 2: continue
		d.stip([[x, y], [x, y - 1]] + ([[x + 1, y], [x + 1, y - 1]] if i in [2, 3, 4, 5] else []), WIT[0] if i < 6 else WIT[1])
	return _samen([_af(d, false), _af(t)])

# ------------------------------------------------------------------ de linker wand

## Het laatste bosje, met het krijtje op zijn plankje. 1 staat op, 2 tikt, 3 een spin zakt, 4 hangt ernaast, 5 trekt, 6 de vierde streep staat er.
static func streepjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(34, 74, 34, 24)
	var krijt := WIT[0]
	var los := _vel(34, 74, 34, 24)
	var n := 3 if k < 5 else 4
	for i in n:
		var x := 2 + i * 4
		var laag := -2 - x / 2
		var van := laag - 11
		if k == 5 and i == 3: van = laag - 5
		for y in range(van, laag): los.stip([[x, y]] + ([[x + 1, y]] if (y + i) % 5 else []), krijt)
	# het plankje langs de wand
	t.vh([[-24, 14], [20, -8], [20, -5], [-24, 17]], HOUT, {"toon": 1})
	t.vh([[-24, 17], [20, -5], [20, -3], [-24, 19]], [HOUT[4]], {"toon": 0, "lijn": false})
	if k in [1, 2]:
		var dx := 0 if k == 1 else 5
		t.bk(-14 + dx, -9, -8 + dx, 6, WIT, {"toon": 1, "rond": 1, "hoek": 0 if k == 1 else 24})
		_ogen(t, -11 + dx + (0 if k == 1 else 2), -5, 1)
	else:
		t.bk(-20, 4, -5, 9, WIT, {"toon": 1, "rond": 1, "hoek": -26})
	t.bk(9, -7, 14, -2, Palet.ROZE, {"toon": 2, "hoek": -26})
	if k >= 3:
		var y := [-34, -14, -9, -14][k - 3] as int
		var x := 22
		for yy in range(-72, y - 5): los.stip([[x, yy]], WIT[1])
		for s in [-1, 1]:
			for j in 3: t.st([[x + s * 4, y - 2 + j * 2], [x + s * 8, y - 5 + j * 4], [x + s * 9, y - 2 + j * 5]], 1.2, [Palet.LILA[5]], {"toon": 0, "lijn": false})
		if k in [4, 5]: t.st([[x - 5, y], [15, y - 3]], 1.4, [Palet.LILA[5]], {"toon": 0, "lijn": false})
		t.ov(x, y, 6, 5.5, Palet.LILA, {"bol": true, "toon": 2})
		_ogen(t, x, y - 2, 2, k == 6)
		if k == 6: t.st([[x - 2, y + 2], [x, y + 3], [x + 2, y + 2]], 1, [OOG], {"toon": 0, "lijn": false})
	return _samen([_af(los, false), _af(t)])

# ------------------------------------------------------------------ de rechter wand

## De zak watten aan zijn haak: 1 en 2 schudt, 3 kijkt, 4 twee lege plekjes, 5 daar kijkt hij naar.
static func watten(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _vel(26, 12, 26, 50)
	var s: int = [0, -2, 2, 0, 0, 0][k]
	t.bk(-1.5, -5, 1.5, 2, GEEL, {"toon": 3})
	t.st([[0, 2], [-9 + s, 14]], 1.6, [ROOD[3]], {"toon": 0})
	t.st([[0, 2], [9 + s, 14]], 1.6, [ROOD[3]], {"toon": 0})
	var w := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#F4F1F6"), Color("#E0DBE8")]
	for q: Array in [[-9, 16, 5], [9, 16, 5], [-3, 12, 5.5], [4, 12, 5], [0, 17, 6]]:
		if k > 3 and q[0] in [-3, 9]: continue
		t.ov(q[0] + s, q[1], q[2], q[2], w, {"bol": true, "toon": 1})
	if k > 3:
		t.ov(-4 + s, 14, 4.5, 3.5, [HOUT[5]], {"toon": 0})
		t.ov(9 + s, 17, 3.5, 3, [HOUT[5]], {"toon": 0})
	t.vh([[-13 + s, 18], [13 + s, 20], [12 + s * 0.5, 42], [7, 46], [-8, 45], [-12 + s * 0.5, 40]], Palet.PLEISTER, {"toon": 1})
	t.vh([[-13 + s, 18], [13 + s, 20], [13 + s, 24], [-13 + s, 22]], ROOD, {"toon": 1})
	t.bk(-12, 38, 13, 40, [ROOD[1]], {"toon": 0, "op": true})
	if k > 2:
		_ogen(t, s, 28 if k != 5 else 26, 4)
		t.stip([[-1, 33], [0, 34], [1, 33]] if k == 3 else [[-1, 34], [0, 33], [1, 34]], OOG)
	else: _ogen(t, s, 28, 4, true)
	return _af(t)

## Het hoorntje van de praatlijn: een plankje, een koperen toeter, en een draad die het zijraam uit loopt.
static func hoorntje(_p := {}) -> Art.Plaat:
	var t := _vel(20, 74, 20, 26)
	t.slinger([[3, -6], [9, -18], [4, -30], [6, -44], [9, -61]], 1.6, [ROOD[3]], {"toon": 0})
	t.vh([[-8, -13], [10, -4], [10, 18], [-8, 9]], HOUT, {"toon": 1})
	t.vh([[-6, -10], [8, -3], [8, 15], [-6, 8]], [HOUT[2]], {"toon": 0, "lijn": false})
	t.bk(-1, -8, 5, 6, GEEL, {"toon": 3, "rond": 2})
	t.vh([[0, -4], [0, 4], [-11, 11], [-11, -8]], GEEL, {"toon": 2})
	t.ov(-11.5, 1.5, 4, 10, GEEL, {"toon": 1})
	t.ov(-12, 1.5, 2.4, 7.5, [GEEL[5]], {"toon": 0})
	t.ov(4, 11, 2, 2, ROOD, {"toon": 1})
	return _af(t)

static func lampje(_p := {}) -> Art.Plaat:
	var t := _vel(12, 16, 12, 34)
	t.bk(-0.5, -14, 0.8, 4, [GEEL[4]], {"toon": 0, "lijn": false})
	t.vh([[-3, 4], [3, 4], [8, 12], [-8, 12]], ROOD, {"toon": 2})
	t.ov(0, 15, 5, 6, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D], {"toon": 1})
	t.bk(-8, 11, 8, 13, GEEL)
	return _af(t)

# ------------------------------------------------------------------ op de vloer

## De grote hendel met spinrag: 1 en 2 het web trilt, 3 hij kijkt, 4 tot 6 een pufje. Zijn knop is zijn hoofd.
static func hendel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 10, 1, 10, IJZER[3])
	Vorm.bx(v, -4, 1, -4, 8, 4, 8, ROOD[2])
	Vorm.bx(v, -4, 5, -4, 8, 1, 8, GEEL[2])
	Vorm.bx(v, -1, 6, -4, 2, 1, 8, IJZER[4])
	for y in range(6, 25): Vorm.bx(v, -1, y, 2 - (y - 6) / 7, 2, 1, 2, IJZER[0] if y % 8 else GEEL[2])
	Vorm.ell(v, 0, 27, -1, 3.9, 3.9, 3.9, ROOD[1])
	var lijst := [Art.bak(v)]
	var t := _vel(40, 100, 40, 12)
	var s: float = [0.0, 1.0, -1.0, 0.0, 0.0, 0.0, 0.0][k]
	# het web, van de knop naar de vloer en de wand
	var q := [[7, -52], [20, -42 + s], [21, -22 - s], [6, -13]]
	var hart := [11 + s, -32]
	for r: Array in q: t.st([hart, r], 1.0, [WIT[1]], {"toon": 0, "lijn": false})
	for f in [0.38, 0.68, 0.96]:
		var ring_: Array = []
		for r: Array in q: ring_.append([lerpf(hart[0], r[0], f), lerpf(hart[1], r[1], f) + (2.0 if f > 0.5 else 0.0)])
		t.st(ring_, 1.0, [WIT[0]], {"toon": 0, "lijn": false})
	var kx := 2
	var ky := -54
	if k < 3:
		for q2 in [[-5, 0], [-4, 1], [-3, 1], [-2, 0], [2, 0], [3, 1], [4, 1], [5, 0]]: t.stip([[kx + q2[0], ky + q2[1]]], OOG)
	else: _ogen(t, kx, ky - 1, 3)
	if k > 3: t.ov(kx, ky + 6, 2.0 if k == 4 else 1.4, 1.6, [OOG], {"toon": 0, "lijn": false})
	if k == 4: _wolkje(t, kx - 14, ky + 4, 4)
	if k == 5: _wolkje(t, kx - 18, ky - 2, 7)
	if k == 6: _wolkje(t, kx - 21, ky - 12, 5)
	lijst.append(_af(t, false))
	return _samen(lijst)

## De rem: een brede houten hendel in de vloer, naar Rem toe gebogen.
static func rem(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, -4, 10, 1, 8, GEEL[2])
	Vorm.bx(v, -3, 1, -2, 6, 1, 4, IJZER[4])
	for y in range(1, 17):
		var x := 1 - y / 6
		Vorm.bx(v, x - 1, y, -2, 3, 1, 4, HOUT[3] if y not in [5, 6, 14] else GEEL[2])
	Vorm.bx(v, -4, 17, -5, 4, 4, 10, ROOD[2])
	Vorm.bx(v, -4, 17, -5, 4, 4, 1, GEEL[2])
	Vorm.bx(v, -4, 17, 4, 4, 4, 1, GEEL[2])
	return v

## Een mintgroen klapstoeltje: 0 de zitting staat omhoog, 1 half, 2 open, 3 open en het kijkt opzij, 4 dicht met een schrikje, 5 dicht en blij.
static func stoeltje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var m := Palet.MINT
	var v: Array = []
	for z in [-6, 5]:
		Vorm.bx(v, -5, 0, z, 1, 21, 1, m[4])
		Vorm.bx(v, 3, 0, z, 1, 7, 1, m[4])
		Vorm.bx(v, -4, 6, z, 7, 1, 1, m[4])
	Vorm.bx(v, -5, 12, -5, 1, 8, 10, m[2])
	Vorm.bx(v, -5, 20, -6, 1, 2, 12, m[1])
	if k in [2, 3]:
		Vorm.bx(v, -4, 7, -5, 8, 2, 10, m[1])
		Vorm.bx(v, 4, 7, -5, 1, 2, 10, GEEL[2])
	elif k == 1:
		for i in 7: Vorm.bx(v, -3 + i * 2 / 3, 7 + i, -5, 2, 1, 10, m[1])
	else:
		Vorm.bx(v, -4, 7, -5, 2, 8, 10, m[1])
		Vorm.bx(v, -4, 15, -5, 2, 1, 10, GEEL[2])
	var t := _vel(30, 70, 30, 10)
	# het gezicht zit op de rug, het kaartje hangt aan de zijkant
	var ox := -8
	var oy := -36
	var kijk := 1 if k == 3 else 0
	_ogen(t, ox + kijk + (3 if k in [0, 4, 5] else 0), oy + (11 if k in [0, 4, 5] else 2), 3, k in [0, 5])
	var zw := 2 if k in [1, 3] else 0
	t.st([[-20, -34], [-20 - zw, -26]], 1.0, [WIT[0]], {"toon": 0, "lijn": false})
	t.vh([[-20 - zw, -27], [-16 - zw, -24], [-16 - zw, -15], [-24 - zw, -15], [-24 - zw, -24]], WIT, {"toon": 0})
	t.stip([[-22 - zw, -22], [-21 - zw, -22], [-20 - zw, -22], [-19 - zw, -22], [-22 - zw, -19], [-21 - zw, -19], [-20 - zw, -19]], ROOD[3])
	return _samen([Art.bak(v), _af(t)])

## Het deurtje van de opstap, wijd open.
static func deurtje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -17, 1, 12, 17, ROOD[2])
	for z in [-17, -1]: Vorm.bx(v, 0, 0, z, 1, 13, 1, GEEL[2])
	for y in [0, 12]: Vorm.bx(v, 0, y, -17, 1, 1, 17, GEEL[2])
	Vorm.verf(v, 0, 1, 3, 9, -13, -5, ROOD[1])
	Vorm.bx(v, 0, 0, 0, 1, 16, 1, GEEL[2])
	Vorm.ell(v, 0.5, 17, 0.5, 1.4, 1.4, 1.4, GEEL[2])
	return v

static func kolenkit(_p := {}) -> Array:
	var v: Array = []
	for y in range(0, 7):
		for x in range(-7, 8):
			for z in range(-7, 8):
				var r := Vector2(x, z).length()
				var rr := 3.6 + y * 0.24
				if r <= rr and (r > rr - 1.6 or y == 0): v.append({"x": x, "y": y, "z": z, "k": GEEL[2] if y == 6 else (IJZER[1] if y != 3 else IJZER[2])})
	for q: Array in [[-2, 0, 2.4], [2, 2, 2.4], [2, -2, 2.2], [-1, -3, 2.0], [-1, 3, 2.0], [0, 0, 2.8]]:
		Vorm.ell(v, q[0], 4.6 + q[2] * 0.4, q[1], q[2], q[2] * 0.9, q[2], IJZER[4] if q[0] < 1 else IJZER[3])
	return v
