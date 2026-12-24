# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de kas in thema oerwoud. `beeld` kiest het bewegingsplaatje. Wat in de verte of tegen het glas staat is in pixels getekend, met blad().
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Glas := preload("res://plekken/kas_oerwoud/glas.gd")
const M := preload("res://erbij5/_modellen.gd")

const OOG := Color("#4A3F47")
const WIT := Color("#FFFDF6")
const HUIS := [Color("#F3A9BA"), Color("#E0879E"), Color("#C06A86")]
const SLAK := [Color("#FFE2A0"), Color("#FBC97F"), Color("#E3AA62")]
const IJZER := [Color("#E2F6EA"), Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6"), Color("#5D9E8D"), Color("#4B7F77")]
## Rijen blad: licht, gewoon, schaduw, donker, nerf, rand.
const VERS := [Color("#D9EB9C"), Color("#BADB86"), Color("#98C77A"), Color("#7BB074"), Color("#EAF3B6"), Color("#4F8566")]
const DIEP := [Color("#A3CE7E"), Color("#7FB874"), Color("#62A070"), Color("#4F8A69"), Color("#C2E08E"), Color("#3F7160")]
const BLAUWIG := [Color("#A9D9B0"), Color("#82C09B"), Color("#64A68A"), Color("#528F7C"), Color("#CDEBC4"), Color("#3E7168")]
const GEELIG := [Color("#E4EE9E"), Color("#CBDD80"), Color("#AEC86E"), Color("#8FB067"), Color("#F4F6C0"), Color("#5F8A5E")]
const SLA := [Color("#EDF6B4"), Color("#D6EC98"), Color("#B9DC82"), Color("#98C878"), Color("#FBFCD8"), Color("#5B9465")]
const LEVEND := ["regen_binnen", "regen_buiten", "glim", "druppels"]

static func tabel() -> Dictionary:
	return {"sla": sla, "ton": ton, "tomaten": tomaten, "dak": dak, "dakblad": dakblad, "rank": rank, "tent": tent, "stroman": stroman, "pepers": pepers, "gieter": gieter,
		"soepbord": soepbord, "bordvorm": bordvorm, "kookvuur": kookvuur, "vuurvorm": vuurvorm, "sop": sop, "tuinbord": tuinbord, "woldraad": woldraad, "plas": plas,
		"regen_binnen": regen_binnen, "regen_buiten": regen_buiten, "glim": glim, "druppels": druppels, "boom": boom, "molen": molen, "plant": plant, "bloem": bloem, "liaan": liaan, "uitblad": uitblad, "hoek": hoek, "varen": varen}

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	if k.a >= 1.0: img.set_pixel(x, y, k)
	else: img.set_pixel(x, y, img.get_pixel(x, y).blend(k))

static func _vel(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

# ------------------------------------------------------------------ een blad

## Een blad van a (steel) naar c (punt), krom met `buig` px opzij. soort: "" glad, "gat" (gatenplant), "scheur" (banaan), "varen" (veer), "rafel" (sla).
## waas: hoeveel van WAAS erdoor zit (achter het glas).
const WAAS := Color("#DDF0DC")
static func blad(img: Image, a: Vector2, c: Vector2, buig: float, breed: float, rij: Array, soort := "", waas := 0.0, zaad := 1) -> void:
	var n := 18
	var dw := (c - a).orthogonal().normalized()
	var m := (a + c) / 2.0 + dw * buig * 2.0
	var pt: Array[Vector2] = []
	for i in n + 1:
		var t := i / float(n)
		pt.append(a.lerp(m, t).lerp(m.lerp(c, t), t))
	var k := Rect2(a, Vector2.ZERO)
	for q in pt: k = k.expand(q)
	k = k.grow(breed + 2.0)
	var lang := a.distance_to(c)
	var ruim := (breed + 2.0) * (breed + 2.0)
	for y in range(maxi(0, floori(k.position.y)), mini(img.get_height(), ceili(k.end.y))):
		for x in range(maxi(0, floori(k.position.x)), mini(img.get_width(), ceili(k.end.x))):
			var p := Vector2(x, y)
			var best := 1e9
			var bi := 0
			for i in n + 1:
				var d2 := p.distance_squared_to(pt[i])
				if d2 < best:
					best = d2
					bi = i
			if best > ruim: continue
			var i0 := clampi(bi, 1, n - 1)
			var r := (pt[i0 + 1] - pt[i0 - 1]).normalized()
			var v := p - pt[bi]
			var t := (bi + clampf(v.dot(r) / maxf(1.0, lang / n), -0.5, 0.5)) / n
			if t < 0.0 or t > 1.02: continue
			var d := v.dot(Vector2(-r.y, r.x))
			if absf(v.dot(r)) > lang / n + 1.5: continue
			var w := breed * pow(maxf(0.0, sin(PI * pow(clampf(t, 0.0, 1.0), 0.72))), 0.72)
			if soort == "rafel": w = breed * pow(maxf(0.0, sin(PI * pow(clampf(t, 0.0, 1.0), 1.15) * 0.93 + 0.12)), 0.62) * (1.0 + 0.13 * sin(t * 30.0 + zaad * 2.0 + (1.5 if d > 0 else 0.0)))
			if absf(d) > w: continue
			var q := absf(d) / maxf(w, 0.1)
			var ader := fposmod(t * lang / 6.5 - q * w / 7.0 + zaad * 0.3, 1.0)
			if soort == "varen" and q > 0.16 and ader < 0.42: continue
			if soort == "scheur" and q > 0.45 and ader < 0.24 and Ruis.punt(int(t * lang / 6.5), int(d > 0), zaad) < 0.55: continue
			if soort == "gat":
				var groot := fposmod(t * lang / 11.0 - q * w / 13.0 + zaad * 0.3, 1.0)
				if q > 0.52 and groot < 0.30 and t > 0.12 and t < 0.92: continue
			var zij := Vector2(-r.y, r.x) * signf(d)
			var licht := zij.dot(Vector2(0.55, -0.83))
			var toon := 1 if licht > 0.0 else 2
			if licht > 0.0 and q > 0.35 and q < 0.8 and t > 0.2: toon = 0
			if licht <= 0.0 and q > 0.55: toon = 3
			if ader > 0.80 and q > 0.1 and soort != "varen": toon = maxi(0, toon - 1)
			var kl: Color = rij[toon]
			if absf(d) < 0.75: kl = rij[4]
			if absf(d) > w - 1.05 and w > 1.6: kl = rij[5] if licht <= 0.0 else rij[5].lerp(rij[2], 0.35)
			if waas > 0.0: kl = kl.lerp(WAAS, waas)
			img.set_pixel(x, y, kl)

## Een plant van een paar bladeren uit een punt. bladen: [[dx, dy, buig, breed, soort, rij-nummer], ...]
const RIJEN := [VERS, DIEP, BLAUWIG, GEELIG]
static func _bos(img: Image, o: Vector2, bladen: Array, waas := 0.0) -> void:
	for i in bladen.size():
		var q: Array = bladen[i]
		var van := o + Vector2(q[0], q[1]) * 0.10
		var r: Array = RIJEN[q[5]]
		if absf(q[1]) + absf(q[0]) > 34: Glas.lijn([o, van + Vector2(q[0], q[1]) * 0.12], 2.4, func(x: int, y: int, d: float) -> void: _zet(img, x, y, r[3 if d < 0 else 2].lerp(WAAS, waas)))
		blad(img, van, o + Vector2(q[0], q[1]), q[2], q[3], r, q[4], waas, i + 1)

const PLANTEN := {
	"banaan": [[[-34, -52, -6, 11, "scheur", 1], [36, -58, 7, 12, "scheur", 1], [-14, -84, -5, 13, "scheur", 0], [16, -90, 6, 13, "scheur", 0], [-40, -20, -8, 9, "scheur", 2], [38, -26, 8, 10, "scheur", 0]], [90, 100]],
	"gaten": [[[-30, -46, -5, 13, "gat", 2], [32, -40, 6, 13, "gat", 2], [-6, -66, -4, 15, "gat", 1], [22, -62, 5, 13, "gat", 1], [-26, -16, -6, 10, "gat", 1], [30, -12, 6, 10, "gat", 0]], [84, 84]],
	"varen": [[[-30, -30, -9, 8, "varen", 0], [30, -32, 9, 8, "varen", 0], [-14, -44, -6, 8, "varen", 1], [15, -46, 6, 8, "varen", 1], [-34, -8, -9, 7, "varen", 1], [34, -10, 9, 7, "varen", 0], [0, -40, 2, 7, "varen", 0]], [84, 60]],
	"laag": [[[-22, -20, -5, 7, "", 1], [22, -22, 5, 7, "", 0], [-8, -30, -3, 8, "", 0], [10, -31, 3, 8, "", 1], [-18, -4, -3, 6, "", 0], [18, -5, 3, 6, "", 1]], [56, 44]]}

static func plant(p := {}) -> Art.Plaat:
	var s: Array = PLANTEN[p.get("soort", "banaan")]
	var img := _vel(s[1][0] + 16, s[1][1] + 14)
	var o := Vector2((s[1][0] + 16) / 2, s[1][1] + 6)
	_bos(img, o, s[0], p.get("waas", 0.0))
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

static func varen(p := {}) -> Art.Plaat: return plant({"soort": "varen"}.merged(p))

## Een hoek vol blad, over de dieren heen: linksonder of rechtsonder.
static func hoek(p := {}) -> Art.Plaat:
	var img := _vel(100, 100)
	match p.get("waar", "links"):
		"links": _bos(img, Vector2(4, 98), [[14, -72, 6, 12, "scheur", 2], [44, -58, 8, 15, "gat", 1], [72, -28, 10, 13, "gat", 2], [26, -34, 5, 10, "", 0], [60, -6, 7, 9, "", 1]])
		"rechts": _bos(img, Vector2(96, 98), [[-10, -76, -6, 12, "gat", 1], [-42, -60, -8, 14, "scheur", 1], [-70, -28, -10, 13, "scheur", 2], [-26, -34, -5, 10, "", 0], [-58, -6, -7, 9, "", 2]])
	return Art.Plaat.new(img, 0, -98)

## Een grote bloem met zes blaadjes, plat van voren.
static func bloem(p := {}) -> Art.Plaat:
	var r: float = p.get("r", 7.0)
	var rij: Array = {"roze": Palet.ROZE, "geel": Palet.GEEL, "lila": Palet.LILA}[p.get("kleur", "roze")]
	var img := _vel(24, 24)
	for y in 24: for x in 24:
		var d := Vector2(x - 11.5, (y - 11.5) * 1.12)
		var h := fposmod(d.angle() + 0.4, TAU / 6.0) - TAU / 12.0
		var w := r * (0.62 + 0.38 * cos(h * 6.0) * 0.9 + 0.1)
		var l := d.length()
		if l > w: continue
		var c: Color = rij[1 if d.x - d.y > 0 else 2]
		if l > w - 1.2: c = rij[4]
		elif absf(h) < 0.09: c = rij[3]
		if l < r * 0.30: c = Palet.GEEL[1 if d.x - d.y > 0 else 3]
		img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -12, -12)

## Een sliert met blaadjes, hangend: (0, 0) is waar hij vastzit.
static func liaan(p := {}) -> Art.Plaat:
	var lang: int = p.get("lang", 40)
	var img := _vel(30, lang + 12)
	var z: int = p.get("zaad", 1)
	for y in lang: for d in 2: _zet(img, 14 + d + roundi(sin(y * 0.12 + z) * 2.0), y, Color("#68A06C") if d else Color("#A9D07A"))
	for i in lang / 9:
		var a := Vector2(15 + sin((i * 9 + 5) * 0.12 + z) * 2.0, i * 9 + 5)
		var s := 1 if (i + z) % 2 else -1
		blad(img, a, a + Vector2(s * 11, 6), 1.5 * s, 3.6, [VERS, DIEP, GEELIG][(i + z) % 3], "", 0.0, i)
	return Art.Plaat.new(img, -15, 0)

## Een paar bladeren die tussen de spijlen door naar buiten steken. kant: -1 links, 1 rechts.
static func uitblad(p := {}) -> Art.Plaat:
	var s: int = p.get("kant", 1)
	var img := _vel(90, 90)
	var z: int = p.get("zaad", 1) % 2
	_bos(img, Vector2(45, 60), [[s * 26, -26, s * 5, 9, "gat" if z else "scheur", 1], [s * 34, -4, s * 6, 9, "scheur", 0 if z else 2], [s * 6, -36, s * 3, 8, "scheur", 2 if z else 0], [-s * 20, -16, -s * 4, 7, "", 1]])
	return Art.Plaat.new(img, -45, -60)

# ------------------------------------------------------------------ de vier reuzenkroppen

## [dx, dy, maat] vanaf de voet van de voorste, van achter naar voren.
const KROPPEN := [[-83, -38, 0.86], [-60, -28, 0.94], [-36, -17, 1.02], [0, 0, 1.28]]
const SLAMAAT := Vector2i(170, 130)
const SLAVOET := Vector2(126, 118)

## doe: lees (0, 1 kijken), slaat (0, 1: de bladzij om), schuilt (0, 1: de brief als hoedje), rust (0, 1), wip (0, 1: om en om omhoog), buigt (de voorste leunt naar voren).
static func sla(p := {}) -> Art.Plaat:
	var img := _vel(SLAMAAT.x, SLAMAAT.y)
	var k := int(p.get("beeld", 0))
	var doe: String = p.get("doe", "lees")
	for i in 4:
		var q: Array = KROPPEN[i]
		var y := 0
		if doe == "wip": y = -3 if i % 2 == k else 0
		_krop(img, SLAVOET + Vector2(q[0], q[1] + y), q[2], i, doe, k)
	return Art.Plaat.new(img, -int(SLAVOET.x), -int(SLAVOET.y))

static func _krop(img: Image, o: Vector2, s: float, i: int, doe: String, k: int) -> void:
	var voorste := i == 3
	var leun := Vector2(0, 0)
	if voorste and doe == "buigt": leun = Vector2(-9, 5)
	# een schaduw op de grond
	for y in range(-10, 11): for x in range(-34, 32):
		if Vector2((x + 2) / (24.0 * s), y / (7.0 * s)).length() < 1.0 and Rect2i(Vector2i.ZERO, img.get_size()).has_point(Vector2i(o) + Vector2i(x, y)):
			if img.get_pixelv(Vector2i(o) + Vector2i(x, y)).a == 0.0: img.set_pixelv(Vector2i(o) + Vector2i(x, y), Color(0.12, 0.25, 0.30, 0.30))
	var b := o + Vector2(0, -8 * s)
	var top := b + leun
	for q in [[-24, -34, -3, 10], [24, -36, 3, 10], [-12, -46, -2, 11], [13, -47, 2, 11]]:
		blad(img, b, top + Vector2(q[0], q[1]) * s, q[2] * s, q[3] * s, SLA if absf(q[0]) < 20 else VERS, "rafel", 0.0, i * 7 + int(q[0]))
	# de bol: gevouwen bladeren over elkaar
	var m := b + leun * 0.8 + Vector2(0, -19 * s)
	var rx := 17.0 * s
	var ry := 19.0 * s
	for y in range(int(m.y - ry) - 1, int(m.y + ry) + 2):
		for x in range(int(m.x - rx) - 1, int(m.x + rx) + 2):
			var d := Vector2((x - m.x) / rx, (y - m.y) / ry)
			var r := d.length()
			if r > 1.0: continue
			var t := 0.42 - d.x * 0.30 + d.y * 0.42
			var naad := absf(d.x + 0.10 - 0.62 * sin((d.y + 1.0) * 1.1) * 0.5)          # het buitenste blad valt schuin over de bol
			var c: Color = SLA[clampi(int(t * 4.0), 0, 3)]
			if naad < 0.055 and d.y < 0.1: c = SLA[3]
			var ader := fposmod((d.y * 2.2 + absf(d.x + 0.1) * 1.4) * 1.6 + i * 0.3, 1.0)
			if ader < 0.10 and r < 0.93 and absf(d.x) > 0.25: c = c.lerp(SLA[4], 0.7)
			if r > 1.0 - 1.1 / rx: c = SLA[5]
			_zet(img, x, y, c)
	# de kraag van losse bladeren om de voet
	for q in [[-29, -12, -5, 9], [28, -13, 5, 9], [-19, 1, -4, 9], [19, 1, 4, 9]]:
		blad(img, b + Vector2(signf(q[0]) * 3, 3) * s, b + Vector2(q[0], q[1]) * s, q[2] * s, q[3] * s, VERS if q[1] < 0 else SLA, "rafel", 0.0, i * 5 + int(q[0]))
	blad(img, b + Vector2(-2, -3) * s, b + Vector2(1, 9 * s), 0, 9 * s, SLA, "rafel", 0.0, i + 2)
	var og := m + Vector2([-6.0, -6.0, -3.5, 0.0][i] * s, -3 * s)
	match doe:
		"lees", "slaat", "buigt":
			var kijk := Vector2i(0, 1) if voorste else Vector2i(1, 1)
			if doe == "lees" and k == 1: kijk = Vector2i(1, 1) if voorste else Vector2i(1, 0)
			if doe == "buigt": kijk = Vector2i(-1, 1) if voorste else Vector2i(0, 0)
			_ogen(img, og, s, kijk, false)
			if voorste and doe != "buigt":
				_brief_open(img, m + Vector2(0, 14), k if doe == "slaat" else -1)
				blad(img, b + Vector2(-17, 3), m + Vector2(-12, 14), -6, 6, SLA, "rafel", 0.0, 3)
				blad(img, b + Vector2(17, 3), m + Vector2(13, 14 - (6 if doe == "slaat" else 0)), 6, 6, SLA, "rafel", 0.0, 4)
			else: _mond(img, og, s, false)
			if voorste and doe == "buigt": M.brief(img, b.x + 14, b.y + 4, 0.1, "wit", 9.0, true, 1)
		"schuilt":
			_ogen(img, og, s, Vector2i.ZERO, k == 0 or not voorste)
			_mond(img, og, s, true)
			_hoedje(img, Vector2(m.x, m.y - ry - 1 + (1 if (i + k) % 2 else 0)), s, i)
		_:
			_ogen(img, og, s, Vector2i.ZERO, doe == "wip" or (doe == "rust" and k == 1))
			_mond(img, og, s, true)

static func _ogen(img: Image, m: Vector2, s: float, kijk: Vector2i, dicht: bool) -> void:
	var g := s > 1.05
	for kant: int in [-1, 1]:
		var x := roundi(m.x + kant * 6.0 * s) - 2
		var y := roundi(m.y) - 3
		if dicht:
			for q in [[0, 2], [1, 1], [2, 1], [3, 2]]: _zet(img, x + q[0], y + q[1], OOG)
			continue
		var b := 5 if g else 4
		var h := 6 if g else 5
		for j in h: for i in b: if not (i in [0, b - 1] and j in [0, h - 1]): _zet(img, x + i, y + j, WIT)
		for j in 3: for i in 2 + int(g): _zet(img, x + 1 + clampi(kijk.x, -1, 1) + i, y + 1 + clampi(kijk.y, 0, 2) + j, OOG)
		_zet(img, x + 1 + clampi(kijk.x, -1, 1) + int(g) + 1, y + 1 + clampi(kijk.y, 0, 2), WIT)
	for kant: int in [-1, 1]: for i in 3: _zet(img, roundi(m.x + kant * 11.0 * s) - 1 + i, roundi(m.y) + 4, Color(Palet.ROZE[2], 0.8))

static func _mond(img: Image, m: Vector2, _s: float, blij: bool) -> void:
	for q in ([[-2, 5], [-1, 6], [0, 6], [1, 6], [2, 5]] if blij else [[-1, 5], [0, 5], [-1, 6], [0, 6]]): _zet(img, roundi(m.x) + q[0], roundi(m.y) + q[1], Color("#5E7A52"))

## De brief die de voorste vasthoudt: een open vel met regeltjes. slaat: 0 het blad staat half, 1 het is om.
static func _brief_open(img: Image, m: Vector2, slaat: int) -> void:
	var x0 := roundi(m.x) - 14
	var y0 := roundi(m.y) - 9
	for i in 29:
		var bol := roundi(sin(i / 14.0 * PI) * 1.4) if i < 14 else roundi(sin((i - 14) / 14.0 * PI) * 1.4)
		for j in 19:
			var rand := i in [0, 28] or j in [0, 18]
			var c: Color = M.LIJN if rand else WIT
			if not rand and i == 14: c = Palet.WITHOUT[3]
			elif not rand and i > 14: c = Palet.WITHOUT[1]
			if not rand and j in [4, 7, 10, 13] and (i in range(3, 12) or i in range(17, 26 if j < 13 else 22)): c = M.INKT
			_zet(img, x0 + i, y0 + j - bol, c)
	for q in [[4, 14], [5, 14], [4, 15], [5, 15]]: _zet(img, x0 + 18 + q[0], y0 + q[1], Palet.ROOD[2])
	if slaat == 0:
		for i in 7: for j in 19: _zet(img, x0 + 14 + i, y0 + j - i - 2, M.LIJN if i == 6 or j in [0, 18] else WIT)
	elif slaat == 1:
		for i in 8: for j in 19: _zet(img, x0 + 14 - i, y0 + j - i / 2 - 2, M.LIJN if i == 7 or j in [0, 18] else WIT)

## Een brief als dakje boven de krop.
static func _hoedje(img: Image, m: Vector2, s: float, i: int) -> void:
	var half := int(17.0 * s)
	for x in range(-half, half + 1):
		var y := roundi(absf(x) * 0.42) - 9
		for j in 8:
			var rand := j in [0, 7] or absi(x) == half
			var c: Color = M.LIJN if rand else (WIT if x >= 0 else Palet.WITHOUT[1])
			if not rand and j in [2, 4] and absi(x) in range(4, half - 3): c = M.INKT
			if not rand and i == 1: c = c.lerp(Palet.BLAUW[1], 0.4)
			_zet(img, roundi(m.x) + x, roundi(m.y) + y + j, c)

# ------------------------------------------------------------------ de regenton

## Tot de rand vol. 0, 1 het water wiegt (een druppel valt), 2 een vis kijkt over de rand, 3 hij knippert.
static func ton(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var h: Array = Palet.HOUT
	for y in 18:
		var r := 6.6 + sin(PI * y / 17.0) * 1.6
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > r + 0.1 or (d < r - 1.7 and y != 17): continue
				var c: Color = h[3 if (x - z + 40) % 4 else 4]
				if d < r - 1.2: c = Palet.WATER[2 if posmod(int(d * 0.8 + 0.3) + k, 3) else 1]
				elif y in [4, 13]: c = Palet.STEEN[3]
				elif y == 17: c = h[1]
				if d >= r - 1.2 and x + z < 2 and y < 7 and Ruis.vlek(x + 30, y * 2, 4.0, 5) > 0.5: c = Palet.MOS[3]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, 1, 6, 8, 1, 2, 2, Palet.GEEL[3])
	Vorm.bx(v, 0, 8, 8, 3, 1, 1, Palet.GEEL[2])
	for q in [[7, 3], [5, 6], [-2, 8]]: Vorm.bx(v, q[0], 12 - (q[0] + k) % 3, q[1] - int(q[0] == 7), 1, 5, 1, Palet.WATER[1])       # het loopt over
	if k >= 2:
		var vis := [Palet.HERFST[1], Palet.HERFST[2], Palet.HERFST[3]]
		Vorm.ell(v, 2.0, 20.0, 1.0, 4.2, 4.0, 3.2, vis[1], {"ymin": 18})
		Vorm.ell(v, 2.0, 21.5, 1.0, 3.6, 2.6, 2.6, vis[0], {"ymin": 21})
		Vorm.bx(v, 1, 24, 0, 3, 2, 1, vis[2])
		for q in [[6, 20, -1], [6, 20, 2]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2 - int(k == 3), 1, OOG)
		Vorm.bx(v, 6, 18, 0, 1, 1, 2, Palet.ROZE[4])
		for q in [-3, 4]: Vorm.bx(v, 3, 18, q, 3, 1, 2, vis[2])
	return v

# ------------------------------------------------------------------ de rank met tomaten

const RANK := [[177, 192], [180, 168], [170, 146], [176, 122], [166, 98], [150, 80], [138, 60], [144, 38], [136, 16], [140, -8]]
const TOMAAT := [[187, 137, 6], [159, 119, 6], [180, 100, 7], [137, 88, 6], [156, 62, 7], [124, 68, 6], [158, 34, 6]]

static func _kromme(punten: Array) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var q := Vector2(punten[i][0], punten[i][1])
		var voor := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var na := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(q, (voor - na) / 5.0, (na - voor) / 5.0)
	return Array(c.tessellate(5, 3.0))

static func _stengel(img: Image, punten: Array, dik: float, schuif := Vector2.ZERO) -> void:
	var pt := _kromme(punten).map(func(q): return q + schuif)
	Glas.lijn(pt, dik + 1.8, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, Color("#3F7160")))
	Glas.lijn(pt, dik, func(x: int, y: int, d: float) -> void: _zet(img, x, y, Color("#A9D07A") if d < -0.15 else (Color("#84B974") if d < 0.5 else Color("#68A06C"))))

## De dikke stengel door het gat in het dak naar buiten; de tomaten zijn een los ding.
static func rank(_p := {}) -> Art.Plaat:
	var img := _vel(270, 210)
	for q in TOMAAT:                                                       # een steeltje van elke tomaat naar de stengel
		var best := Vector2(999, 999)
		for r: Vector2 in _kromme(RANK): if r.distance_to(Vector2(q[0], q[1] - 12)) < best.distance_to(Vector2(q[0], q[1] - 12)): best = r
		_stengel(img, [[best.x, best.y], [(best.x + q[0]) / 2.0, q[1] - 12], [q[0], q[1] - 5]], 1.0)
	_stengel(img, RANK, 4.6)
	var i := 0
	for q in [[178, 176, 20, -4], [175, 154, -20, -10], [172, 134, 22, -14], [174, 116, -22, 6], [170, 104, 24, -4], [156, 86, -8, -20], [146, 74, 26, 2], [139, 56, -26, -6], [144, 42, 22, 10], [140, 26, -24, 4], [137, 14, 22, -4]]:
		blad(img, Vector2(q[0], q[1]), Vector2(q[0] + q[2], q[1] + q[3]), 3.0 * signf(q[2]), 6.5, VERS if i % 2 else DIEP, "rafel", 0.0, i)
		i += 1
	return Art.Plaat.new(img, -135, -160)

static func _tomaat(img: Image, x: int, y: int, r: int, aan: bool) -> void:
	var rood := [Color("#F7A08C"), Color("#EA7A68"), Color("#D95F57"), Color("#B94E52")]
	if aan: rood = [Palet.LICHT, Palet.LICHT_D, Palet.VUUR, Palet.VUUR]
	for j in range(-r, r + 1):
		for i in range(-r - 1, r + 2):
			var d := Vector2(i / (r + 0.8), j / (r + 0.1)).length()
			if d > 1.0: continue
			var t := 0.45 - i * 0.05 + j * 0.055
			var c: Color = rood[clampi(int(t * 4.0), 0, 3)]
			if d > 0.86: c = Color("#8E4149") if not aan else Color("#D9764F")
			_zet(img, x + i, y + j, c)
	for q in [[2, -3], [3, -3], [3, -2]]: _zet(img, x + q[0], y + q[1], WIT if not aan else Palet.LICHT)
	for q in [[0, -r - 1], [0, -r], [-1, -r], [1, -r], [-2, -r + 1], [2, -r + 1], [0, -r + 1], [-3, -r + 1], [3, -r + 1]]: _zet(img, x + q[0], y + q[1], Color("#5A947A") if not aan else Color("#8FB067"))

## De tomaten aan de rank. 0 stil, 1 ze zwaaien, 2 tot 8 er laat er een los: hij valt, stuit twee keer op het pad en ligt stil met oogjes. aan: het zijn lampjes.
const VAL := [[159, 119], [159, 160], [158, 216], [156, 262], [151, 236], [147, 268], [145, 256], [142, 270]]
static func tomaten(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var aan: bool = p.get("aan", false)
	var img := _vel(100, 170 if k < 2 else 284)
	for i in TOMAAT.size():
		if k >= 2 and i == 1: continue
		var q: Array = TOMAAT[i]
		var x: int = q[0] - 105 + ((1 if i % 2 else -1) if k == 1 else 0)
		if aan:
			for j in range(-15, 16): for a in range(-15, 16):
				var d := Vector2(a, j).length()
				if d < 14.5 and (d < 10 or (a + j) % 2 == 0): _zet(img, x + a, q[1] + j, Color(Palet.LICHT_D, 0.30 if d < 10 else 0.22))
		_tomaat(img, x, q[1], q[2], aan)
	if k >= 2:
		var q: Array = VAL[k - 1]
		var x: int = q[0] - 105
		if k in [4, 6]: for i in range(-10, 11): if absi(i) > 6: _zet(img, x + i, q[1] + 6 - absi(i) % 2, WIT)          # stof
		_tomaat(img, x, q[1], 6, false)
		if k >= 5: for s: int in [-2, 2]: for j in 2: _zet(img, x + s, q[1] + j, OOG)
		if k == 8: for i in [-1, 0, 1]: _zet(img, x + i, q[1] + 3, OOG)
	return Art.Plaat.new(img, 105 - 135, -160)

# ------------------------------------------------------------------ het dak: opgetild

## De bossen blad die door het gat naar buiten bollen.
static func dakblad(_p := {}) -> Art.Plaat:
	var img := _vel(270, 100)
	_bos(img, Vector2(128, 62), [[-66, -4, -10, 13, "gat", 2], [64, -8, 10, 13, "scheur", 1], [-52, -30, -8, 13, "scheur", 1], [54, -34, 8, 13, "gat", 2], [-24, -48, -6, 13, "scheur", 0], [30, -50, 6, 12, "scheur", 0], [-36, 12, -8, 11, "gat", 0], [44, 12, 8, 11, "gat", 1], [-6, -44, -4, 11, "gat", 2]])
	return Art.Plaat.new(img, -135, -92)

## De losse ruiten en de kroon, boven op het blad. 0 stil, 1 ze wippen.
static func dak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(170, 74)
	_ruit(img, [[4, 30], [40, 14], [52, 30], [14, 47]], -2 * k)
	_ruit(img, [[108, 12], [142, 20], [150, 40], [114, 33]], -3 * (k % 2))
	_kroon(img, Vector2(76 , 13 - k), -0.22 + 0.10 * k)
	return Art.Plaat.new(img, 60 - 135, 2 - 160)

static func _ruit(img: Image, punten: Array, dy: int) -> void:
	var pv := PackedVector2Array()
	for q in punten: pv.append(Vector2(q[0], q[1] + dy))
	for y in img.get_height(): for x in img.get_width():
		if Geometry2D.is_point_in_polygon(Vector2(x, y), pv):
			var s := posmod(x + y, 17)
			_zet(img, x, y, Color("#F4FCFD", 0.86) if s < 5 or s == 7 else Color("#C9E9EE", 0.66))
	var rond := Array(pv)
	rond.append(pv[0])
	for lijn: Array in [rond, [(pv[0] + pv[1]) / 2.0, (pv[2] + pv[3]) / 2.0]]:
		Glas.lijn(lijn, 4.0, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, IJZER[5]))
		Glas.lijn(lijn, 2.4, func(x: int, y: int, d: float) -> void: _zet(img, x, y, IJZER[1 if d < 0.2 else 2]))

static func _kroon(img: Image, m: Vector2, hoek_: float) -> void:
	for y in range(-14, 15):
		for x in range(-20, 21):
			var q := Vector2(x, y).rotated(-hoek_)
			var c = null
			var d := Vector2(q.x / 15.0, (q.y - 5) / 4.4).length()
			if d < 1.0: c = IJZER[1 if q.y < 4 else 3]
			elif d < 1.16: c = IJZER[5]
			var e := (q - Vector2(0, -4)).length()
			if e < 5.0: c = Palet.GEEL[1 if q.x > 0 and q.y < -4 else 3] if e < 4.0 else Palet.GEEL[5]
			if c != null: _zet(img, int(m.x) + x, int(m.y) + y, c)

# ------------------------------------------------------------------ het tentje van Knol, in de rank

const TIL := 12
## Groen met wit, opgetild door een dikke rank. 0 stil, 1 de rits, 2 een slak met een slaapmuts kijkt eruit, 3 hij legt een voelspriet voor zijn mond.
static func tent(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var groen := [Color("#A9D07A"), Color("#84B974"), Color("#68A06C")]
	# de rank: twee lussen onder de tent, en een krul die over de nok komt
	var vorige := Vector3(13, 1, 4)
	for i in range(1, 34):                                             # een dikke veer van rank, waar de tent op ligt
		var h: float = 0.3 + i * 0.40
		var q := Vector3(cos(h) * 8.6, 1.0 + i * 0.30, sin(h) * 9.4)
		Vorm.tak(v, vorige, q, 1.7, groen[1])
		vorige = q
	for q in v:
		if posmod(int(q["x"]) + int(q["z"]) * 2, 9) == 0: q["k"] = groen[2]
	for q in [[11, 2, 12], [-11, 4, 9], [12, 6, -4], [-4, 3, 13]]:                 # blaadjes eraan
		for b in [[0, 0, 0], [1, 0, 0], [0, 0, 1], [1, 0, 1], [2, 1, 1], [1, 1, 2], [2, 1, 2], [3, 1, 2], [2, 1, 3], [3, 1, 3], [4, 0, 4]]: Vorm.bx(v, q[0] + b[0] - 2, q[1] + b[1], q[2] + b[2] - 2, 1, 1, 1, groen[0])
	var w := v.size()
	var g := [Color("#A5D793"), Color("#8AC688"), Color("#6FAE7C"), Color("#578E6B")]
	var lang := 11
	for y in 20:
		var half := roundi((19 - y) * 0.60) + 1
		for z in range(-lang, lang + 1):
			var streep := posmod(z + 13, 9) < 5
			for x in [-half - 1, half]:
				var c: Color = g[1] if streep else Palet.WITHOUT[0]
				if y < 2: c = g[2] if streep else Palet.WITHOUT[1]
				Vorm.bx(v, x, y + TIL, z, 2, 1, 1, c)
		if y == 19: Vorm.bx(v, -1, 19 + TIL, -lang, 3, 1, lang * 2 + 1, g[0])
		if y == 0: Vorm.bx(v, -half, TIL, -lang, half * 2, 1, lang * 2, g[2])
		var gat := int((17 - y) * 0.44) + (1 if y < 17 else 0) - int(k == 1)
		for x in range(-half + 1, half):
			if absi(x) < gat: Vorm.bx(v, x, y + TIL, lang - 6, 1, 1, 1, Color("#6F8468") if y > 2 else Palet.GEEL[2])
			else: Vorm.bx(v, x, y + TIL, lang, 1, 1, 1, g[3] if x == 0 else g[0])
			if absi(x) == gat and y < 16 and gat > 0: Vorm.bx(v, x, y + TIL, lang + 1, 1, 1, 1, Palet.GEEL[1])
	for z in [-lang - 1, lang + 1]: Vorm.bx(v, 0, 18 + TIL, z, 1, 4, 1, Palet.HOUT[3])
	Vorm.bx(v, 0, 22 + TIL, lang + 1, 1, 1, 1, Palet.GEEL[2])
	# een rank kruipt over het dak naar voren, met een krul en grote bladeren
	for i in range(0, 25):
		var t := i / 24.0
		var y := roundi(TIL + 2 + 17.0 * t)
		var half := roundi((19 - (y - TIL)) * 0.60) + 1
		var z := roundi(-9.0 + 15.0 * t + sin(t * 9.0) * 2.0)
		Vorm.bx(v, half + 1, y, z, 2, 2, 2, groen[1])
		if i % 6 == 3:
			for b in 5: for c in range(-(2 - absi(b - 2)), 3 - absi(b - 2)): Vorm.bx(v, half + 3, y - 2 + b, z + 1 + c + b / 2, 1, 1, 1, groen[0] if c else Color("#DDEEA0"))
	# het laddertje
	for s: int in [-3, 2]: Vorm.tak(v, Vector3(s, 0, lang + 7), Vector3(s, TIL + 1, lang + 2), 0.2, Palet.HOUT[2])
	for i in 5: Vorm.bx(v, -3, 1 + i * 3, lang + 7 - i * 1.3, 6, 1, 1, Palet.HOUT[0])
	if k >= 2: _slak(v, 0, TIL, lang - 1, true, k == 3)
	if w < 0: return []
	return v

## Een slakje dat naar links voor (+z) kijkt. muts: met een slaapmuts.
static func _slak(v: Array, x: int, y: int, z: int, muts: bool, wijst := false) -> void:
	var van := v.size()
	Vorm.ell(v, x, y + 1.2, z + 1, 2.2, 1.6, 5.0, SLAK[1], {"ymin": y})
	Vorm.ell(v, x, y + 4.6, z - 1.5, 2.4, 3.6, 3.6, HUIS[1])
	for i in range(van, v.size()):
		var q: Dictionary = v[i]
		if q["k"] == HUIS[1] and int(Vector2(q["z"] - z + 1.5, q["y"] - y - 4.6).length() * 1.1 + 0.4) % 2 == 0: q["k"] = HUIS[0]
	Vorm.ell(v, x, y + 4.0, z + 5.0, 1.9, 2.7, 1.9, SLAK[0])
	for s: int in [-1, 1]:
		Vorm.bx(v, x + s, y + 6, z + 6, 1, 2 + int(wijst and s == 1), 1, SLAK[1])
		Vorm.bx(v, x + s, y + 5, z + 7, 1, 1, 1, OOG)
	if muts:
		Vorm.bx(v, x - 2, y + 7, z + 3, 5, 1, 4, Palet.GEEL[1])
		Vorm.bx(v, x - 1, y + 8, z + 3, 3, 2, 3, Palet.BLAUW[2])
		Vorm.bx(v, x, y + 10, z + 3, 2, 1, 2, Palet.BLAUW[1])
		Vorm.bx(v, x + 2, y + 9, z + 3, 2, 2, 2, Palet.BLAUW[2])
		Vorm.bx(v, x + 4, y + 7, z + 3, 2, 2, 2, Palet.GEEL[2])

# ------------------------------------------------------------------ gieter, pepers

## De gele gieter aan zijn haak. 0 stil, 1 en 2 hij zwaait.
static func gieter(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(40, 36)
	var g: Array = Palet.GEEL
	t.st([[19, 1], [19, 6], [22, 8]], 1.6, Palet.HOUT[5], {"lijn": false})
	t.schuif = Vector2([0, -1, 1][k], 0)
	t.ring(20, 15, 8, 8, 2.4, g, {"van": 180, "tot": 360, "toon": 3})
	t.st([[12, 26], [5, 18], [4, 16]], 3.4, g, {"toon": 3})
	t.ov(4, 15, 3.2, 4.2, g, {"hoek": -30, "toon": 2})
	t.ov(27, 23, 6.5, 6.5, g, {"toon": 3})
	t.ov(27, 23, 3.6, 3.6, Color("#B9DCB8"), {"glad": true, "lijn": false})
	t.bk(12, 15, 27, 31, g, {"rond": 3})
	t.bk(12, 15, 27, 18, g, {"rond": 1, "toon": 1})
	t.ov(19, 24, 2.4, 2.4, Palet.ROOD, {"toon": 1, "lijn": false})
	return Art.Plaat.new(t.klaar(), -19, -1)

## Een struikje met rode pepers. 0, 1 de bij zweeft ervoor, 2 de struik schudt, 3 de bij ruikt, 4 ze wordt rood en houdt haar adem in, 5 tsjoe: ze vliegt achteruit weg.
const PEPER := [[-13, -14], [-5, -22], [5, -26], [12, -17], [-9, -30], [2, -14], [15, -28], [-17, -23]]
static func pepers(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(76, 62)
	var o := Vector2(34 + int(k == 2), 56)
	for y in range(-5, 6): for x in range(-19, 18): if Vector2(x / 18.0, y / 5.0).length() < 1.0: _zet(img, 32 + x, 56 + y, Color(0.12, 0.25, 0.30, 0.30))
	Glas.lijn([o, o + Vector2(0, -14)], 3.0, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, Palet.HOUT[4]))
	for i in 14:
		var h := PI + PI * (i + 0.5) / 14.0
		var r := 24.0 if i % 2 else 17.0
		blad(img, o + Vector2(cos(h) * 4, -13 + sin(h) * 3), o + Vector2(cos(h) * r * 0.92, -14 + sin(h) * r), 2.0 if i > 6 else -2.0, 5.0, DIEP if i % 2 else BLAUWIG, "", 0.0, i)
	for i in PEPER.size():
		var q := o + Vector2(PEPER[i][0], PEPER[i][1])
		for j in 9:                                                          # een peper: krom, met een groen steeltje
			var w := 2 if j < 6 else 1
			for a in range(-w, w + 1):
				var c: Color = Palet.ROOD[2] if a < w else Palet.ROOD[0]
				if a == -w: c = Palet.ROOD[4]
				if j == 8: c = Palet.ROOD[4]
				_zet(img, roundi(q.x) + a + j / 4, roundi(q.y) + j, c)
		for a in [-1, 0, 1]: _zet(img, roundi(q.x) + a, roundi(q.y) - 1, Palet.LOOF[1])
		_zet(img, roundi(q.x), roundi(q.y) - 2, Palet.LOOF[1])
	var bij: Vector2 = [Vector2(20, 11), Vector2(22, 8), Vector2(21, 8), Vector2(31, 20), Vector2(32, 19), Vector2(10, 7)][k]
	_bij(img, bij, k)
	if k == 5: for i in 9: _zet(img, 29 - i * 2 + (i % 3) * 2, 19 - i + (i % 2) * 4, WIT)
	return Art.Plaat.new(img, -32, -56)

static func _bij(img: Image, m: Vector2, k: int) -> void:
	var g := Palet.GEEL[2] if k != 4 else Palet.ROOD[1]
	for y in range(-3, 4): for x in range(-5, 6):
		var d := Vector2(x / 5.0, y / 3.4).length()
		if d > 1.0: continue
		_zet(img, int(m.x) + x, int(m.y) + y, OOG if d > 0.80 or x in [1, 2] else (Color("#7A5B45") if x == 4 else g))
	_zet(img, int(m.x) - 3, int(m.y) - 1, OOG)
	_zet(img, int(m.x) - 3, int(m.y), OOG)
	for w in [[0, -4], [1, -5], [2, -5], [1, -4], [2, -4], [3, -4], [3, -5]] if k % 2 == 0 else [[0, -4], [1, -4], [-1, -5], [0, -5], [2, -4], [-1, -6], [0, -6]]: _zet(img, int(m.x) + w[0], int(m.y) + w[1], Color("#E8F6FA"))

# ------------------------------------------------------------------ het bord met sop, het vuur

## Het bord van Knol: een plank op een dikke paal, een lege plek waar de e zat, een krasje op de paal. Eronder een rond hoopje; hoed: daarop ligt een strohoed met een sluier.
static func bordvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -1, 2, 23, 3, Palet.HOUT[4])
	Vorm.bx(v, 0, 23, -1, 2, 1, 3, Palet.HOUT[2])
	Vorm.bx(v, 2, 10, -8, 1, 12, 17, Palet.HOUT[1])
	Vorm.bx(v, 1, 11, -7, 1, 10, 15, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 21, 21, -8, 8, Palet.HOUT[0])
	Vorm.verf(v, 2, 2, 10, 10, -8, 8, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 15, 15, -8, 8, Palet.HOUT[2])
	for q in [[20, -7], [20, 7], [11, -7], [11, 7]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], Palet.HOUT[5])
	Vorm.ell(v, 2.6, 23.4, -5, 1.0, 1.6, 1.4, Palet.HERFST[2], {"e": 2.0})
	Vorm.bx(v, 2, 25, -5, 1, 2, 1, Palet.LOOF[3])
	return v

static func soepbord(p := {}) -> Art.Plaat:
	var img := _vel(64, 76)
	var o := Vector2i(32, 66)
	M.streepjes(img, o, [[19, [[7.0, 5.5], [0.4, 2.0], [-2.6, 3.0]]], [14, [[7.0, 2.5], [3.4, 1.5]]]], 3.0, p.get("glans", 0))
	for i in 4: for dy in 4: _zet(img, roundi((3.0 - (1.0 - i / 2.0)) * 2.0) + o.x, roundi(3.0 + 1.0 - i / 2.0 - 28.0) + dy + o.y, Palet.HOUT[0])          # hier hoort de e
	M.streepjes(img, o, [[14, [[-1.4, 1.5]]]], 3.0, p.get("glans", 0))
	M.krasje(img, o.x + 3, o.y - 9)
	var lijst: Array = [[Art.bak(bordvorm()), 0, 0], [Art.Plaat.new(img, -o.x, -o.y), 0, 0], [Art.bak(M.hoop_dicht()), 13, 5]]
	if p.get("hoed", false): lijst.append([_hoed(), 14, 1])
	return M.M.samen(lijst)

## De strohoed met een sluier van tule: dezelfde als in de moestuin van dit verhaal.
static func _hoed() -> Art.Plaat:
	var kl := {"g": Palet.GEEL[1], "G": Palet.GEEL[2], "h": Palet.GEEL[4], "r": Palet.HOUT[5], "e": Palet.HOUT[5], "t": Color(1, 1, 1, 0.62), "T": Color(0.86, 0.85, 0.93, 0.75)}
	return Teken.vel(["........eeeeee........", "......eegggGGGee......", ".....eggggGGGGhhe.....", ".....egggGGGGGhhe.....", ".....errrrrrrrrre.....", "..eeeeGGrrrrrrhheeee..", ".eggggggGGGGGGGGGhhhe.", "eggggggGGGGGGGGGGhhhhe", ".eeGGGGGGGGGGhhhhhhee.", "...teeeeeeeeeeeeeeT...", "...tTtTtTtTtTtTtTtT...", "..tTtTtTtTtTtTtTtTtT..", "..TtTtTtTtTtTtTtTtTt..", ".tTtT.tTtTtTtT.tTtTtT.", ".Tt....TtTtTt....TtTt."], kl, -11, -15)

static func kookvuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = vuurvorm()
	for i in 9:
		var h: int = 3 + (i * 3 + k * 2) % 4
		var q: Array = [[-2, 1], [0, -1], [2, 1], [1, 2], [-1, -2], [3, 3], [2, 3], [3, 1], [0, 3]][i]
		Vorm.bx(v, q[0], 2, q[1], 1, h, 1, Palet.VUUR)
		Vorm.bx(v, q[0], 2, q[1], 1, maxi(1, h - 3), 1, Palet.LICHT)
		Vorm.bx(v, q[0], 1 + h, q[1], 1, 1, 1, Palet.LICHT_D)
	var pl: Art.Plaat = M.ruim(Art.bak(v), 0, 12, 0, 0)
	M.damp(pl.img, -pl.dx - 2, -pl.dy - 33, k, 20)
	return pl

static func vuurvorm(_p := {}) -> Array:
	var v: Array = []
	for a in 9:
		var h := TAU * a / 9.0
		Vorm.ell(v, cos(h) * 5.6, 0.6, sin(h) * 5.6, 1.7, 1.5, 1.7, [Palet.STEEN[3], Palet.ROTS[2], Palet.STEEN[2]][a % 3], {"e": 2.4, "ymin": 0})
	for q in [[-3, 0, 3, 1], [0, -3, 1, 3], [-2, 2, 2, -2]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 2, q[3]), 0.6, Palet.HOUT[4])
	for q in [[-6, 4], [4, -6], [6, 5]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(q[0] * 0.55, 10, q[1] * 0.55), 0.0, Palet.HOUT[4])
	M.panvorm(v, 9)
	return v

## Het schuim dat overkookt: een berg in de pan, slierten langs de keien, een plasje op het mos en losse bellen. 3 beeldjes.
static func sop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _vel(84, 88)
	var o := Vector2(32, 58)
	var bol := func(x: float, y: float, r: float) -> void:
		for a in range(-ceili(r), ceili(r) + 1):
			for c in range(-ceili(r), ceili(r) + 1):
				var d := Vector2(a, c).length()
				if d <= r + 0.2: _zet(img, roundi(x) + a, roundi(y) + c, Palet.LILA[1] if d > r - 0.9 and c > -r * 0.2 else (Color.WHITE if c < r * 0.2 else Palet.BLAUW[0]))
	for i in 24:
		var t := i / 23.0
		for s in 3: bol.call(o.x - 12 + t * 46.0 + (Ruis.punt(i, s, 6) - 0.5) * 4.0, o.y + 5 + t * 13.0 + (s - 1) * 4.0 * sin(PI * (0.2 + t * 0.75)), 2.2 + Ruis.punt(i, s, 4) * 2.2 + 0.7 * sin(k * 2.1 + i * 1.3 + s))
	for i in 7: bol.call(o.x - 14 + i * 4.6, o.y - 31.0 - (3.0 if i in [2, 3, 4] else 0.0) - ((i + k) % 3), 4.4)
	for i in 6: bol.call(o.x - 11 + i * 4.4, o.y - 27.0 + ((i + k) % 2), 4.4)
	for i in 8: bol.call(o.x - 15 + i * 4.3, o.y - 22.0 + sin(i / 7.0 * PI) * 4.0, 3.6)
	for s in [[-12, 13], [-3, 24], [5, 10], [12, 20]]: for i in range(0, s[1], 3): bol.call(o.x + s[0] + sin(i * 0.5 + k), o.y - 20.0 + i, 3.0 - i * 0.03)
	for i in 5:
		var x := 10 + i * 14 + (k * 3 + i) % 4
		var y := 16 + (i * 13) % 22 - k * 4 + (14 if i > 2 else 0)
		for q in [[1, 0], [2, 0], [0, 1], [3, 1], [0, 2], [3, 2], [1, 3], [2, 3]]: _zet(img, x + q[0], y + q[1], Palet.BLAUW[1] if q[1] else Color.WHITE)
		_zet(img, x + 1, y + 1, Color.WHITE)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## Het bordje van Knol in de aarde: een plankje met een krop sla erop getekend.
static func tuinbord(_p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 34)
	t.bk(15, 16, 19, 32, Palet.HOUT, {"toon": 4})
	t.bk(2, 4, 32, 21, Palet.HOUT, {"rond": 3, "toon": 1})
	t.ov(9, 12, 5, 4.6, Palet.LOOF, {"toon": 2})
	t.ov(9, 12, 2.4, 2.4, Palet.WILG, {"toon": 0, "lijn": false})
	for q in [[17, 9, 28], [17, 12, 26], [17, 15, 28]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.2, Palet.HOUT[5], {"lijn": false})
	return Art.Plaat.new(t.klaar(), -17, -32)

# ------------------------------------------------------------------ op de grond

## De wol, over het pad van de achterdeur naar de voordeur.
static func woldraad(_p := {}) -> Art.Plaat:
	var img := _vel(270, 110)
	M.wol(img, [[250, 26], [232, 34], [212, 52], [184, 74], [150, 84], [118, 78], [84, 70], [54, 58], [30, 54], [-6, 58]], 1.4, 3)
	return Art.Plaat.new(img, -135, 170 - 160)

## Een plas op het pad, met kringen. 3 beeldjes.
static func plas(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(66, 28)
	for y in 28: for x in 66:
		var d := Vector2((x - 33) / 30.0, (y - 14) / 11.0).length() + (Ruis.vlek(x, y * 2, 9.0, 4) - 0.5) * 0.28
		if d > 1.0: continue
		var c: Color = Palet.WATER[4]
		if d > 0.90: c = Palet.WATER[6]
		elif y < 11 and d > 0.45: c = Palet.WATER[3]
		if absf(x - 30 - y * 0.3) < 4.5 - absf(y - 14) * 0.4 and (y + k) % 3 < 2: c = Palet.LICHT_D          # de tomaten spiegelen erin
		for q in [[22, 11, 0], [44, 16, 1], [34, 19, 2]]:
			var r := Vector2(x - q[0], (y - q[1]) * 2.0).length()
			if absf(r - 2.0 - ((k + q[2]) % 3) * 4.0) < 0.8: c = Palet.WATER[1]
		_zet(img, x, y, c)
	return Art.Plaat.new(img, -33, -14)

# ------------------------------------------------------------------ regen, druppels, glans

## Buiten regent het, langs het glas. 4 beeldjes.
static func regen_buiten(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(270, 190)
	for i in 74:
		var x := Ruis.heel(i, 1, 41) % 270
		var y := (Ruis.heel(i, 2, 41) + k * 12) % 48
		for r in 4:
			var yy := y + r * 48
			if yy > Glas.vloer_y(x) - 22: continue
			for j in 7: _zet(img, x - j / 3, yy + j, Color("#EAF4FF", 0.75))
	return Art.Plaat.new(img, -135, -160)

## Door het gat in het dak regent het naar binnen, op het pad. 4 beeldjes.
const GAT := Vector2(135, 262)
static func regen_binnen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(110, 236)
	for i in 30:
		var x := 8 + Ruis.heel(i, 3, 17) % 94
		var eind := 218 + int((Ruis.punt(i, 5, 17) - 0.5) * 26.0 * sqrt(maxf(0.0, 1.0 - pow((x - 55) / 50.0, 2))))
		var y := (Ruis.heel(i, 4, 17) + k * 16) % 64
		for r in 4:
			var yy := y + r * 64 - 10
			for j in 9: if yy + j < eind and yy + j > 8: _zet(img, x, yy + j, Color("#F2FAFF", 0.85) if j > 2 else Color("#CFE4F6", 0.6))
		if (i + k) % 4 < 2:                                                    # opspattend water
			for q in ([[-2, -1], [2, -1], [0, -2]] if (i + k) % 4 == 0 else [[-4, -2], [4, -2], [-3, 0], [3, 0]]): _zet(img, x + q[0], eind + q[1], WIT)
	return Art.Plaat.new(img, -55, -222)

## Druppels op het glas die glinsteren, en een die omlaag loopt. 4 beeldjes.
static func druppels(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(270, 190)
	for i in 44:
		var x := 32 + Ruis.heel(i, 1, 9) % 206
		var y0 := int(Glas.dak_y(x))
		var y := y0 + 10 + Ruis.heel(i, 2, 9) % maxi(8, int(Glas.vloer_y(x)) - y0 - 34)
		var loopt := i % 7 == 0
		if loopt: y += k * 3
		for q in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: _zet(img, x + q[0], y + q[1], Color("#F4FCFF", 0.85) if q[1] < 2 else Color("#8FC5CF", 0.85))
		if loopt: for j in 7: _zet(img, x, y - 2 - j, Color("#F4FCFF", 0.5))
		if (i + k) % 9 == 0: for q in [[-2, 0], [3, 0], [0, -2], [0, 4], [-1, 0], [2, 0], [0, -1]]: _zet(img, x + q[0], y + q[1], WIT)
	return Art.Plaat.new(img, -135, -160)

## De ochtend erna: overal een glinstering op het natte blad. 4 beeldjes.
static func glim(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(270, 330)
	for i in 34:
		var x := 8 + Ruis.heel(i, 1, 23) % 254
		var y := 20 + Ruis.heel(i, 2, 23) % 300
		var f := (i + k) % 4
		if f == 3: continue
		_zet(img, x, y, WIT)
		if f == 0: continue
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: _zet(img, x + q[0], y + q[1], WIT)
		if f == 2: for q in [[2, 0], [-2, 0], [0, 2], [0, -2], [3, 0], [-3, 0], [0, 3], [0, -3]]: _zet(img, x + q[0], y + q[1], Color("#EAF9FF", 0.9))
	return Art.Plaat.new(img, -135, -160)

# ------------------------------------------------------------------ achter het glas

static func _glans(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			var s := posmod(x * 2 + y, 64)
			img.set_pixel(x, y, c.lerp(Color.WHITE, 0.34) if s < 9 or s in [13, 14, 15] else c.lerp(Color("#DCEFF4"), 0.10))

## De stroman, buiten met zijn handen tegen het glas. 0, 1 hij kijkt, 2 hij praat, 3 er waait een brief op zijn neus, 4 hij gluurt eronderuit.
static func stroman(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(40, 62)
	var st: Array = Palet.GEEL
	t.bk(18, 52, 22, 62, Palet.HOUT, {"toon": 4})
	for s: int in [-1, 1]:
		var hx: float = 20 + s * 15.0
		t.st([[20 + s * 7, 41], [hx, 36]], 6, Palet.BLAUW, {"toon": 2})
		for i in 4: t.st([[hx, 33], [hx + (i - 1.5) * 2.0, 26 + absf(i - 1.5)]], 1.7, st, {"toon": 1 + i % 2, "lijn": i == 0})
		t.ov(hx, 32, 3.0, 2.6, st, {"toon": 2, "lijn": false})
	t.vh([[12, 37], [28, 37], [32, 55], [8, 55]], Palet.BLAUW, {"toon": 2})
	t.bk(24, 46, 29, 51, Palet.GEEL, {"toon": 2, "lijn": false})
	t.ov(20, 25, 9.8, 10.2, Palet.ZAND, {"toon": 1})
	t.bk(12, 34, 28, 38, Palet.ROOD, {"rond": 1.5, "toon": 1})
	t.bk(22, 37, 26, 45, Palet.ROOD, {"toon": 1})
	for x in [16, 24]: t.bk(x - 1, 23, x + 1, 26.5, OOG, {"lijn": false, "glad": true})
	for x in [13.5, 26.5]: t.ov(x, 28.5, 1.8, 1.2, Palet.ROZE[1], {"lijn": false, "glad": true})
	if k == 2: t.ov(20, 30.5, 2.4, 1.9, Color("#7A4A4E"), {"lijn": false, "glad": true})
	else: t.st([[16.5, 29.5], [18.5, 31], [21.5, 31], [23.5, 29.5]], 1.2, Palet.HOUT[5], {"lijn": false})
	t.ov(20, 17, 14.5, 4.2, st, {"toon": 2})
	t.bk(12, 7, 28, 17, st, {"rond": 5, "toon": 1})
	t.bk(12, 13, 28, 16, Palet.ROZE, {"toon": 2, "lijn": false})
	t.bk(18, 11, 21, 17, Palet.LOOF, {"toon": 3, "lijn": false})
	var img := t.klaar()
	if k in [3, 4]:
		var y0 := 19 if k == 3 else 25
		for j in 13: for i in 19:
			var rand := i in [0, 18] or j in [0, 12]
			_zet(img, 11 + i, y0 + j + (i / 9 if k == 3 else -i / 9), M.LIJN if rand or absi(absi(i - 9) - (9 - j)) == 0 and j < 9 else WIT)
		for q in [[8, 6], [9, 6], [8, 7], [9, 7], [10, 7]]: _zet(img, 11 + q[0], y0 + q[1], Palet.ROOD[2])
	if k == 1: for s in [14, 26]: for d in [[0, 0], [1, 0], [0, 1], [1, 1]]: _zet(img, s + d[0], 23 + d[1], WIT)
	_glans(img)
	return Art.Plaat.new(img, -20, -61)

## Het boompje buiten, in bloei: de bloesem krijgt in het spel de kleur die het kind koos.
static func boom(_p := {}) -> Array:
	var v: Array = []
	for y in 18: Vorm.cil(v, 0, y, 0, 2.2 - y * 0.04, 1, Palet.HOUT[5 if y % 5 else 4])
	for q in [[7, 24, -2], [-7, 25, 2], [2, 29, 6]]: Vorm.tak(v, Vector3(0, 13, 0), Vector3(q[0], q[1], q[2]), 0.8, Palet.HOUT[5])
	var bol := [[-5, 24, 2, 7.0, 5.8], [6, 25, -3, 7.0, 5.8], [1, 26, 6, 6.6, 5.4], [0, 31, -1, 7.4, 6.6]]
	for i in bol.size(): Vorm.loof(v, bol[i][0], bol[i][1], bol[i][2], bol[i][3], bol[i][4], bol[i][3], Palet.BLOESEM.slice(0, 5), {"zaad": 5 + i, "dun": 0.2})
	return v

static func molen(_p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 36)
	t.vh([[13, 34], [21, 34], [19.5, 15], [14.5, 15]], Palet.WITHOUT, {"toon": 2})
	t.ov(17, 14.5, 3.8, 3.6, Palet.DAKPAN, {"toon": 2})
	t.bk(15.5, 29, 18.5, 34, Palet.MINT, {"toon": 4, "lijn": false})
	for i in 4:
		var h := 0.5 + i * PI / 2.0
		var e := Vector2(17, 15) + Vector2(cos(h), sin(h)) * 13.0
		var n := Vector2(-sin(h), cos(h)) * 1.6
		t.st([[17, 15], [e.x, e.y]], 1.2, Palet.HOUT[4], {"lijn": false})
		t.st([[17 + cos(h) * 4 + n.x, 15 + sin(h) * 4 + n.y], [e.x + n.x, e.y + n.y]], 2.0, Palet.WITHOUT, {"toon": 1, "lijn": false})
	return Art.Plaat.new(t.klaar(false), -17, -34)
